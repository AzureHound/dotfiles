{
  lib,
  self,
  config,
  inputs,
  ...
}:

let
  inherit (lib.modules) mkIf;
  inherit (lib.strings) removePrefix;

  t = self.lib.theme;
in

{
  imports = [ inputs.catppuccin.nixosModules.catppuccin ];

  config = {
    console.colors = mkIf config.pixel.profiles.graphical.enable (
      map (removePrefix "#") [
        (if config.pixel.catppuccin.oled.enable then "000000" else t.base)
        t.red
        t.green
        t.yellow
        t.blue
        t.pink
        t.teal
        t.text
        t.textSubtle
        t.red
        t.green
        t.yellow
        t.blue
        t.pink
        t.teal
        t.textMuted
      ]
    );
  };
}
