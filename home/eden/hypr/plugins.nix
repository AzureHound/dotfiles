{
  lib,
  pkgs,
  config,
  ...
}:

let
  inherit (lib.modules) mkIf;

  hyprexpo = pkgs.callPackage (pkgs.fetchFromGitHub {
    owner = "sandwichfarm";
    repo = "hyprexpo";
    rev = "v0.57.2+1";
    hash = "sha256-6RHapQW788rBE2DlNFmfClYZLX65ugr4bT/HV9SJbIc=";
  }) { };
in

{
  config = mkIf config.programs.hyprland.enable {
    wayland.windowManager.hyprland = {
      plugins = [
        hyprexpo
        # pkgs.hyprlandPlugins.csgo-vulkan-fix
      ];
    };
  };
}