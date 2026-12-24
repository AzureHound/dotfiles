{ config, osConfig, ... }:

let
  inherit (config.pixel.programs) defaults;
in

{
  sops.secrets.ha_token = { };

  home.sessionVariables = {
    EDITOR = defaults.editor;
    VISUAL = defaults.editor;
    GIT_EDITOR = defaults.editor;
    TERMINAL = defaults.terminal;
    SYSTEMD_PAGERSECURE = true;
    PAGER = defaults.pager;
    MANPAGER = defaults.manpager;

    DO_NOT_TRACK = 1;
    FLAKE = osConfig.pixel.environment.flakePath;

    HA_URL = "http://10.10.0.4:8123";
    HA_TOKEN = "$(cat ${config.sops.secrets.ha_token.path})";
  };
}
