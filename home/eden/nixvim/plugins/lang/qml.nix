{ pkgs, ... }:

{
  plugins = {
    lsp.servers.qmlls = {
      enable = true;
      cmd = [
        "qmlls"
        "-E"
      ];
      rootMarkers = [ ".qmlls.ini" ];
    };
    conform-nvim.settings.formatters_by_ft.qml = [ "qmlformat" ];
    treesitter.grammarPackages = with pkgs.vimPlugins.nvim-treesitter.builtGrammars; [
      qmljs
      qmldir
    ];
  };
}
