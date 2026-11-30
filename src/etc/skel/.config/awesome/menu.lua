local term = keys.terminal
local session = {
  { 'reload awesome', awesome.restart },
  { 'lock', keys.lock },
  { 'log out', function() awesome.quit() end },
  { 'reboot', 'systemctl reboot' },
  { 'power off', 'systemctl poweroff' },
}

local main = awful.menu {
  items = {
    { 'terminal', term },
    { 'browser', keys.browser },
    { 'files', keys.files },
    { 'apps', keys.launcher },
    { 'update system', term .. ' -e sh -c "kes update; echo; read -p \'done, press enter\' _"' },
    { 'system info', term .. ' --hold -e fastfetch' },
    { 'session', session },
  },
}

root.buttons(gears.table.join(
  keys.rootbuttons,
  awful.button({}, 3, function() main:toggle() end),
  awful.button({}, 1, function() main:hide() end)
))

return main
