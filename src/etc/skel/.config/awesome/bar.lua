local fmt = string.format
local function span(text, color) return fmt("<span foreground='%s'>%s</span>", color, text) end
local function label(key, val, color)
  return span(key, beautiful.fg2) .. ' ' .. span(val, color or beautiful.fg)
end

local function textw()
  return wibox.widget { font = beautiful.barfont, widget = wibox.widget.textbox }
end

local function pad(w, l, r)
  return wibox.container.margin(w, dpi(l or 8), dpi(r or 8))
end

local vol = textw()
local function vol_update()
  awful.spawn.easy_async_with_shell(
    'pactl get-sink-volume @DEFAULT_SINK@ | grep -o "[0-9]*%" | head -1; pactl get-sink-mute @DEFAULT_SINK@',
    function(out)
      local pct = out:match('(%d+)%%')
      if not pct then vol.markup = label('vol', '--', beautiful.fg2) return end
      local muted = out:match('Mute: yes')
      vol.markup = label('vol', muted and 'mute' or (pct .. '%'), muted and beautiful.fg2 or beautiful.fg)
    end)
end
keys.vol_update = vol_update
vol:buttons(gears.table.join(
  awful.button({}, 1, function() awful.spawn.easy_async('pactl set-sink-mute @DEFAULT_SINK@ toggle', vol_update) end),
  awful.button({}, 3, function() awful.spawn('pavucontrol') end),
  awful.button({}, 4, function() awful.spawn.easy_async('pactl set-sink-volume @DEFAULT_SINK@ +5%', vol_update) end),
  awful.button({}, 5, function() awful.spawn.easy_async('pactl set-sink-volume @DEFAULT_SINK@ -5%', vol_update) end)
))
gears.timer { timeout = 5, autostart = true, call_now = true, callback = vol_update }

local net = textw()
local net_cmd = [[
dev=$(ip -o route get 1.1.1.1 2>/dev/null | sed -n 's/.* dev \([^ ]*\).*/\1/p')
[ -z "$dev" ] && { echo offline; exit; }
if [ -d "/sys/class/net/$dev/wireless" ]; then
  ssid=$(nmcli -t -f active,ssid dev wifi 2>/dev/null | sed -n 's/^yes://p' | head -1)
  [ -z "$ssid" ] && ssid=$(iw dev "$dev" link 2>/dev/null | sed -n 's/^\s*SSID: //p')
  [ -z "$ssid" ] && ssid=$(iwctl station "$dev" show 2>/dev/null | sed -n 's/^\s*Connected network\s*//p' | sed 's/\s*$//')
  echo "wifi ${ssid:-$dev}"
else
  echo "wired $dev"
fi
]]
gears.timer { timeout = 5, autostart = true, call_now = true, callback = function()
  awful.spawn.easy_async_with_shell(net_cmd, function(out)
    local kind, name = out:match('^(%S+)%s*(.-)%s*$')
    if kind == 'wifi' then net.markup = label('net', gears.string.xml_escape(name))
    elseif kind == 'wired' then net.markup = label('net', 'wired')
    else net.markup = label('net', 'offline', beautiful.fg2) end
  end)
end }
net:buttons(awful.button({}, 1, function() awful.spawn('nm-connection-editor') end))

local bat = textw()
gears.timer { timeout = 30, autostart = true, call_now = true, callback = function()
  awful.spawn.easy_async_with_shell(
    'for b in /sys/class/power_supply/BAT*; do [ -e "$b/capacity" ] && { cat "$b/capacity" "$b/status"; break; }; done',
    function(out)
      local cap, status = out:match('(%d+)%s+(%S+)')
      if not cap then return end
      cap = tonumber(cap)
      for sc in screen do if sc.batgrp then sc.batgrp.visible = true end end
      local color = (status ~= 'Charging' and cap <= 15) and beautiful.err or beautiful.fg
      bat.markup = label(status == 'Charging' and 'chg' or 'bat', cap .. '%', color)
    end)
end }

local clock = wibox.widget.textclock(span('%a %d %b', beautiful.fg2) .. '  ' .. span('%H:%M', beautiful.fg), 15)
clock.font = beautiful.barfont
local cal = awful.widget.calendar_popup.month({ start_sunday = false, style_month = beautiful.calendar_style, font = beautiful.font })
cal:attach(clock, 'tr', { on_hover = false })

local sep = wibox.widget { markup = span('│', beautiful.bg3), font = beautiful.barfont, widget = wibox.widget.textbox }

awful.screen.connect_for_each_screen(function(s)
  s.layoutbox = wibox.widget { font = beautiful.barfont, widget = wibox.widget.textbox }
  local names = { tile = '[]=', tilebottom = 'TTT', max = '[M]', floating = '><>' }
  local function layout_update()
    local n = awful.layout.getname(awful.layout.get(s))
    s.layoutbox.markup = span(gears.string.xml_escape(names[n] or n), beautiful.accent)
  end
  tag.connect_signal('property::layout', layout_update)
  tag.connect_signal('property::selected', layout_update)
  layout_update()
  s.layoutbox:buttons(gears.table.join(
    awful.button({}, 1, function() awful.layout.inc(1) end),
    awful.button({}, 3, function() awful.layout.inc(-1) end)
  ))

  s.taglist = awful.widget.taglist {
    screen = s,
    filter = awful.widget.taglist.filter.all,
    buttons = gears.table.join(
      awful.button({}, 1, function(t) t:view_only() end),
      awful.button({ 'Mod4' }, 1, function(t) if client.focus then client.focus:move_to_tag(t) end end),
      awful.button({}, 4, function(t) awful.tag.viewprev(t.screen) end),
      awful.button({}, 5, function(t) awful.tag.viewnext(t.screen) end)
    ),
    widget_template = {
      { { id = 'text_role', widget = wibox.widget.textbox }, left = dpi(9), right = dpi(9), widget = wibox.container.margin },
      id = 'background_role',
      widget = wibox.container.background,
    },
  }

  s.title = awful.widget.tasklist {
    screen = s,
    filter = awful.widget.tasklist.filter.focused,
    widget_template = {
      { { id = 'text_role', widget = wibox.widget.textbox }, left = dpi(10), right = dpi(10), widget = wibox.container.margin },
      id = 'background_role',
      widget = wibox.container.background,
    },
  }

  local logo = wibox.widget {
    { image = beautiful.kestrel_icon, resize = true, widget = wibox.widget.imagebox },
    left = dpi(10), right = dpi(8), top = dpi(4), bottom = dpi(4),
    widget = wibox.container.margin,
  }
  logo:buttons(awful.button({}, 1, function() awful.spawn('rofi -show drun') end))

  local tray = wibox.widget.systray()
  tray:set_screen(s)
  s.tray = wibox.container.margin(tray, dpi(4), dpi(4), dpi(4), dpi(4))
  s.tray.visible = s == screen.primary

  s.batgrp = wibox.widget { pad(bat), sep, layout = wibox.layout.fixed.horizontal }
  s.batgrp.visible = false

  s.bar = awful.wibar {
    position = 'top',
    screen = s,
    height = beautiful.bar_height,
    bg = beautiful.bg,
    fg = beautiful.fg,
    border_width = 0,
  }
  s.bar:setup {
    layout = wibox.layout.align.horizontal,
    expand = 'none',
    { layout = wibox.layout.fixed.horizontal, logo, s.taglist, pad(s.layoutbox, 10, 6) },
    s.title,
    {
      layout = wibox.layout.fixed.horizontal,
      pad(net), sep, pad(vol), sep,
      s.batgrp,
      s.tray, pad(clock, 8, 10),
    },
  }
end)
