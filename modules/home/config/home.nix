{
  lib,
  pkgs,
  config,
  osConfig,
  mkHomeLink,
  mkCfgLink,
  mkDataLink,
  mkBinLink,
  mkIgLink,
  ...
}:

let
  inherit (lib.modules) mkIf mkMerge;
in

{
  config = mkMerge [
    (mkIf (pkgs.stdenv.hostPlatform.isLinux && osConfig.pixel.services.docker.enable) {
      home.file = mkHomeLink [ ];
    })

    (mkIf config.pixel.profiles.graphical.enable {
      home = {
        file = mkMerge [
          (mkHomeLink [ ".face" ])
          {
            ".czrc" = (mkCfgLink [ "czg" ])."czg";
            ".local/share/fonts" = (mkDataLink [ "fonts" ])."fonts";
          }
        ];

        bin = mkBinLink [ ];
      };

      xdg.dataFile = mkIf pkgs.stdenv.hostPlatform.isLinux (mkIgLink config.ign.desktop);
    })
  ];
}
