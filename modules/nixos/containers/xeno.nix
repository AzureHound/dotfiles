{
  lib,
  pkgs,
  config,
  ...
}:

let
  inherit (lib.modules) mkIf;
in

{
  config = mkIf config.pixel.system.containers.enable {
    containers.xeno = {
      autoStart = true;
      privateNetwork = true;
      macvlans = [ "enp10s0" ];

      config = {
        environment.systemPackages = with pkgs; [
          curl
          git
          vim
        ];

        users.users.Len = {
          isNormalUser = true;
          extraGroups = [ "wheel" ];
          initialPassword = "Snowflake";
        };

        networking = {
          interfaces."mv-enp10s0".ipv4.addresses = [
            {
              address = "10.10.0.20";
              prefixLength = 24;
            }
          ];
          defaultGateway = "10.10.0.1";
          nameservers = [ "1.1.1.1" ];
        };

        system.stateVersion = config.system.stateVersion;
      };
    };
  };
}
