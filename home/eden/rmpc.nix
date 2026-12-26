{
  lib,
  self,
  pkgs,
  config,
  mkCfgLink,
  ...
}:

let
  inherit (lib.modules) mkIf;

  cfg = "${self}/config/configHome/rmpc";
in

{
  config =
    mkIf (pkgs.stdenv.hostPlatform.isLinux && config.pixel.profiles.media.listening.enable && config.programs.rmpc.enable)
      {
        programs.rmpc = {
          config = builtins.readFile "${cfg}/config.ron";
        };

        xdg = {
          configFile = mkCfgLink [ "rmpc/themes" ];

          desktopEntries = {
            rmpc = {
              name = "rmpc";
              noDisplay = true;
            };
          };
        };
      };
}
