local keys = {}
local hotkeys_popup = require('awful.hotkeys_popup')

local modkey = 'Mod4'
local alt = 'Mod1'
keys.terminal = 'kitty'
keys.browser = 'firefox'
keys.files = 'pcmanfm'
keys.launcher = 'rofi -show drun'
keys.lock = 'i3lock -n -e -c 0e0f11'

local function k(mods, key, fn, desc, group)
  return awful.key(mods, key, fn, { description = desc, group = group })
end

local function is_floating(c)
  return c.floating or awful.layout.get(c.screen) == awful.layout.suit.floating
end

local function float_center(c)
  if c.fullscreen then return end
  c.maximized = false
  local wa = c.screen.workarea
  local g = c:geometry()
  c:geometry({ width = math.min(g.width, math.floor(wa.width * 0.62)),
               height = math.min(g.height, math.floor(wa.height * 0.70)) })
  awful.placement.centered(c, { honor_workarea = true })
end
keys.float_center = float_center

local function snap(c, dir)
  if not (c and c.valid) or c.fullscreen then return end
  if dir == 'up' then c.maximized = true; return end
  c.maximized = false
  if not is_floating(c) then c.floating = true end
  local wa = c.screen.workarea
  local gap = beautiful.useless_gap or 0
  local bw = 2 * c.border_width
  if dir == 'down' then
    c:geometry({ width = math.floor(wa.width * 0.62) - bw, height = math.floor(wa.height * 0.70) - bw })
    awful.placement.centered(c, { honor_workarea = true })
    return
  end
  local w = math.floor((wa.width - 3 * gap) / 2) - bw
  c:geometry({
    x = dir == 'left' and wa.x + gap or wa.x + 2 * gap + w + bw,
    y = wa.y + gap, width = w, height = wa.height - 2 * gap - bw,
  })
end

local function move(dir)
  local c = client.focus
  if not c then return end
  if is_floating(c) then
    local step = 60
    c:relative_move(({ left = -step, right = step })[dir] or 0, ({ up = -step, down = step })[dir] or 0, 0, 0)
  else
    awful.client.swap.bydirection(dir)
  end
end

local function volume(cmd)
  awful.spawn.easy_async_with_shell(cmd, function() if keys.vol_update then keys.vol_update() end end)
end

keys.globalkeys = gears.table.join(
  k({modkey}, 'Return', function() awful.spawn(keys.terminal) end, 'terminal', 'apps'),
  k({modkey}, 'd', function() awful.spawn(keys.launcher) end, 'app launcher', 'apps'),
  k({modkey}, 'Tab', function() awful.spawn('rofi -show window') end, 'window switcher', 'apps'),
  k({alt}, 'Tab', function() awful.spawn('rofi -show window') end, 'window switcher', 'apps'),
  k({modkey}, 'e', function() awful.spawn(keys.files) end, 'file manager', 'apps'),
  k({modkey}, 'b', function() awful.spawn(keys.browser) end, 'web browser', 'apps'),
  k({}, 'Print', function() awful.spawn('flameshot gui --accept-on-select --clipboard') end, 'screenshot -> clipboard', 'apps'),
  k({modkey, 'Shift'}, 's', function() awful.spawn('flameshot gui --accept-on-select --clipboard') end, 'screenshot -> clipboard', 'apps'),
  k({modkey}, 'Insert', function() awful.spawn('flameshot full --clipboard') end, 'full screenshot -> clipboard', 'apps'),

  k({modkey}, 'h', function() awful.client.focus.bydirection('left') end, 'focus left', 'focus'),
  k({modkey}, 'j', function() awful.client.focus.bydirection('down') end, 'focus down', 'focus'),
  k({modkey}, 'k', function() awful.client.focus.bydirection('up') end, 'focus up', 'focus'),
  k({modkey}, 'l', function() awful.client.focus.bydirection('right') end, 'focus right', 'focus'),
  k({modkey}, 'Left', function() awful.client.focus.bydirection('left') end, 'focus left', 'focus'),
  k({modkey}, 'Down', function() awful.client.focus.bydirection('down') end, 'focus down', 'focus'),
  k({modkey}, 'Up', function() awful.client.focus.bydirection('up') end, 'focus up', 'focus'),
  k({modkey}, 'Right', function() awful.client.focus.bydirection('right') end, 'focus right', 'focus'),
  k({modkey}, 'u', awful.client.urgent.jumpto, 'jump to urgent window', 'focus'),

  k({modkey, 'Shift'}, 'h', function() awful.client.swap.bydirection('left') end, 'swap left', 'layout'),
  k({modkey, 'Shift'}, 'j', function() awful.client.swap.bydirection('down') end, 'swap down', 'layout'),
  k({modkey, 'Shift'}, 'k', function() awful.client.swap.bydirection('up') end, 'swap up', 'layout'),
  k({modkey, 'Shift'}, 'l', function() awful.client.swap.bydirection('right') end, 'swap right', 'layout'),
  k({modkey, 'Shift'}, 'Left', function() move('left') end, 'move window left', 'layout'),
  k({modkey, 'Shift'}, 'Right', function() move('right') end, 'move window right', 'layout'),
  k({modkey, 'Shift'}, 'Up', function() move('up') end, 'move window up', 'layout'),
  k({modkey, 'Shift'}, 'Down', function() move('down') end, 'move window down', 'layout'),
  k({modkey, 'Control'}, 'h', function() awful.tag.incmwfact(-0.05) end, 'shrink master', 'layout'),
  k({modkey, 'Control'}, 'l', function() awful.tag.incmwfact(0.05) end, 'grow master', 'layout'),
  k({modkey}, 'space', function() awful.layout.inc(1) end, 'next layout', 'layout'),
  k({modkey, 'Shift'}, 'space', function() awful.layout.inc(-1) end, 'previous layout', 'layout'),

  k({modkey, 'Shift'}, 'n', function()
    local c = awful.client.restore()
    if c then c:emit_signal('request::activate', 'key.unminimize', { raise = true }) end
  end, 'restore minimised window', 'window'),

  k({modkey, 'Control'}, 'Left', awful.tag.viewprev, 'previous workspace', 'workspace'),
  k({modkey, 'Control'}, 'Right', awful.tag.viewnext, 'next workspace', 'workspace'),

  k({modkey}, 's', hotkeys_popup.show_help, 'cheat sheet', 'session'),
  k({modkey, 'Shift'}, 'slash', hotkeys_popup.show_help, 'cheat sheet', 'session'),
  k({modkey, 'Shift'}, 'r', awesome.restart, 'reload awesome', 'session'),
  k({modkey, 'Shift'}, 'q', function() awesome.quit() end, 'log out', 'session'),
  k({modkey, 'Shift'}, 'x', function() awful.spawn(keys.lock) end, 'lock screen', 'session'),

  k({}, 'XF86AudioRaiseVolume', function() volume('pactl set-sink-volume @DEFAULT_SINK@ +5%') end, 'volume up', 'media'),
  k({}, 'XF86AudioLowerVolume', function() volume('pactl set-sink-volume @DEFAULT_SINK@ -5%') end, 'volume down', 'media'),
  k({}, 'XF86AudioMute', function() volume('pactl set-sink-mute @DEFAULT_SINK@ toggle') end, 'mute', 'media'),
  k({}, 'XF86MonBrightnessUp', function() awful.spawn('brightnessctl -q set 5%+') end, 'brightness up', 'media'),
  k({}, 'XF86MonBrightnessDown', function() awful.spawn('brightnessctl -q set 5%-') end, 'brightness down', 'media'),
  k({}, 'XF86AudioPlay', function() awful.spawn('playerctl play-pause') end, 'play/pause', 'media'),
  k({}, 'XF86AudioNext', function() awful.spawn('playerctl next') end, 'next track', 'media'),
  k({}, 'XF86AudioPrev', function() awful.spawn('playerctl previous') end, 'previous track', 'media')
)

