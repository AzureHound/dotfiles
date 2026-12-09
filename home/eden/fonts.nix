{ pkgs, ... }:

{
  pixel.style.fonts = {
    name = "JetBrainsMono Nerd Font";
    package = pkgs.nerd-fonts.jetbrains-mono;
  };
}
