{ pkgs, inputs, ... }:

removeAttrs (pkgs.lib.customisation.makeScope pkgs.newScope (
  self:

  let
    pkg = file: self.callPackage file { };
  in

  {
    inherit inputs;

    banana-cursor = pkg ./banana-cursor.nix;
    cbonsai = pkg ./cbonsai.nix;
    exiv2-thumbnailer = pkg ./exiv2-thumbnailer.nix;
    hastty = pkg ./hastty.nix;
    longshot = pkg ./longshot.nix;
    mechsim = pkg ./mechsim.nix;
    mushroom-strategy = pkg ./mushroom-strategy.nix;
    packet = pkg ./packet.nix;

    update-pins = pkg ./update-pins/pkg.nix;
  }
)) [ "inputs" ]