for i = 1, 6 do
  keys.globalkeys = gears.table.join(keys.globalkeys,
    awful.key({modkey}, '#' .. i + 9, function()
      local t = awful.screen.focused().tags[i]
      if t then t:view_only() end
    end, { description = 'go to workspace ' .. i, group = 'workspace' }),
    awful.key({modkey, 'Shift'}, '#' .. i + 9, function()
      if client.focus then
        local t = client.focus.screen.tags[i]
        if t then client.focus:move_to_tag(t) end
      end
    end, { description = 'send window to workspace ' .. i, group = 'workspace' })
  )
end

keys.clientkeys = gears.table.join(
  k({modkey}, 'q', function(c) c:kill() end, 'close window', 'window'),
  k({modkey}, 'f', function(c) c.fullscreen = not c.fullscreen; c:raise() end, 'fullscreen', 'window'),
  k({}, 'F11', function(c) c.fullscreen = not c.fullscreen; c:raise() end, 'fullscreen', 'window'),
  k({modkey}, 'm', function(c) c.maximized = not c.maximized; c:raise() end, 'maximize', 'window'),
  k({modkey, 'Control'}, 't', function(c) c.ontop = not c.ontop end, 'keep on top', 'window'),
  k({modkey, 'Control'}, 'space', function(c)
    c.floating = not c.floating
    if c.floating then float_center(c) end
    c:raise()
  end, 'toggle floating', 'window'),
  k({modkey}, 'c', function(c) awful.placement.centered(c, { honor_workarea = true }) end, 'centre window', 'window'),
  k({modkey}, 'n', function(c) c.minimized = true end, 'minimise', 'window'),
  k({modkey, 'Shift'}, 'p', function(c) c.sticky = not c.sticky end, 'pin to all workspaces', 'window'),
  k({modkey, alt}, 'h', function(c) snap(c, 'left') end, 'snap left half', 'window'),
  k({modkey, alt}, 'l', function(c) snap(c, 'right') end, 'snap right half', 'window'),
  k({modkey, alt}, 'k', function(c) snap(c, 'up') end, 'snap: maximise', 'window'),
  k({modkey, alt}, 'j', function(c) snap(c, 'down') end, 'snap: restore & centre', 'window'),
  k({modkey, 'Control'}, 'Return', function(c) c:swap(awful.client.getmaster()) end, 'promote to master', 'window')
)

keys.clientbuttons = gears.table.join(
  awful.button({}, 1, function(c) c:emit_signal('request::activate', 'mouse_click', { raise = true }) end),
  awful.button({modkey}, 1, function(c)
    c:emit_signal('request::activate', 'mouse_click', { raise = true })
    awful.mouse.client.move(c)
  end),
  awful.button({modkey}, 2, function(c) c:kill() end),
  awful.button({modkey}, 3, function(c)
    c:emit_signal('request::activate', 'mouse_click', { raise = true })
    awful.mouse.client.resize(c)
  end)
)

keys.rootbuttons = gears.table.join(
  awful.button({modkey}, 4, awful.tag.viewprev),
  awful.button({modkey}, 5, awful.tag.viewnext)
)

hotkeys_popup.widget.add_hotkeys({
  ['mouse'] = {{
    modifiers = {modkey},
    keys = { ['Left drag'] = 'move window', ['Right drag'] = 'resize window',
             ['Middle click'] = 'close window', ['Scroll'] = 'switch workspace' },
  }},
})

root.keys(keys.globalkeys)
return keys
