{
  lib,
  pkgs,
  config,
  inputs,
  ...
}:

let
  inherit (lib) mkIf;

  macchiato = ''
    primary = "#8aadf4"
    on_primary = "#24273a"
    primary_container = "#363a4f"
    on_primary_container = "#cad3f5"

    secondary = "#b7bdf8"
    on_secondary = "#24273a"
    secondary_container = "#494d64"
    on_secondary_container = "#cad3f5"

    tertiary = "#c6a0f6"
    on_tertiary = "#24273a"
    tertiary_container = "#5b6078"
    on_tertiary_container = "#f5bde6"

    error = "#ed8796"
    on_error = "#24273a"
    error_container = "#ee99a0"
    on_error_container = "#181926"

    surface = "#24273a"
    surface_container_low = "#1e2030"
    surface_container = "#24273a"
    surface_container_high = "#363a4f"
    surface_container_highest = "#494d64"
    on_surface = "#cad3f5"
    on_surface_variant = "#a5adcb"

    outline_variant = "#5b6078"
    hover = "#363a4f"
    on_hover = "#f4dbd6"
    shadow = "#181926"
    scrim = "#181926"
  '';
in

{
  imports = [ inputs.luciole.homeModules.default ];

  config = mkIf (pkgs.stdenv.hostPlatform.isLinux && config.pixel.profiles.graphical.enable) {
    programs.luciole = {
      enable = true;

      settings = {
        schema_version = 1;
        browser = {
          always_show_status_bar = true;
          always_show_tab_bar = false;
          chooser_show_hidden = true;
          chooser_show_preview = true;
          chooser_view_mode = "grid";
          color_scheme = "auto";
          compact_menus = false;
          density = "comfortable";
          directories_first = false;
          show_close_buttons = false;
          show_hidden = true;
          show_new_folder_button = false;
          show_parent_button = false;
          show_sidebar_button = false;
          show_sort_button = false;
          show_view_switch = false;
          single_click_location_edit = true;
          thumbnail_checkerboard = false;
          typing_mode = "filter";
          view_mode = "grid";
        };
      };
    };

    xdg = {
      configFile."luciole/colors.toml".text = ''
        [colors]
        ${macchiato}
        [dark]
        ${macchiato}
      '';

      dataFile."luciole/scripts/Quick Share" = mkIf (builtins.elem pkgs.packet config.home.packages) {
        source = lib.getExe pkgs.packet.quickshare;
      };
    };
  };
}
