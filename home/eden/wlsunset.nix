{ config, ... }:

{
  services.wlsunset = {
    inherit (config.programs.sway) enable;

    latitude = 23.83;
    longitude = 91.28;

    temperature = {
      night = 4000;
      day = 6500;
    };
  };
}
