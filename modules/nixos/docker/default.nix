{
  lib,
  pkgs,
  self,
  config,
  ...
}:

let
  inherit (lib.modules) mkIf;
  inherit (self.lib) mkService;

  cfg = config.pixel.services.docker;
in

{
  imports = [
    (mkService "docker" { })

    ./ubuntu.nix
    ./windows.nix
  ];

  config = mkIf cfg.enable {
    virtualisation = {
      docker = {
        enable = true;
        autoPrune.enable = true;
      };

      oci-containers.backend = "docker";
    };

    environment.systemPackages = with pkgs; [
      # docker-buildx
      docker-compose
    ];

    systemd.services.docker-network-lan = {
      after = [ "docker.service" ];
      requires = [ "docker.service" ];
      before = [
        "docker-windows.service"
        "docker-ubuntu.service"
      ];
      wantedBy = [ "multi-user.target" ];
      serviceConfig = {
        Type = "oneshot";
        RemainAfterExit = true;
        ExecStart = "${pkgs.runtimeShell} -c '${pkgs.docker}/bin/docker network inspect lan >/dev/null 2>&1 || ${pkgs.docker}/bin/docker network create lan'";
      };
    };
  };
}
