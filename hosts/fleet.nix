{
  lib,
  name,
  config,
  options,
  ...
}:

let
  inherit (lib.lists) optional;
  inherit (lib.options) mkOption;
  inherit (lib.types)
    anything
    attrsOf
    deferredModule
    enum
    listOf
    nullOr
    str
    submodule
    ;

  address = mkOption {
    type = nullOr str;
    default = null;
  };

  files = builtins.filter builtins.pathExists (
    map (file: ./${name}/${file}) [
      "default.nix"
      "disko.nix"
      "hardware.nix"
    ]
  );

  pixel = removeAttrs config (builtins.attrNames options);
in

{
  freeformType = attrsOf anything;

  options = {
    arch = mkOption {
      type = str;
      default = "x86_64";
    };

    class = mkOption {
      type = enum [
        "nixos"
        "darwin"
        "iso"
        "unmanaged"
      ];
      default = "nixos";
    };

    ipv4 = address;
    ipv6 = address;
    wakeOnLan = address;

    relay = mkOption {
      type = nullOr (submodule {
        options = {
          via = mkOption {
            type = str;
          };

          services = mkOption {
            type = listOf str;
          };
        };
      });
      default = null;
    };

    modules = mkOption {
      type = listOf deferredModule;
      readOnly = true;
      internal = true;
      default =
        files
        ++ optional (pixel != { }) {
          _file = ./fleet.toml;
          inherit pixel;
        };
    };
  };
}
