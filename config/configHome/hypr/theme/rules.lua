-- █   █ █ █▄ █ █▀▄ █▀█ █ █ █   █▀█ █ █ █   █▀▀ █▀
-- █▄▀▄█ █ █ ▀█ █▄▀ █▄█ ▀▄▀▄▀   █▀▄ █▄█ █▄▄ ██▄ ▄█

local center_float = "^(.*xdg-desktop-portal-gtk.*)$"
local center_float_title =
  "^(Open.*|Save.*|All Files|[Cc]hoose.*|.*wants to (open|save).*)$|^(.*(Add|Exclude|Include) (File|Folder|Directory).*)$|^(.*Select (Image|Move Destination|Extract Destination).*)$|^(.*(Library|Backup Location|File Upload|Install from VSIX|QEMU/KVM - Connection Details|Steam Settings|Profile Name|Open database|Open folder as vault|Open videos or images to compare).*)$"
local center_float_large =
  "^(.*com\\.gabm\\.satty.*|.*Impression.*|.*iwgtk.*|.*mpv.*|.*org\\.gnome\\.Decibels.*|.*Overskride.*|.*pwvucontrol.*|.*qimgv.*|.*swayimg.*)$"

local cal = "^(org\\.gnome\\.Calculator)$"
local keepassxc = "^(.*keepassxc.*)$"
local localsend = "^(.*localsend.*|.*Share.*)$"
local pip = "^(.*Picture.?in.?[Pp]icture.*)$"
local preview = "^(.*org\\.gnome\\.NautilusPreviewer.*)$"
local scrcpy = "^(.*scrcpy.*)$"
local screensaver = "^(.*screensaver.*)$"
local steam = "^(.*steam_app.*)$"
local thunderbird = "^(.*thunderbird.*)$"
local tmux = "^(.*multiplexer.*)$"
local videobridge = "^(.*xwaylandvideobridge.*)$"
local webcam = "^(.*Webcam.*)$"
local windows = "^(.*RAIL:.*)$"
local yazi = "^(terminal filechooser)$"
local zathura = "^(.*zathura.*)$"

