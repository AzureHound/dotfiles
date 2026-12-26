{
  pkgs,
  mkCfgLink,
  mkScptLink,
  ...
}:

{
  pixel = {
    profiles = {
      development.enable = true;
      # pentesting.enable = true;

      media = {
        # editing.enable = true;
        listening.enable = true;
        # streaming.enable = true;
        videoediting.enable = true;
        watching.enable = true;
      };
    };
  };

  programs = {
    # chromium.enable = true;
    # fish.enable = true;
    # gallery-dl.enable = true;
    hyprland.enable = true;
    kitty.enable = true;
    # libreoffice.enable = true;
    # noctalia.enable = true;
    # nushell.enable = true;
    quickshell.enable = true;
    qutebrowser.enable = true;
    thunderbird.enable = true;
    zen-browser.enable = true;
    zsh.enable = true;

    firefox = {
      enable = true;

      policies = {
        SanitizeOnShutdown = {
          Cache = true;
          Cookies = true;
          History = true;
          OfflineApps = true;
          Sessions = true;
          SiteSettings = true;
        };
      };
    };
  };

  services = {
    ollama.enable = true;
    syncthing.enable = true;
  };

  home.packages = with pkgs; [
    asciiquarium-transparent
    # davinci-resolve
    # distrobox
    discord
    # easyeffects
    field-monitor
    hyprpicker
    # hyprpolkitagent
    liquidctl
    # lsfg-vk
    # lsfg-vk-ui
    pipes
    pyprland
    qemu
    terminal-rain-lightning
    # upscaler
    # vkbasalt
    # vscodium
    # waybar
    wl-freeze

    ## games
    # amethyst-mod-manager
    # cemu
    # dolphin-emu
    # eden
    greenlight-stream
    longshot
    # pcsx2
    # rpcs3
    # shadps4
    # xenia-canary

    # _2048-in-terminal
    # chess-tui
    # nethack
    # stockfish # Chess Engine
    # vitetris
  ];

  # Symlinks
  home.scripts = mkScptLink [
    "game-id"
    "rig"
    "windows"
  ];

  xdg.configFile = mkCfgLink [
    # "lsfg-vk"
    "OpenRGB"
    "pypr"
    # "vkBasalt"
  ];
}
