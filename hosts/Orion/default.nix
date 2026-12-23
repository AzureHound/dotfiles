{
  pkgs,
  name,
  inputs,
  ...
}:

{
  imports = [
    inputs.disko.nixosModules.disko
    inputs.mz0380.nixosModules.default
  ];

  hardware.mz0380.enable = true;

  boot.loader.systemd-boot.consoleMode = "max";

  services = {
    displayManager.defaultSession = "hyprland";
    hardware.openrgb = {
      enable = true;
      package = pkgs.openrgb-with-all-plugins;
      motherboard = "amd";
      server.port = 6742;
    };
    logind.settings.Login.HandlePowerKey = "poweroff";
    ollama.package = pkgs.ollama-cuda;
  };

  systemd = {
    services.ollama.serviceConfig = {
      DeviceAllow = [
        "/dev/nvidia0"
        "/dev/nvidiactl"
        "/dev/nvidia-uvm"
        "/dev/nvidia-modeset"
      ];
    };

    tmpfiles.settings = {
      "games" = {
        "/mnt/games".d = {
          mode = "0755";
          user = name;
          group = "users";
        };
      };

      "legion" = {
        "/mnt/Legion".d = {
          mode = "0755";
          user = name;
          group = "users";
        };
      };
    };
  };
}
