{
  lib,
  pkgs,
  config,
  mkCfgLink,
  ...
}:

let
  inherit (lib.modules) mkIf;

  runtimePath = lib.makeBinPath (
    with pkgs;
    [
      networkmanager
      pipewire
      (tesseract.override { enableLanguages = [ "eng" ]; })
      wireplumber
    ]
  );

  plugin = pkgs.stdenv.mkDerivation {
    pname = "qs-plugin";
    version = "0";
    src = ./plugin;

    nativeBuildInputs = with pkgs; [
      cmake
      ninja
      pkg-config
      wayland-scanner
    ];
    buildInputs = with pkgs; [
      kdePackages.qtbase
      kdePackages.qtdeclarative
      wayland
      wayland-protocols
    ];

    dontWrapQtApps = true;
  };
in

{
  config = mkIf config.programs.quickshell.enable {
    programs.quickshell = {
      package = pkgs.symlinkJoin {
        name = "quickshell-wrapped";
        paths = with pkgs; [
          adwaita-icon-theme
          kdePackages.qtimageformats
          quickshell
          plugin
        ];
        nativeBuildInputs = [ pkgs.makeWrapper ];
        postBuild = ''
          wrapProgram $out/bin/quickshell \
            --suffix PATH : ${runtimePath} \
            --prefix QT_PLUGIN_PATH : ${pkgs.kdePackages.qtimageformats}/${pkgs.kdePackages.qtbase.qtPluginPrefix} \
            --prefix XDG_DATA_DIRS : ${pkgs.adwaita-icon-theme}/share \
            --prefix QML_IMPORT_PATH : ${plugin}/lib/qt-6/qml
        '';
        meta.mainProgram = pkgs.quickshell.meta.mainProgram;
      };

      systemd.enable = true;
    };

    xdg.configFile = mkCfgLink [ "quickshell" ];
  };
}
