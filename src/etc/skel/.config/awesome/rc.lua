
pcall(require, 'luarocks.loader')
gears = require('gears')
awful = require('awful')
wibox = require('wibox')
naughty = require('naughty')
beautiful = require('beautiful')
require('awful.autofocus')
dpi = beautiful.xresources.apply_dpi

local cfg = gears.filesystem.get_configuration_dir()
beautiful.init(cfg .. 'theme.lua')

if awesome.startup_errors then
  naughty.notify({ preset = naughty.config.presets.critical, title = 'awesome: startup error', text = awesome.startup_errors })
end
do
  local busy = false
  awesome.connect_signal('debug::error', function(err)
    if busy then return end
    busy = true
    naughty.notify({ preset = naughty.config.presets.critical, title = 'awesome: error', text = tostring(err) })
    busy = false
  end)
end

awful.layout.layouts = {
  awful.layout.suit.tile,
  awful.layout.suit.tile.bottom,
  awful.layout.suit.max,
  awful.layout.suit.floating,
}

keys = require('keys')
require('notif')
require('bar')
require('rules')
require('menu')

local function set_wallpaper(s)
  local wall = beautiful.wallpaper
  if wall and gears.filesystem.file_readable(wall) then
    gears.wallpaper.maximized(wall, s, false)
  else
    gears.wallpaper.set(beautiful.bg)
  end
end
screen.connect_signal('property::geometry', set_wallpaper)

awful.screen.connect_for_each_screen(function(s)
  set_wallpaper(s)
  awful.tag({ '1', '2', '3', '4', '5', '6' }, s, awful.layout.layouts[1])
end)

client.connect_signal('focus', function(c) c.border_color = beautiful.border_focus end)
client.connect_signal('unfocus', function(c) c.border_color = beautiful.border_normal end)
client.connect_signal('mouse::enter', function(c)
  c:emit_signal('request::activate', 'mouse_enter', { raise = false })
end)
client.connect_signal('manage', function(c)
  if awesome.startup and not c.size_hints.user_position and not c.size_hints.program_position then
    awful.placement.no_offscreen(c)
  end
end)

local function once(cmd, name)
  awful.spawn.with_shell(string.format('pgrep -u "$USER" -x %s >/dev/null || (%s)', name, cmd))
end
awful.spawn.with_shell('xset r rate 250 40')
once('nm-applet', 'nm-applet')
once('/usr/lib/polkit-gnome/polkit-gnome-authentication-agent-1', 'polkit-gnome-au')
once('xss-lock --transfer-sleep-lock -- i3lock -n -e -c 0e0f11', 'xss-lock')
local user_autostart = cfg .. 'autostart.sh'
if gears.filesystem.file_readable(user_autostart) then
  awful.spawn.with_shell('sh ' .. user_autostart)
end
