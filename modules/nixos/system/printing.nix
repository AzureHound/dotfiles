{
  lib,
  pkgs,
  config,
  ...
}:

let
  inherit (lib.modules) mkIf mkDefault;
  inherit (lib.options) mkEnableOption;

  cfg = config.pixel.system.printing;
in

{
  options.pixel.system.printing = {
    enable = mkEnableOption "printing";
  };

  config = mkIf cfg.enable {
    services.printing = {
      enable = true;

      drivers = with pkgs; [
        cnijfilter2
        ghostscript_headless
        gutenprint
        # hplip
      ];
    };

    # Nework discovery
    pixel.system.discovery.enable = mkDefault true;
  };
}
