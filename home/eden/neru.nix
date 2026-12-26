{
  lib,
  pkgs,
  config,
  inputs,
  ...
}:

let
  inherit (lib.modules) mkIf;
in

{
  imports = [ inputs.neru.homeManagerModules.default ];

  config = mkIf config.pixel.profiles.graphical.enable {
    services.neru = {
      enable = true;
      package = pkgs.neru-source;

      settings = {
        hotkeys = {
          "Super+Shift+Space" = "hints --action left_click";
          "Super+Shift+S" = "scroll";
        };

        hints = {
          strategy = "contour";
          chars = "fjdkslaghqweioprutymvnczxb";
        };
      };
    };
  };
}
