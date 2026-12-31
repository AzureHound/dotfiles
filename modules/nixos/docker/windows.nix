{
  lib,
  pkgs,
  name,
  config,
  ...
}:

let
  inherit (lib.modules) mkIf;

  cfg = config.pixel.docker.windows;
  dockerCfg = config.pixel.services.docker;

  userHome = config.users.users.${name}.home;
  winConfigDir = "${userHome}/dotfiles/config/windows";
  winShareDir = "${config.home-manager.users.${name}.xdg.dataHome}/windows";

  README = pkgs.writeText "README.md" ''
    ```ps1
    PowerShell -ExecutionPolicy Bypass -File \\host.lan\Data\apps.ps1
    ```
  '';
in

{
  options.pixel.docker.windows = {
    enable = lib.mkEnableOption "Windows container";
  };

  config = mkIf (dockerCfg.enable && cfg.enable) {
    environment.systemPackages = [ pkgs.iptables ];

    networking.firewall = {
      allowedTCPPorts = [
        8006
        3389
      ];
      allowedUDPPorts = [ 3389 ];
      trustedInterfaces = [ "lan" ];

      extraForwardRules = ''
        iifname "enp7s0" oifname "lan" accept
        iifname "lan" oifname "enp7s0" accept
      '';
    };

    virtualisation.oci-containers.containers.windows = {
      image = "dockurr/windows";
      autoStart = true;
      environment = {
        VERSION = "11";
        CPU_CORES = "4";
        RAM_SIZE = "8G";
        DISK_SIZE = "60G";
        DEBUG = "Y";
      };
      ports = [
        "8006:8006"
        "3389:3389/tcp"
        "3389:3389/udp"
        "2222:22"
      ];
      volumes = [
        "windows-storage:/storage"
        "${userHome}/Sync/Win11_x64.iso:/boot.iso"
        "${winConfigDir}/autounattend.xml:/custom.xml"
        "${winShareDir}:/shared:rw"
      ];
      extraOptions = [
        "--name=windows"
        "--privileged"
        "--cap-add=NET_ADMIN"
        "--device=/dev/kvm"
        "--device=/dev/net/tun"
        # "--restart=unless-stopped"
        "--stop-timeout=120"
        "--network=lan"
      ];
    };

    systemd.tmpfiles.rules = [
      "d ${winShareDir} 0777 ${name} users -"
      "L+ ${winShareDir}/apps.ps1 - - - - ${winConfigDir}/apps.ps1"
      "L+ ${winShareDir}/README.md - - - - ${README}"
    ];
  };
}
