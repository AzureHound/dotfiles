{ config, ... }:

{
  programs.hyprland-qt-support = {
    inherit (config.programs.hyprland) enable;

    settings = {
      theme = {
        style = "kvantum-dark";
        icon_theme = "Catppuccin-SE";
        color_scheme = "Catppuccin-Macchiato";
        font = config.pixel.style.fonts.name;
        font_size = 12;
        font_fixed = config.pixel.style.fonts.mono-nerd;
        font_fixed_size = 12;
      };

      misc = {
        menus_have_icons = true;
        single_click_activate = true;
        shortcuts_for_context_menus = true;
      };
    };
  };
}
