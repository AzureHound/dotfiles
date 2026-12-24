{ pkgs, ... }:

let
  pkg = file: pkgs.callPackage file { };
in

{
  banana-cursor = pkg ./banana-cursor.nix;
  cbonsai = pkg ./cbonsai.nix;
  greenlight = pkg ./greenlight.nix;
  hastty = pkg ./hastty.nix;
  longshot = pkg ./longshot.nix;
  mechsim = pkg ./mechsim.nix;
  packet = pkg ./packet.nix;
}
