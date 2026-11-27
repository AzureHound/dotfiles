{
  lib,
  self,
  name,
  config,
  ...
}:

let
  inherit (lib.lists) optional;
  inherit (lib.modules) mkIf mkDefault;
  inherit (lib.options) mkOption mkEnableOption;
  inherit (lib.strings) concatStringsSep;
  inherit (lib.types)
    bool
    enum
    listOf
    nullOr
    str
    ;

  inherit (config.services) tailscale;
  inherit (self.lib) mkSecret;

  cfg = config.pixel.system.networking.tailscale;
in

{
  options.pixel.system.networking.tailscale = {
    enable = mkEnableOption "Tailscale VPN" // {
      # default = true;
    };

    tailnet = mkOption {
      type = nullOr str;
      default = null;
    };

    acceptDns = mkOption {
      type = bool;
      default = config.services.resolved.enable;
    };

    advertiseRoutes = mkOption {
      type = listOf str;
      default = [ ];
    };

    exitNode = mkOption {
      type = nullOr str;
      default = null;
    };

    lan = mkOption {
      type = listOf str;
      default = [ "10.10.0.0/24" ];
    };

    mode = mkOption {
      type = enum [
        "client"
        "server"
      ];
      default = "client";
    };
  };

  config = mkIf cfg.enable {
    sops.secrets.tailscale = mkSecret { file = "tailscale"; };

    networking = {
      firewall.trustedInterfaces = [ "${tailscale.interfaceName}" ];
      search = mkIf (!cfg.acceptDns && cfg.tailnet != null) [ cfg.tailnet ];
    };

    services.tailscale = {
      enable = true;
      permitCertUid = "root";
      openFirewall = true;
      useRoutingFeatures = mkDefault (if cfg.mode == "server" then "both" else "client");
      authKeyFile = config.sops.secrets.tailscale.path;
      extraUpFlags = mkDefault (
        [
          "--operator=${name}"
        ]
        ++ optional (cfg.exitNode != null) "--exit-node=${cfg.exitNode}"
        ++ optional (cfg.mode == "client") "--accept-routes=true"
        ++ optional (cfg.mode == "server") "--advertise-exit-node"
        ++ optional (cfg.mode == "server" && cfg.lan != [ ]) "--advertise-routes=${concatStringsSep "," cfg.lan}"
      );
      extraSetFlags = optional (!cfg.acceptDns) "--accept-dns=false";
    };

    systemd.services = {
      # https://wiki.nixos.org/wiki/Tailscale#Native_nftables_Support_(Modern_Setup)
      tailscaled.environment = mkIf config.networking.nftables.enable {
        TS_DEBUG_FIREWALL_MODE = "nftables";
      };

      tailscaled-set = mkIf (tailscale.extraSetFlags != [ ]) {
        serviceConfig.RemainAfterExit = true;
      };
    };
  };
}
