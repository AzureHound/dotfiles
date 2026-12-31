-- https://github.com/shezdy/hyprsplit

local hs = require("hyprsplit")

-- Conf
hs.config({
  num_workspaces = 9,
})

local meta = "SUPER"

-- Keybinds
for i = 1, 9 do
  local key = tostring(i)
  hl.bind(meta, key, hs.dsp.focus({ workspace = i }))
  hl.bind(meta .. " SHIFT", key, hs.dsp.window.move({ workspace = i, follow = true }))
  hl.bind(meta .. " ALT", key, hs.dsp.window.move({ workspace = i, follow = false }))
end
