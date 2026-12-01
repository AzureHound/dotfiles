{ config, ... }:

{
  programs.mpvpaper = {
    enable = config.programs.hyprland.enable && !config.services.hyprpaper.enable && !config.programs.quickshell.enable;

    pauseList = ''
      obs
    '';

    stopList = "";
  };
}
