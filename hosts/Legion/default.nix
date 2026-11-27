{ pkgs, inputs, ... }:

{
  imports = [
    inputs.disko.nixosModules.disko
    inputs.nixos-raspberrypi.nixosModules.raspberry-pi-5.base
    inputs.nixos-raspberrypi.nixosModules.raspberry-pi-5.bluetooth
    inputs.nixos-raspberrypi.nixosModules.raspberry-pi-5.page-size-16k
    inputs.nixos-raspberrypi.nixosModules.usb-gadget-ethernet

    ./disko.nix
  ];

  pixel.system.networking.tailscale.advertiseRoutes = [ "10.10.0.0/24" ];

  boot.loader.raspberry-pi.bootloader = "kernel";

  services.openthread-border-router.backboneInterfaces = [ "eth0" ];

  environment.systemPackages = with pkgs; [
    libraspberrypi
    raspberrypi-eeprom
  ];
}
