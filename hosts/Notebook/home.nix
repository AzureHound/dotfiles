{
  lib,
  pkgs,
  mkScptLink,
  ...
}:

let
  inherit (lib.modules) mkAfter;
in

{
  pixel = {
    profiles = {
      development.enable = true;
      # pentesting.enable = true;

      media = {
        # editing.enable = true;
        listening.enable = true;
        # streaming.enable = true;
        watching.enable = true;
      };
    };
  };

  programs = {
    chromium.enable = true;
    firefox.enable = true;
    foot.enable = true;
    # java.enable = true;
    # kitty.enable = true;
    # libreoffice.enable = true;
    # noctalia.enable = true;
    qutebrowser.enable = true;
    rofi.enable = true;
    rmpc.enable = true;
    sway.enable = true;
    thunderbird.enable = true;
    zsh.enable = true;

    tmux.extraConfig = mkAfter ''
      set -g status off
    '';
  };

  services.syncthing.enable = true;

  home.packages = with pkgs; [
    brightnessctl
    # libreoffice-fresh
    simple-scan
    swaybg
  ];

  # Symlinks
  home.scripts = mkScptLink [
    "battery"
    "caffeine"
  ];

  # ignore .desktop
  ign.desktop = [
    "zen-beta.desktop"
  ];
}
