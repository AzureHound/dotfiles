-- █ █ ▄▀█ █▀█ █ ▄▀█ █▄▄ █   █▀▀ █▀
-- ▀▄▀ █▀█ █▀▄ █ █▀█ █▄█ █▄▄ ██▄ ▄█

local browser_ALT = "firefox"
local shell = "zsh -c "
local term = "kitty"

local variables = {
  launcher = "rofi -show drun",
  pypr = "pypr-client",
  qs = "qs ipc call ",

  browser = "zen-beta",
  browser_ALT = browser_ALT,
  editor = term .. " -e nvim",
  editor_gui = "zeditor",
  file_mgr = term .. " yazi",
  file_mgr_gui = "nautilus --new-window",
  mail = "thunderbird",
  notes = term .. " -e nvim +'Obsidian quick_switch'",
  -- notes = "obsidian -disable-gpu",
  shell = shell,
  term = term,
  term_ALT = "footclient",
  -- term_ALT = "ghostty --gtk-single-instance=true",
  tmux = term .. " --class multiplexer -e",
  webapp = browser_ALT .. " --new-window",
}

return variables
