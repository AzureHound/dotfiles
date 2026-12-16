{
  lib,
  name,
  config,
  ...
}:

let
  nfsOpts = [
    "nfsvers=4.2"
    "rsize=65536"
    "wsize=65536"
    "noatime"
    "soft"
    "timeo=15"
    "retrans=2"
    "x-systemd.automount"
    "x-systemd.idle-timeout=600"
  ];

  cfg = config.pixel.system.networking.nfs;
in

{
  options.pixel.system.networking.nfs = {
    enable = lib.mkEnableOption "NFS client mounts";
  };

  config = lib.mkIf cfg.enable {
    systemd.tmpfiles.rules = [
      "d /mnt/nfs 0755 ${name} users -"
    ];

    fileSystems."/mnt/nfs/Legion" = {
      device = "10.10.0.4:/";
      fsType = "nfs";
      options = nfsOpts;
    };

    fileSystems."/mnt/nfs/Cloud" = {
      device = "10.10.0.5:/mnt/Volume/Cloud";
      fsType = "nfs";
      options = nfsOpts;
    };

    fileSystems."/mnt/nfs/Media" = {
      device = "10.10.0.5:/mnt/Volume/Media";
      fsType = "nfs";
      options = nfsOpts;
    };
  };
}
