{ lib, config, ... }:

let
  cfg = config.pixel.docker.ubuntu;
  dockerCfg = config.pixel.services.docker;
in

{
  options.pixel.docker.ubuntu = {
    enable = lib.mkEnableOption "Ubuntu container";
  };

  config = lib.mkIf (dockerCfg.enable && cfg.enable) {
    virtualisation.oci-containers.containers.ubuntu = {
      image = "ubuntu:22.04";
      autoStart = true;
      cmd = [
        "/bin/bash"
        "-lc"
        ''
          export DEBIAN_FRONTEND=noninteractive
          apt-get update
          apt-get upgrade -y
          apt-get install -y git python3 python3-pip python3-venv wget vim
          exec /bin/bash
        ''
      ];
      volumes = [
        "ubuntu-storage:/root"
      ];
      extraOptions = [
        "--name=ubuntu"
        "--tty"
        "--interactive"
        # "--restart=always"
        "--network=lan"
      ];
    };
  };
}
