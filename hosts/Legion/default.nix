{ pkgs, inputs, ... }:

{
  imports = [
    inputs.disko.nixosModules.disko
  ];

  pixel.system.networking.tailscale.advertiseRoutes = [ "10.10.0.0/24" ];

  services.openthread-border-router.backboneInterfaces = [ "eth0" ];

  environment.systemPackages = with pkgs; [ ];
}
