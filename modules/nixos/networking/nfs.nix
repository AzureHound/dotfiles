{
  lib,
  name,
  config,
  ...
}:

let
  NAS = "10.10.0.5";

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

  mkMount = ip: export: {
    device = "${ip}:${export}";
    fsType = "nfs";
    options = nfsOpts;
  };

  cfg = config.pixel.system.networking.nfs;
in

{
  options.pixel.system.networking.nfs = {
    enable = lib.mkEnableOption "NFS mounts";
  };

  config = lib.mkIf cfg.enable {
    systemd.tmpfiles.rules = [
      "d /mnt/nfs 0755 ${name} users -"
    ];

    fileSystems = {
      "/mnt/nfs/Cloud" = mkMount NAS "/mnt/Volume/Cloud";
      "/mnt/nfs/Media" = mkMount NAS "/mnt/Volume/Media";
    };
  };
}
