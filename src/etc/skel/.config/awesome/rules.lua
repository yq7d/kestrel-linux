awful.rules.rules = {
  { rule = {},
    properties = {
      border_width = beautiful.border_width,
      border_color = beautiful.border_normal,
      focus = awful.client.focus.filter,
      raise = true,
      keys = keys.clientkeys,
      buttons = keys.clientbuttons,
      screen = awful.screen.preferred,
      placement = awful.placement.no_overlap + awful.placement.no_offscreen,
      titlebars_enabled = false,
      size_hints_honor = false,
    } },

  { rule_any = {
      class = { 'Pavucontrol', 'Nm-connection-editor', 'Lxappearance', 'Blueman-manager', 'feh' },
      role = { 'pop-up', 'GtkFileChooserDialog' },
      type = { 'dialog' },
    },
    properties = { floating = true, placement = awful.placement.centered } },
}
