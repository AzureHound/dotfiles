{ lib, config, ... }:

let
  inherit (lib.attrsets) mapAttrsToList;
  inherit (lib.lists) optionals;
  inherit (lib.modules) mkIf;
  inherit (lib.options) mkOption;
  inherit (lib.strings) concatStringsSep;
  inherit (lib.types) attrsOf listOf str;

  cfg = config.pixel.system.security.u2f;

  mappings = concatStringsSep "\n" (mapAttrsToList (user: keys: "${user}:${concatStringsSep ":" keys}") cfg.keys);
in

{
  options.pixel.system.security.u2f = {
    appId = mkOption {
      type = str;
      default = "pam://$HOSTNAME";
    };

    origin = mkOption {
      type = str;
      default = "pam://$HOSTNAME";
    };

    keys = mkOption {
      type = attrsOf (listOf str);
      default = { };
    };
  };

  config = mkIf cfg.enable {
    warnings = optionals (!config.pixel.device.capabilities.yubikey) [
      "U2F is enabled but pixel.device.capabilities.yubikey is false."
    ];

    environment.etc = mkIf (cfg.keys != { }) {
      "u2f-mappings".text = "${mappings}\n";
    };

    security.pam.u2f.settings = {
      appid = cfg.appId;
      inherit (cfg) origin;
    }
    // (if cfg.keys == { } then { } else { authfile = "/etc/u2f-mappings"; });
  };
}
