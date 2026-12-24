{
  lib,
  pkgs,
  config,
  ...
}:

let
  inherit (lib.modules) mkIf;
  inherit (lib.options) mkOption;
  inherit (lib) types;
in

{
  imports = [
    ./amd.nix
    ./intel.nix
    ./nvidia.nix
  ];

  options.pixel.device.gpu = mkOption {
    type = types.nullOr (
      types.enum [
        "amd"
        "intel"
        "nvidia"
      ]
    );
    default = null;
  };

  config = mkIf (config.pixel.device.gpu != null) {
    environment.systemPackages = with pkgs; [ nvtop ];
  };
}
