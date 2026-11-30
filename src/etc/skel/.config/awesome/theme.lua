local dpi = require('beautiful.xresources').apply_dpi
local theme = {}

theme.bg      = '#0e0f11'
theme.bg2     = '#16181b'
theme.bg3     = '#22252a'
theme.fg      = '#e8dcc4'
theme.fg2     = '#5b6470'
theme.accent  = '#c8642a'
theme.ok      = '#8c977d'
theme.err     = '#b8574b'

theme.font    = 'JetBrains Mono Medium 9'
theme.barfont = 'JetBrains Mono Bold 9'
theme.wallpaper = '/usr/share/kestrel/wallpaper.png'
theme.bar_height = dpi(24)

theme.bg_normal   = theme.bg
theme.bg_focus    = theme.accent
theme.bg_urgent   = theme.err
theme.bg_minimize = theme.bg2
theme.bg_systray  = theme.bg
theme.fg_normal   = theme.fg
theme.fg_focus    = theme.bg
theme.fg_urgent   = theme.bg
theme.fg_minimize = theme.fg2

theme.useless_gap   = dpi(3)
theme.gap_single_client = false
theme.border_width  = dpi(2)
theme.border_normal = theme.bg3
theme.border_focus  = theme.accent
theme.border_marked = theme.err

theme.taglist_font        = theme.barfont
theme.taglist_bg_focus    = theme.accent
theme.taglist_fg_focus    = theme.bg
theme.taglist_bg_occupied = theme.bg
theme.taglist_fg_occupied = theme.fg
theme.taglist_bg_empty    = theme.bg
theme.taglist_fg_empty    = theme.fg2
theme.taglist_bg_urgent   = theme.err
theme.taglist_fg_urgent   = theme.bg

theme.tasklist_bg_focus  = theme.bg
theme.tasklist_fg_focus  = theme.fg
theme.tasklist_bg_normal = theme.bg
theme.tasklist_fg_normal = theme.fg2
theme.tasklist_plain_task_name = true
theme.tasklist_disable_icon = true

theme.systray_icon_spacing = dpi(6)

theme.menu_bg_normal = theme.bg
theme.menu_fg_normal = theme.fg
theme.menu_bg_focus  = theme.accent
theme.menu_fg_focus  = theme.bg
theme.menu_border_width = dpi(1)
theme.menu_border_color = theme.bg3
theme.menu_height = dpi(24)
theme.menu_width  = dpi(170)
theme.menu_font   = theme.font

theme.notification_font = theme.font
theme.notification_bg = theme.bg2
theme.notification_fg = theme.fg
theme.notification_border_width = dpi(1)
theme.notification_border_color = theme.accent
theme.notification_width = dpi(320)
theme.notification_max_height = dpi(140)
theme.notification_margin = dpi(10)

theme.hotkeys_bg = theme.bg
theme.hotkeys_fg = theme.fg
theme.hotkeys_border_width = dpi(1)
theme.hotkeys_border_color = theme.accent
theme.hotkeys_modifiers_fg = theme.accent
theme.hotkeys_label_bg = theme.bg3
theme.hotkeys_label_fg = theme.fg
theme.hotkeys_font = 'JetBrains Mono Bold 9'
theme.hotkeys_description_font = 'JetBrains Mono Medium 9'
theme.hotkeys_group_margin = dpi(16)

theme.calendar_style = { bg_color = theme.bg, fg_color = theme.fg, border_color = theme.bg3, border_width = dpi(1), shape = nil }

theme.icon_theme = 'Adwaita'
theme.kestrel_icon = '/usr/share/kestrel/icon-bar.png'

return theme
