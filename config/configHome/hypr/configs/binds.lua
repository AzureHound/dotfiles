local vars = require("configs.vars")

local meta = "SUPER"
local hyper = "MOD3"

local home = os.getenv("HOME")
local bin = home .. "/.local/bin"
local scripts = home .. "/.config/hypr/scripts"
local launcher_scripts = home .. "/.config/rofi/scripts"

local moveactivewindow =
  'grep -q "true" <<< $(hyprctl activewindow -j | jq -r .floating) && hyprctl dispatch moveactive'

local function launch(cmd) return cmd .. " & disown; hyprctl dispatch submap reset" end

hl.config({
  binds = {
    allow_pin_fullscreen = true,
    allow_workspace_cycles = true,
    workspace_center_on = 1,
    workspace_back_and_forth = false,
  },
})

-- █▄▀ █▀▀ █▄█ █▄▄ █ █▄ █ █▀▄ █ █▄ █ █▀▀ █▀
-- █ █ ██▄  █  █▄█ █ █ ▀█ █▄▀ █ █ ▀█ █▄█ ▄█

local binds = {
  -- { meta .. " + P", hl.dsp.window.pin() },
  { meta .. " + P", hl.dsp.exec_cmd(scripts .. "/pin") },
  -- { meta .. " + O", hl.dsp.window.pseudo() },
  { meta .. " + S", hl.dsp.layout("togglesplit") },
  { meta .. " + F", hl.dsp.window.fullscreen(0) },
  { meta .. " + SHIFT + F", hl.dsp.window.fullscreen(1) },
  { meta .. " + U", hl.dsp.focus({ urgent_or_last = true }) },
  { meta .. " + SPACE", hl.dsp.exec_cmd(scripts .. "/toggle_floating") },
  { meta .. " + " .. hyper .. " + SPACE", hl.dsp.exec_cmd(scripts .. "/allfloat") },
  { meta .. " + C", hl.dsp.window.center() },
  { meta .. " + " .. hyper .. " + P", performance },
  { meta .. " + " .. hyper .. " + ESCAPE", hl.dsp.exec_cmd("wl-freeze -a -s") },
  { meta .. " + ALT + BACKSPACE", hl.dsp.window.set_prop({ prop = "opaque", value = "toggle" }) },
  { meta .. " + ALT + SHIFT + BACKSPACE", hl.dsp.exec_cmd(scripts .. "/gaps") },
  { meta .. " + ALT + 0", hl.dsp.exec_cmd(bin .. "/caffeine") },
  { meta .. " + Q", kill },
  { meta .. " + " .. hyper .. " + R", hl.dsp.exec_cmd("hyprctl reload") },
  { hyper .. " + CTRL + DELETE", hl.dsp.exit() }, -- Kill Hyprland

  -- Quickshell
  -- { meta .. " + W", hl.dsp.exec_cmd(vars.qs .. "wallpicker toggle") },
  -- { meta .. " + SHIFT + W", hl.dsp.exec_cmd(vars.qs .. "wallpaper random") },

  { "CTRL + ESCAPE", hl.dsp.exec_cmd(vars.qs .. "screenshot menu") },

  { meta .. " + N", hl.dsp.exec_cmd(vars.qs .. "shell notifications") },
  { meta .. " + CTRL + N", hl.dsp.exec_cmd(vars.qs .. "notifications clear") },
  { meta .. " + ALT + N", hl.dsp.exec_cmd(vars.qs .. "shell dnd") },

  -- Pickers/Launchers
  { "ALT + SPACE", hl.dsp.exec_cmd(vars.launcher) },
  { hyper .. " + CTRL + E", hl.dsp.exec_cmd(scripts .. "/emoji") },
  { hyper .. " + CTRL + G", hl.dsp.exec_cmd(scripts .. "/glyph") },
  { hyper .. " + CTRL + S", hl.dsp.exec_cmd(scripts .. "/ocr") },
  { hyper .. " + CTRL + C", hl.dsp.exec_cmd(scripts .. "/pigment") },
  { hyper .. " + CTRL + R", hl.dsp.exec_cmd(bin .. "/screenrecord") },
  -- { hyper .. " + CTRL + R + SPACE", hl.dsp.exec_cmd(bin .. "/screenrecord -a") },
  { hyper .. " + ESCAPE + 9", hl.dsp.exec_cmd(scripts .. "/gamemode") },
  { meta .. " + CTRL + W", hl.dsp.exec_cmd(scripts .. "/webcam") },
  -- { hyper .. " + CTRL + E", hl.dsp.exec_cmd(launcher_scripts .. "/emoji/emoji") },
  { meta .. " + ALT + SPACE", hl.dsp.exec_cmd(launcher_scripts .. "/windows/windows") },
  -- { hyper .. " + CTRL + Y", hl.dsp.exec_cmd(launcher_scripts .. "/clipboard/clipboard") },
  { meta .. " + ESCAPE", hl.dsp.exec_cmd(launcher_scripts .. "/powermenu/powermenu") },
  { hyper .. " + RETURN", hl.dsp.exec_cmd(launcher_scripts .. "/game-launcher/game_launcher") },
  -- { "PRINT", hl.dsp.exec_cmd(launcher_scripts .. "/screenshot/screenshot --freeze") },
  -- { "CTRL + ESCAPE", hl.dsp.exec_cmd(launcher_scripts .. "/screenshot/screenshot --freeze") },
  -- { "CTRL + ALT + M", hl.dsp.exec_cmd(vars.term .. " " .. bin .. "/hidpi") },
  { meta .. " + I", hl.dsp.exec_cmd(vars.tmux .. " multiplexer") },
  { hyper .. " + BACKSLASH", hl.dsp.exec_cmd("kitten quick-access-terminal") },

  -- Notification Panel
  -- { meta .. " + N", hl.dsp.exec_cmd(vars.notifications.toggle) },
  -- { meta .. " + CTRL + N", hl.dsp.exec_cmd(vars.notifications.read) },
  -- { meta .. " + ALT + N", hl.dsp.exec_cmd(vars.notifications.disturb) },
  -- { meta .. " + SHIFT + N", hl.dsp.exec_cmd(vars.notifications.reload) },

  -- Wallpaper
  -- { meta .. " + SHIFT + W", hl.dsp.exec_cmd(vars.pypr .. " wall next") },
  -- { meta .. " + SHIFT + W", hl.dsp.exec_cmd(scripts .. "/wallpaper") },
  -- { meta .. " + W", hl.dsp.exec_cmd(launcher_scripts .. "/wallpaper/wallpaper") },
  -- { meta .. " + SHIFT + W", hl.dsp.exec_cmd(scripts .. "/mpvpaper") },
  -- { meta .. " + W", hl.dsp.exec_cmd(launcher_scripts .. "/wallpaper/mpvpaper") },

  -- Vars
  { meta .. " + RETURN", hl.dsp.exec_cmd(vars.term) },
  { meta .. " + SHIFT + RETURN", hl.dsp.exec_cmd(vars.term_ALT) },
  { meta .. " + B", hl.dsp.exec_cmd(vars.browser) },
  { hyper .. " + CTRL + P", hl.dsp.exec_cmd(vars.browser_ALT .. " --private-window") },
  { meta .. " + E", hl.dsp.exec_cmd(vars.file_mgr) },
  { meta .. " + SHIFT + E", hl.dsp.exec_cmd(vars.file_mgr_gui) },

  {
    meta .. " + A",
    hl.dsp.submap("vars"),
    submap = {
      name = "vars",
      binds = {
        { "A", hl.dsp.exec_cmd(launch("android-file-transfer")) },
        { "C", hl.dsp.exec_cmd(launch("gnome-calculator")) },
        -- { "E", hl.dsp.exec_cmd(launch("easyeffects")) },
        -- { "F", hl.dsp.exec_cmd(launch("fragments")) },
        { "O", hl.dsp.exec_cmd(launch(vars.notes)) },
        { "Q", hl.dsp.exec_cmd(launch("qutebrowser")) },
        { "S", hl.dsp.exec_cmd(launch("spotify")) },
        { "T", hl.dsp.exec_cmd(launch(vars.mail)) },
        -- { "V", hl.dsp.exec_cmd(launch("vscodium")) },
        { "Y", hl.dsp.exec_cmd(launch("org.nickvision.tubeconverter")) },
        { "X", hl.dsp.exec_cmd(launch(vars.editor_gui)) },
        { "SHIFT + F", hl.dsp.exec_cmd(launch("firefox")) },
        { "SHIFT + P", hl.dsp.exec_cmd(launch("packet")) },
        { "SHIFT + S", hl.dsp.exec_cmd(launch("steam")) },
      },
    },
  },

  -- Web vars
  {
    meta .. " + X",
    hl.dsp.submap("links"),
    submap = {
      name = "links",
      binds = {
        { "C", hl.dsp.exec_cmd(launch(vars.webapp .. " 'https://chatgpt.com/?temporary-chat=true'")) },
        { "G", hl.dsp.exec_cmd(launch(vars.webapp .. " 'https://gemini.google.com/app'")) },
        { "P", hl.dsp.exec_cmd(launch(vars.webapp .. " 'https://perplexity.ai'")) },
        { "Q", hl.dsp.exec_cmd(launch(vars.webapp .. " 'https://chat.qwen.ai'")) },
        { "S", hl.dsp.exec_cmd(launch(vars.webapp .. " 'https://web.localsend.org'")) },
        { "X", hl.dsp.exec_cmd(launch(vars.webapp .. " 'https://grok.com/'")) },
        { "Y", hl.dsp.exec_cmd(launch(vars.webapp .. " 'https://youtube.com'")) },
        { "SHIFT + G", hl.dsp.exec_cmd(launch(vars.webapp .. " 'https://github.com/azurehound'")) },
      },
    },
  },

  -- Scratchpads
  { hyper .. " + CTRL + W", hl.dsp.exec_cmd(vars.pypr .. " toggle impala") },
  { hyper .. " + CTRL + B", hl.dsp.exec_cmd(vars.pypr .. " toggle bluetui") },
  { meta .. " + V", hl.dsp.exec_cmd(vars.pypr .. " toggle wiremix") },
  { hyper .. " + CTRL + Y", hl.dsp.exec_cmd(vars.pypr .. " toggle clipboard") },
  { meta .. " + BACKSLASH", hl.dsp.exec_cmd(vars.pypr .. " toggle term") },
  { meta .. " + T", hl.dsp.exec_cmd(vars.pypr .. " toggle tty-clock") },
  { hyper .. " + CTRL + N", hl.dsp.exec_cmd(vars.pypr .. " toggle quick-note") },
  { hyper .. " + B", hl.dsp.exec_cmd(vars.pypr .. " toggle btop") },
  { hyper .. " + D", hl.dsp.exec_cmd(vars.pypr .. " toggle lazydocker") },
  { hyper .. " + G", hl.dsp.exec_cmd(vars.pypr .. " toggle nvitop") },
  { hyper .. " + H", hl.dsp.exec_cmd(vars.pypr .. " toggle ha") },
  -- { hyper .. " + I", hl.dsp.exec_cmd(vars.pypr .. " toggle tgpt") },
  { hyper .. " + J", hl.dsp.exec_cmd(vars.pypr .. " toggle jelly") },
  { hyper .. " + L", hl.dsp.exec_cmd(vars.pypr .. " toggle lofi") },
  { hyper .. " + M", hl.dsp.exec_cmd(vars.pypr .. " toggle neomutt") },
  { hyper .. " + N", hl.dsp.exec_cmd(vars.pypr .. " toggle neovim") },
  { hyper .. " + O", hl.dsp.exec_cmd(vars.pypr .. " toggle obsidian") },
  { hyper .. " + P", hl.dsp.exec_cmd(vars.pypr .. " toggle pomodoro") },
  { hyper .. " + S", hl.dsp.exec_cmd(vars.pypr .. " toggle sounds") },
  { hyper .. " + T", hl.dsp.exec_cmd(vars.pypr .. " toggle todo") },
  { hyper .. " + W", hl.dsp.exec_cmd(vars.pypr .. " toggle weather") },
  { hyper .. " + V", hl.dsp.exec_cmd(vars.pypr .. " toggle vim") },
  { hyper .. " + X", hl.dsp.exec_cmd(vars.pypr .. " toggle tt") },
  { hyper .. " + Y", hl.dsp.exec_cmd(vars.pypr .. " toggle yazi") },

  -- Focusing
  -- { meta .. " + TAB", hl.dsp.focus({ last = true }) },
  { meta .. " + TAB", hl.dsp.focus({ workspace = "previous" }) },
  { meta .. " + BACKSPACE", hl.dsp.exec_cmd(scripts .. "/toggle_focus") },
  -- { meta .. " + H", hl.dsp.focus({ direction = "l" }) },
  -- { meta .. " + J", hl.dsp.focus({ direction = "d" }) },
  -- { meta .. " + K", hl.dsp.focus({ direction = "u" }) },
  -- { meta .. " + L", hl.dsp.focus({ direction = "r" }) },
  -- { meta .. " + LEFT", hl.dsp.focus({ direction = "l" }) },
  -- { meta .. " + UP", hl.dsp.focus({ direction = "u" }) },
  -- { meta .. " + DOWN", hl.dsp.focus({ direction = "d" }) },
  -- { meta .. " + RIGHT", hl.dsp.focus({ direction = "r" }) },

  --- Window on Top
  {
    "ALT + Tab",
    function()
      hl.dispatch(hl.dsp.window.cycle_next())
      hl.dispatch(hl.dsp.window.alter_zorder({ mode = "top" }))
    end,
  },

  -- FIXME:
  { meta .. " + H", hl.dsp.window.alter_zorder({ mode = "top" }) },
  { meta .. " + J", hl.dsp.window.alter_zorder({ mode = "top" }) },
  { meta .. " + K", hl.dsp.window.alter_zorder({ mode = "top" }) },
  { meta .. " + L", hl.dsp.window.alter_zorder({ mode = "top" }) },
  { meta .. " + LEFT", hl.dsp.window.alter_zorder({ mode = "top" }) },
  { meta .. " + UP", hl.dsp.window.alter_zorder({ mode = "top" }) },
  { meta .. " + DOWN", hl.dsp.window.alter_zorder({ mode = "top" }) },
  { meta .. " + RIGHT", hl.dsp.window.alter_zorder({ mode = "top" }) },

  --- Pypr
  { meta .. " + " .. hyper .. " + M", hl.dsp.exec_cmd(vars.pypr .. " layout_center toggle") },
  { meta .. " + H", hl.dsp.exec_cmd(vars.pypr .. " layout_center prev") },
  { meta .. " + J", hl.dsp.exec_cmd(vars.pypr .. " layout_center next2") },
  { meta .. " + K", hl.dsp.exec_cmd(vars.pypr .. " layout_center prev2") },
  { meta .. " + L", hl.dsp.exec_cmd(vars.pypr .. " layout_center next") },
  { meta .. " + LEFT", hl.dsp.exec_cmd(vars.pypr .. " layout_center prev") },
  { meta .. " + UP", hl.dsp.exec_cmd(vars.pypr .. " layout_center prev2") },
  { meta .. " + DOWN", hl.dsp.exec_cmd(vars.pypr .. " layout_center next2") },
  { meta .. " + RIGHT", hl.dsp.exec_cmd(vars.pypr .. " layout_center next") },

  -- █▀▄▀█ █▀█ █ █ █▀▀
  -- █ ▀ █ █▄█ ▀▄▀ ██▄
  { meta .. " + " .. hyper .. " + BACKSPACE", hl.dsp.exec_cmd(scripts .. "/move_by_rules") },
  { meta .. " + SHIFT + H", hl.dsp.window.move({ direction = "l" }) },
  { meta .. " + SHIFT + J", hl.dsp.window.move({ direction = "d" }) },
  { meta .. " + SHIFT + K", hl.dsp.window.move({ direction = "u" }) },
  { meta .. " + SHIFT + L", hl.dsp.window.move({ direction = "r" }) },
  {
    meta .. " + SHIFT + LEFT",
    hl.dsp.exec_cmd(moveactivewindow .. " -10 0 || hyprctl dispatch movewindow l"),
    { repeating = true, locked = true },
  },
  {
    meta .. " + SHIFT + UP",
    hl.dsp.exec_cmd(moveactivewindow .. " 0 -10 || hyprctl dispatch movewindow u"),
    { repeating = true, locked = true },
  },
  {
    meta .. " + SHIFT + DOWN",
    hl.dsp.exec_cmd(moveactivewindow .. " 0 10  || hyprctl dispatch movewindow d"),
    { repeating = true, locked = true },
  },
  {
    meta .. " + SHIFT + RIGHT",
    hl.dsp.exec_cmd(moveactivewindow .. " 10 0  || hyprctl dispatch movewindow r"),
    { repeating = true, locked = true },
  },

  -- Groups
  { meta .. " + G", hl.dsp.group.toggle() },
  { meta .. " + SHIFT + G", hl.dsp.window.move({ out_of_group = true }) },
  { meta .. " + " .. hyper .. " + G", hl.dsp.group.lock({ action = "toggle" }) },

  -- Moving in group
  { hyper .. " + CTRL + TAB", hl.dsp.group.next() },
  { meta .. " + ALT + SHIFT + TAB", hl.dsp.group.prev() },

  -- Moving in group [Mouse]
  { meta .. " + CTRL + mouse_up", hl.dsp.group.next() },
  { meta .. " + CTRL + mouse_down", hl.dsp.group.prev() },

  -- Moving to TAB
  { meta .. " + ALT + 1", hl.dsp.group.active({ index = 1 }) },
  { meta .. " + ALT + 2", hl.dsp.group.active({ index = 2 }) },
  { meta .. " + ALT + 3", hl.dsp.group.active({ index = 3 }) },
  { meta .. " + ALT + 4", hl.dsp.group.active({ index = 4 }) },
  { meta .. " + ALT + 5", hl.dsp.group.active({ index = 5 }) },

  -- █▀█ █▀▀ █▀ █ ▀█ █▀▀
  -- █▀▄ ██▄ ▄█ █ █▄ ██▄
  {
    meta .. " + R",
    hl.dsp.submap("resize"),
    submap = {
      name = "resize",
      exit = "ESCAPE",
      binds = {
        { "H", hl.dsp.window.resize({ x = -40, y = 0, relative = true }), { repeating = true } },
        { "J", hl.dsp.window.resize({ x = 0, y = 40, relative = true }), { repeating = true } },
        { "K", hl.dsp.window.resize({ x = 0, y = -40, relative = true }), { repeating = true } },
        { "L", hl.dsp.window.resize({ x = 40, y = 0, relative = true }), { repeating = true } },
        { "LEFT", hl.dsp.window.resize({ x = -40, y = 0, relative = true }), { repeating = true } },
        { "UP", hl.dsp.window.resize({ x = 0, y = -40, relative = true }), { repeating = true } },
        { "DOWN", hl.dsp.window.resize({ x = 0, y = 40, relative = true }), { repeating = true } },
        { "RIGHT", hl.dsp.window.resize({ x = 40, y = 0, relative = true }), { repeating = true } },
      },
    },
  },

  -- Window Split
  { meta .. " + MINUS", hl.dsp.exec_cmd("hyprctl dispatch splitratio -0.1") },
  { meta .. " + EQUAL", hl.dsp.exec_cmd("hyprctl dispatch splitratio +0.1") },

  -- █   █ █▀█ █▀█ █▄▀ █▀ █▀█ ▄▀█ █▀▀ █▀▀ █▀
  -- █▄▀▄█ █▄█ █▀▄ █ █ ▄█ █▀▀ █▀█ █▄▄ ██▄ ▄█

  -- Moving to Workspace
  { meta .. " + CTRL + H", hl.dsp.focus({ workspace = "m-1" }) },
  { meta .. " + CTRL + J", hl.dsp.focus({ workspace = "e-1" }) },
  { meta .. " + CTRL + K", hl.dsp.focus({ workspace = "e+1" }) },
  { meta .. " + CTRL + L", hl.dsp.focus({ workspace = "m+1" }) },
  { meta .. " + CTRL + LEFT", hl.dsp.focus({ workspace = "m-1" }) },
  { meta .. " + CTRL + DOWN", hl.dsp.focus({ workspace = "e-1" }) },
  { meta .. " + CTRL + UP", hl.dsp.focus({ workspace = "e+1" }) },
  { meta .. " + CTRL + RIGHT", hl.dsp.focus({ workspace = "m+1" }) },
  { hyper .. " + SHIFT + H", hl.dsp.window.move({ workspace = "r-1" }) },
  { hyper .. " + SHIFT + L", hl.dsp.window.move({ workspace = "r+1" }) },
  { hyper .. " + SHIFT + BRACKETLEFT", hl.dsp.window.move({ workspace = "r-1" }) },
  { hyper .. " + SHIFT + BRACKETRIGHT", hl.dsp.window.move({ workspace = "r+1" }) },
  { hyper .. " + CTRL + H", hl.dsp.window.move({ workspace = "r-1", follow = false }) },
  { hyper .. " + CTRL + L", hl.dsp.window.move({ workspace = "r+1", follow = false }) },
  { hyper .. " + CTRL + BRACKETLEFT", hl.dsp.window.move({ workspace = "r-1", follow = false }) },
  { hyper .. " + CTRL + BRACKETRIGHT", hl.dsp.window.move({ workspace = "r+1", follow = false }) },

  -- Workspaces Overview
  { hyper .. " + CTRL + ESCAPE", hl.dsp.exec_cmd(vars.pypr .. " expose") }, -- BACKSLASH

  -- Minimize Workspaces
  { meta .. " + D", hl.dsp.exec_cmd(scripts .. "/desktop") },
  { meta .. " + M", hl.dsp.exec_cmd(vars.pypr .. " toggle_special minimized") },
  { meta .. " + SHIFT + M", hl.dsp.workspace.toggle_special("minimized") },

  -- Special Workspace
  -- { meta .. " + Z", hl.dsp.workspace.toggle_special("stash") },
  -- { meta .. " + SHIFT + Z", hl.dsp.window.move({ workspace = "special:stash", follow = false }) },

  -- Audio
  { "XF86AudioNext", "playerctl next" },
  { "XF86AudioPrev", "playerctl previous" },
  { "XF86AudioPause", "playerctl play-pause" },
  { "XF86AudioPlay", "playerctl play-pause" },

  -- Volume
  {
    "XF86AudioMute",
    "wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle; wpctl get-volume @DEFAULT_AUDIO_SINK@ | awk '/MUTED/ {print 0; next} {print int($2 * 100)}' > $XDG_RUNTIME_DIR/wob.sock",
  },
  {
    "XF86AudioRaiseVolume",
    "wpctl set-volume -l 1.0 @DEFAULT_AUDIO_SINK@ 5%+; rmpc volume +5; wpctl get-volume @DEFAULT_AUDIO_SINK@ | awk '{print int($2 * 100)}' > $XDG_RUNTIME_DIR/wob.sock",
    true,
  },
  {
    "XF86AudioLowerVolume",
    "wpctl set-volume -l 1.0 @DEFAULT_AUDIO_SINK@ 5%-; rmpc volume -5; wpctl get-volume @DEFAULT_AUDIO_SINK@ | awk '{print int($2 * 100)}' > $XDG_RUNTIME_DIR/wob.sock",
    true,
  },

  -- Microphone
  {
    "SHIFT + XF86AudioMute",
    "wpctl set-mute @DEFAULT_AUDIO_SOURCE@ toggle; wpctl get-volume @DEFAULT_AUDIO_SOURCE@ | awk '/MUTED/ {print 0; next} {print int($2 * 100)}' > $XDG_RUNTIME_DIR/wob.sock",
  },
  {
    "SHIFT + XF86AudioRaiseVolume",
    "wpctl set-volume -l 1.0 @DEFAULT_AUDIO_SOURCE@ 5%+; wpctl get-volume @DEFAULT_AUDIO_SOURCE@ | awk '{print int($2 * 100)}' > $XDG_RUNTIME_DIR/wob.sock",
    true,
  },
  {
    "SHIFT + XF86AudioLowerVolume",
    "wpctl set-volume -l 1.0 @DEFAULT_AUDIO_SOURCE@ 5%-; wpctl get-volume @DEFAULT_AUDIO_SOURCE@ | awk '{print int($2 * 100)}' > $XDG_RUNTIME_DIR/wob.sock",
    true,
  },

  -- Brightness
  {
    "F11",
    "CUR=$(ddcutil --bus=6 getvcp 10 | awk -F 'current value = ' '{print $2}' | awk -F, '{print $1}' | tr -d ' '); VAL=$((CUR - 5)); [ $VAL -lt 0 ]   && VAL=0;   ddcutil --bus=6 setvcp 10 $VAL & echo $VAL > $XDG_RUNTIME_DIR/wob.sock",
    true,
  },
  {
    "F12",
    "CUR=$(ddcutil --bus=6 getvcp 10 | awk -F 'current value = ' '{print $2}' | awk -F, '{print $1}' | tr -d ' '); VAL=$((CUR + 5)); [ $VAL -gt 100 ] && VAL=100; ddcutil --bus=6 setvcp 10 $VAL & echo $VAL > $XDG_RUNTIME_DIR/wob.sock",
    true,
  },

  -- Zoom
  { hyper .. " + CTRL + Z", hl.dsp.exec_cmd(vars.pypr .. " zoom") },
  { hyper .. " + CTRL + BACKSPACE", zoom_0 },
  { hyper .. " + CTRL + MINUS", function() zoom(0.9) end, { repeating = true } },
  { hyper .. " + CTRL + EQUAL", function() zoom(1.1) end, { repeating = true } },
  { hyper .. " + CTRL + KP_SUBTRACT", function() zoom(0.9) end, { repeating = true } },
  { hyper .. " + CTRL + KP_ADD", function() zoom(1.1) end, { repeating = true } },

  -- █▀▄▀█ ▄▀█ █▀ ▀█▀ █▀▀ █▀█   █   ▄▀█ █▄█ █▀█ █ █ ▀█▀
  -- █ ▀ █ █▀█ ▄█  █  ██▄ █▀▄   █▄▄ █▀█  █  █▄█ █▄█  █
  { meta .. " + CTRL + EQUAL", hl.dsp.layout("addmaster") },
  { meta .. " + CTRL + MINUS", hl.dsp.layout("removemaster") },
  { meta .. " + SHIFT + MINUS", hl.dsp.layout("mfact -0.05") },
  { meta .. " + SHIFT + EQUAL", hl.dsp.layout("mfact +0.05") },

  -- █▀ █▀▀ █▀█ █▀█ █   █   █ █▄ █ █▀▀   █   ▄▀█ █▄█ █▀█ █ █ ▀█▀
  -- ▄█ █▄▄ █▀▄ █▄█ █▄▄ █▄▄ █ █ ▀█ █▄█   █▄▄ █▀█  █  █▄█ █▄█  █

  -- Keybinds
  { meta .. " + ALT + P", hl.dsp.layout("promote") }, -- focused window in new col
  { meta .. " + ALT + F", hl.dsp.layout("fit active") }, -- center/fit
  { meta .. " + ALT + H", hl.dsp.layout("swapcol l") },
  { meta .. " + ALT + L", hl.dsp.layout("swapcol r") },

  -- Columns
  { meta .. " + ALT + COMMA", hl.dsp.layout("move -col") },
  { meta .. " + ALT + PERIOD", hl.dsp.layout("move +col") },

  -- Windows
  --- Moving
  { meta .. " + SHIFT + H", hl.dsp.window.move({ direction = "l" }) },
  { meta .. " + SHIFT + K", hl.dsp.window.move({ direction = "u" }) },
  { meta .. " + SHIFT + J", hl.dsp.window.move({ direction = "d" }) },
  { meta .. " + SHIFT + L", hl.dsp.window.move({ direction = "r" }) },
  { meta .. " + SHIFT + LEFT", hl.dsp.window.move({ direction = "l" }) },
  { meta .. " + SHIFT + UP", hl.dsp.window.move({ direction = "u" }) },
  { meta .. " + SHIFT + DOWN", hl.dsp.window.move({ direction = "d" }) },
  { meta .. " + SHIFT + RIGHT", hl.dsp.window.move({ direction = "r" }) },

  --- Resizing
  { meta .. " + ALT + MINUS", hl.dsp.layout("colresize -0.1") },
  { meta .. " + ALT + EQUAL", hl.dsp.layout("colresize +0.1") },

  -- █▀▄▀█ █▀█ █ █ █▀ █▀▀   █▄▄ █ █▄ █ █▀▄ █ █▄ █ █▀▀ █▀
  -- █ ▀ █ █▄█ █▄█ ▄█ ██▄   █▄█ █ █ ▀█ █▄▀ █ █ ▀█ █▄█ ▄█
  { meta .. " + mouse:272", hl.dsp.window.drag(), { mouse = true } },
  { meta .. " + mouse:273", hl.dsp.window.resize(), { mouse = true } },
  -- { meta .. " + mouse:274", hl.dsp.window.drag(), { mouse = true } },

  -- Focusing
  { meta .. " + mouse_up", hl.dsp.focus({ direction = "l" }) },
  { meta .. " + mouse_down", hl.dsp.focus({ direction = "r" }) },

  -- Resize
  { meta .. " + CTRL + mouse_up", hl.dsp.window.resize({ x = -40, y = 0, relative = true }) },
  { meta .. " + CTRL + mouse_down", hl.dsp.window.resize({ x = 40, y = 0, relative = true }) },
  { meta .. " + SHIFT + mouse_up", hl.dsp.window.resize({ x = 0, y = -40, relative = true }) },
  { meta .. " + SHIFT + mouse_down", hl.dsp.window.resize({ x = 0, y = 40, relative = true }) },

  -- Moving to Workspace
  { meta .. " + " .. hyper .. " + mouse_up", hl.dsp.focus({ workspace = "m-1" }) },
  { meta .. " + " .. hyper .. " + mouse_down", hl.dsp.focus({ workspace = "m+1" }) },

  -- Zoom
  { hyper .. " + CTRL + mouse_up", function() zoom(0.9) end },
  { hyper .. " + CTRL + mouse_down", function() zoom(1.1) end },

  -- █ █ █▀▄▀█
  -- ▀▄▀ █ ▀ █
  {
    meta .. " + CTRL + ALT + P",
    hl.dsp.submap("passthru"),
    submap = {
      name = "passthru",
      exit = meta .. " + CTRL + ALT + P",
      binds = {},
    },
  },

  -- Windows VM
  {
    hyper .. " + CTRL + BACKSLASH",
    hl.dsp.exec_cmd("[float; size 60% 70%; center] " .. vars.term .. " " .. bin .. "/windows"),
  },

  -- Windows VM Desktop
  { meta .. " + CTRL + ALT + W", hl.dsp.exec_cmd(bin .. "/windows --desktop") },
}

-- Workspaces 1..10
for i = 1, 10 do
  local key = i % 10 -- 10 -> 0
  hl.bind(meta .. " + " .. key, hl.dsp.focus({ workspace = i }))
  hl.bind(meta .. " + SHIFT + " .. key, hl.dsp.window.move({ workspace = i }))
  hl.bind(meta .. " + CTRL + " .. key, hl.dsp.window.move({ workspace = i, follow = false }))
end

-- Apply Binds & Submaps
for _, b in ipairs(binds) do
  if b.submap then
    hl.bind(b[1], b[2])
    hl.define_submap(b.submap.name, function()
      for _, sb in ipairs(b.submap.binds) do
        hl.bind(sb[1], sb[2], sb[3])
      end
      hl.bind(b.submap.exit or "catchall", hl.dsp.submap("reset"))
    end)
  elseif type(b[2]) == "string" then
    hl.bind(b[1], hl.dsp.exec_cmd(b[2]), { locked = true, repeating = b[3] })
  else
    hl.bind(b[1], b[2], b[3])
  end
end
