{
  lib,
  self,
  config,
  ...
}:

let
  inherit (lib.modules) mkIf;
  inherit (lib.options) mkOption;
  inherit (lib.types) attrsOf submodule;

  fleet = config.pixel.fleet.${config.networking.hostName} or { };
  wakeOnLan = fleet.wakeOnLan or null;
in

{
  options.pixel.fleet = mkOption {
    type = attrsOf (submodule "${self}/hosts/fleet.nix");
    default = { };
  };

  config = {
    pixel.fleet = lib.trivial.importTOML "${self}/hosts/fleet.toml";

    networking = mkIf (wakeOnLan != null) {
      interfaces.${wakeOnLan}.wakeOnLan.enable = true;
      firewall.allowedUDPPorts = [ 9 ];
    };
  };
}