local window_rules = {
  -- Base Rules
  {
    match = { class = center_float },
    float = true,
    center = true,
    size = "(monitor_w*0.5) (monitor_h*0.5)",
  },
  {
    match = { title = center_float_title },
    float = true,
    center = true,
    size = "(monitor_w*0.7) (monitor_h*0.7)",
  },
  {
    match = { class = center_float_large },
    float = true,
    center = true,
    size = "(monitor_w*0.7) (monitor_h*0.7)",
  },

  -- Floats
  {
    match = {
      title = "branchdialog|confirm|confirmreset|dialog|download|error|file_progress|splash|notification",
    },
    float = true,
  },
  {
    match = { title = "^(?i).*bitwarden.*$" },
    float = true,
    size = "1278 812",
    move = "321 134",
  },

  -- Workspaces
  { match = { class = "^(.*zen.*)$" }, workspace = "2" },
  -- { match = { class = "^(.*[Ff]irefox.*)$" }, workspace = "3" },
  { match = { class = "^(.*virt-manager.*)$" }, workspace = "9" },

  -- Gaming
  { match = { class = "^(.*cemu.*|.*eden.*|.*steam_app.*|.*gamescope.*)$" }, workspace = "9" },
  { match = { class = "^(.*[Ss]team.*)$" }, workspace = "9 silent" },
  { match = { class = "^(steam_app_.*)$" }, workspace = "10" },

  -- Media
  { match = { class = "^(.*kdenlive.*)$" }, workspace = "6" },
  { match = { class = "^(.*[Ss]potify.*)$" }, workspace = "7 silent" },
  { match = { class = "^(.*thunderbird.*)$" }, workspace = "8 silent" },

  -- Productivity/Dev
  { match = { class = "^(.*VSCodium.*|.*neovide.*)$" }, workspace = "4" },
  { match = { class = "^(.*obsidian.*)$" }, workspace = "8 silent" },

  -- Apps
  {
    match = { class = keepassxc },
    float = true,
    center = true,
    -- size = "(monitor_w*0.35) (monitor_h*0.9)",
  },
  {
    match = { class = localsend },
    float = true,
    center = true,
  },
  {
    match = { class = preview },
    float = true,
    center = true,
    size = "(monitor_w*0.44) (monitor_h*0.96)",
  },
  {
    match = { class = scrcpy },
    float = true,
    center = true,
  },
  {
    match = { title = "^(.*Pixel 4a.*)$|(.*Pixel 9a.*)" },
    move = "(monitor_w*0.75) (monitor_h*0.02)",
  },
  {
    match = { class = steam },
    no_anim = true,
    no_blur = true,
    opacity = "1 1",
    immediate = true,
    fullscreen = true,
    idle_inhibit = "always",
  },
  {
    match = { title = yazi },
    float = true,
    center = true,
    size = "(monitor_w*0.84) (monitor_h*0.84)",
  },
  {
    match = { class = cal },
    float = true,
    center = true,
    size = "360 616",
  },
  {
    match = { class = thunderbird, title = "^(.*Write.*)" },
    float = true,
    center = true,
    size = "(monitor_w*0.7) (monitor_h*0.8)",
  },
  {
    match = { class = zathura },
    float = true,
    center = true,
    size = "(monitor_w*0.35) (monitor_h*0.9)",
    opacity = "1 override",
  },

  -- Picture-in-Picture
  {
    match = { title = pip },
    float = true,
    pin = true,
    opacity = "1 override",
    border_size = 0,
    no_initial_focus = true,
    keep_aspect_ratio = true,
    focus_on_activate = false,
    size = "(monitor_w*0.26) (monitor_h*0.26)",
    move = "(monitor_w*0.734) (monitor_h*0.009)",
    -- move = "(monitor_w*0.734) (monitor_h*0.049)",
  },

  -- Screensaver
  {
    match = { class = screensaver },
    float = true,
    no_anim = true,
    fullscreen = true,
  },

  -- Screensharing with xWayland Apps
  {
    match = { class = videobridge },
    no_anim = true,
    no_blur = true,
    max_size = "1 1",
    no_initial_focus = true,
    opacity = "0.0 override 0.0 override",
  },

  -- TMUX
  {
    match = { class = tmux },
    no_anim = true,
    workspace = "1",
    -- fullscreen = true,
  },

  -- Webcam Overlay
  {
    match = { title = webcam },
    pin = true,
    float = true,
    no_dim = true,
    no_anim = true,
    border_size = 0,
    move = "1457 813",
    -- move = "(monitor_w-463) (monitor_h-267)",
    no_initial_focus = true,
  },

  -- Windows VM
  {
    match = { class = windows },
    rounding = 0,
    opacity = "1 override 1 override 1 override",
    border_color = "rgba(8aadf4ff) rgba(b7bdf8ff)",
  },

  -- █▀█ █ █ █   █▀▀ █▀
  -- █▀▄ █▄█ █▄▄ ██▄ ▄█

  { match = { class = ".*" }, suppress_event = "maximize" },

  { match = { class = "^(xdg-desktop-portal-gtk)$", title = "^(Open With…)$" }, animation = "fade" },

  { match = { class = "^(kitty|footclient|ghostty|codium)$" }, opacity = "0.84 override 0.84 override" },
  {
    match = {
      class = "^(.*brave.*|.*mpv.*|.*eden.*|.*org\\.gnome\\.Nautilus.*|.*org\\.gnome\\.NautilusPreviewer.*|.*org\\.kde\\.kdenlive.*|.*wob.*|.*zen.*)$",
    },
    opacity = "1 override",
  },
  { match = { class = "^(.*obsidian.*)$" }, no_screen_share = true },
  { match = { class = "^(.*[Ss]potify.*)$" }, no_initial_focus = true },
  { match = { class = "^(.*[Ss]potify.*)$" }, idle_inhibit = "focus" },
  { match = { class = "^(.*mpv.*|.*[Ff]irefox.*|.*zen.*)$" }, idle_inhibit = "fullscreen" },
  { match = { class = "^(.*kitty.*|.*footclient.*)$", float = 1 }, rounding = 10 },

  {
    match = { class = "^$", title = "^$", xwayland = 1, float = 1, fullscreen = 0, pin = 0 },
    no_focus = true,
  },

  { match = { float = 0 }, no_shadow = true },
  { match = { fullscreen = 1 }, no_blur = true },
  { match = { tag = "noidle" }, idle_inhibit = "always" },

  { match = { title = "Choose a color" }, animation = "fade" },
  { match = { title = "^(.*is sharing (your screen|a window)\\.)$" }, workspace = "special silent" },

  { match = { title = "^(.*cava.*)$" }, animation = "slide" },
  {
    match = { title = "^(Sign in to Steam)$" },
    no_initial_focus = true,
    focus_on_activate = false,
  },
}

-- █   ▄▀█ █▄█ █▀▀ █▀█  █▀█ █ █ █   █▀▀ █▀
-- █▄▄ █▀█  █  ██▄ █▀▄  █▀▄ █▄█ █▄▄ ██▄ ▄█

local layer_rules = {
  { match = { namespace = "slapper|hyprlock|selection|recording-indicator|wallpicker" }, animation = "fade" },
  { match = { namespace = "wob|steam|hyprpaper|hyprpicker|selection|screenshot|screenshot-editor" }, no_anim = true },
  {
    match = { namespace = "rofi" },
    animation = "default",
    blur = true,
    -- dim_around = true,
    ignore_alpha = 0,
  },
  {
    match = { namespace = "swaync-(control-center|notification-window)" },
    ignore_alpha = 0,
    animation = "slide",
  },
  { match = { namespace = "waybar" }, blur = true, ignore_alpha = 0 },
  { match = { namespace = "zen" }, no_screen_share = true },
}

-- Apply Rules
for _, r in ipairs(window_rules) do
  hl.window_rule(r)
end

for _, r in ipairs(layer_rules) do
  hl.layer_rule(r)
end
