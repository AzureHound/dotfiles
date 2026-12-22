{ config, ... }:

let
  inherit (config.xdg) configHome;
  inherit (config.home) homeDirectory;
in

{
  sops.secrets = {
    forge = {
      path = configHome + "/forge/config";
    };

    gust = {
      path = configHome + "/gust/auth.json";
    };

    # nix-auth-tokens = { };

    wakapi = {
      path = homeDirectory + "/.wakatime.cfg";
    };
  };
}
