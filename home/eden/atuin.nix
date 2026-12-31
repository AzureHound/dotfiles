{ config, ... }:

{
  programs.atuin = {
    inherit (config.pixel.profiles.workstation) enable;

    # flags = [ "--disable-up-arrow" ];

    settings = {
      update_check = false;
      # sync_address = "https://atuin.softshell.duckdns.org";
      # sync_frequency = "5m";
      search_mode = "daemon-fuzzy";
      style = "auto";
      enter_accept = true;
      keymap_mode = "vim-insert";
      tmux = {
        enabled = true;
        width = "96%";
        height = "100%";
      };
      sync.records = true;
      daemon = {
        enabled = true;
        autostart = true;
      };
      logs.dir = "~/.local/state/atuin";
      ai.enabled = false;
    };
  };
}
