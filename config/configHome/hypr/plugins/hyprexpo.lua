-- https://github.com/sandwichfarm/hyprexpo

local colors = require("theme.colors")

if hl.plugin.hyprexpo ~= nil then
  -- Conf
  hl.config({
    plugin = {
      hyprexpo = {
        overview_mode = "grid",
        gaps_in = 5,
        gaps_out = 2,
        label_enable = 0,
        bg_col = colors.surface0,

        border_width = 2,
        border_color_current = colors.rosewater,
        border_color_focus = colors.mauve,
        border_color_hover = colors.overlay0,

        drag_drop_proxy_border_width = 3,
        drag_drop_proxy_rounding = 0,
        drag_drop_proxy_color = "rgba(8aadf422)",
        drag_drop_proxy_active_color = "rgba(6e738d44)",
        drag_drop_proxy_border_color = "rgba(b7bdf8ee) rgba(8bd5caee) 45deg",
        drag_drop_source_border_color = colors.yellow,
      },
    },
  })

  -- Keybinds
  hl.bind("ALT + ESCAPE", function() hl.plugin.hyprexpo.expo("toggle") end)

  hl.define_submap("hyprexpo", function()
    local dirs = {
      { "h", "left" },
      { "j", "down" },
      { "k", "up" },
      { "l", "right" },
      { "left", "left" },
      { "right", "right" },
      { "up", "up" },
      { "down", "down" },
    }
    for _, d in ipairs(dirs) do
      hl.bind(d[1], function() hl.plugin.hyprexpo.kb_focus(d[2]) end)
    end

    hl.bind("return", function() hl.plugin.hyprexpo.kb_confirm() end)
    hl.bind("escape", function() hl.plugin.hyprexpo.expo("cancel") end)

    for i = 1, 10 do
      local idx = i % 10
      hl.bind(tostring(idx), function() hl.plugin.hyprexpo.kb_selecti(i) end)
    end

    hl.bind("catchall", function() hl.dsp.submap("reset") end)
  end)
end
