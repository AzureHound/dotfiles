{
  pkgs,
  config,
  extpkgs,
  mkCfgLink,
  ...
}:

{
  programs.vicinae = {
    enable = config.pixel.profiles.graphical.enable && pkgs.stdenv.hostPlatform.isDarwin;

    enableFirefoxIntegration = false;
    enableLibrewolfIntegration = false;

    settings = {
      window.opacity = 1;
      telemetry.system_info = false;
      tray.enabled = false;
      compact_mode.enabled = true;
    };

    extensions = [
      extpkgs.vicinae-extensions-nix
    ];
  };

  # xdg.configFile = mkCfgLink [ "vicinae/settings.json" ];

  # Theme
  catppuccin.vicinae.enable = false;
}
