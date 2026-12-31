-- ▄▀█ █▄ █ █ █▀▄▀█ ▄▀█ ▀█▀ █ █▀█ █▄ █ █▀
-- █▀█ █ ▀█ █ █ ▀ █ █▀█  █  █ █▄█ █ ▀█ ▄█

hl.config({
  animations = {
    enabled = true,
  },
})

-- stylua: ignore start

-- █▄▄ █▀▀ ▀█ █ █▀▀ █▀█
-- █▄█ ██▄ █▄ █ ██▄ █▀▄

local curves = {
  easeOutQuint   = { type = "bezier", points = { { 0.23, 1 },    { 0.32, 1 } } },
  easeInOutCubic = { type = "bezier", points = { { 0.65, 0.05 }, { 0.36, 1 } } },
  linear         = { type = "bezier", points = { { 0, 0 },       { 1, 1 } } },
  almostLinear   = { type = "bezier", points = { { 0.5, 0.5 },   { 0.75, 1 } } },
  quick          = { type = "bezier", points = { { 0.15, 0 },    { 0.1, 1 } } },
}

for name, spec in pairs(curves) do
  hl.curve(name, spec)
end

-- ▄▀█ █▄ █ █ █▀▄▀█ ▄▀█ ▀█▀ █ █▀█ █▄ █
-- █▀█ █ ▀█ █ █ ▀ █ █▀█  █  █ █▄█ █ ▀█

local anims = {
  { leaves = { "windowsIn", "windowsOut" },                   enabled = true, speed = 3, bezier = "easeOutQuint", style = "slide" },
  { leaves = { "windowsMove" },                               enabled = true, speed = 5, bezier = "easeOutQuint", style = "slide" },
  { leaves = { "layersIn", "layersOut" },                     enabled = true, speed = 3, bezier = "easeOutQuint", style = "slide" },
  { leaves = { "fadeIn", "fadeOut" },                         enabled = true, speed = 1, bezier = "quick" },
  { leaves = { "fadeSwitch", "fadeShadow", "fadeDim" },       enabled = true, speed = 4, bezier = "default" },
  { leaves = { "fadeLayersIn", "fadeLayersOut",
               "fadePopupsIn", "fadePopupsOut",
               "fadeDpms" },                                   enabled = true, speed = 2, bezier = "linear" },
  { leaves = { "border" },                                    enabled = true, speed = 1, bezier = "linear" },
  -- { leaves = { "borderangle" },                               enabled = true, speed = 50, bezier = "linear", style = "loop" },
  { leaves = { "workspacesIn", "workspacesOut" },             enabled = true, speed = 4, bezier = "easeOutQuint", style = "slide" },
  { leaves = { "specialWorkspaceIn", "specialWorkspaceOut" }, enabled = true, speed = 6, bezier = "easeOutQuint", style = "slidefadevert -50%" },
  { leaves = { "zoomFactor" },                                enabled = true, speed = 7, bezier = "quick" },
}

for _, anim in ipairs(anims) do
  for _, leaf in ipairs(anim.leaves) do
    hl.animation({
      leaf = leaf,
      enabled = anim.enabled,
      speed = anim.speed,
      bezier = anim.bezier,
      style = anim.style,
    })
  end
end
