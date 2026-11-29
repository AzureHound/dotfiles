{ appimageTools, fetchurl }:

let
  pname = "longshot";
  version = "1.3.1";

  src = fetchurl {
    url = "https://git.magicbean.dev/MagicBeanDev/LongshotLauncher/releases/download/v${version}/LongshotLauncher-v${version}-x86_64.AppImage";
    hash = "sha256-pLXWNu9FUHjknBZ8iX7gcQ4Q3XrIC5QlLio3bDkh9UE=";
  };

  appimageContents = appimageTools.extract {
    inherit pname version src;
  };
in

appimageTools.wrapType2 {
  inherit pname version src;

  extraInstallCommands = ''
    install -Dm444 ${appimageContents}/longshot-launcher.desktop $out/share/applications/${pname}.desktop
    install -Dm444 ${appimageContents}/longshot-launcher.png $out/share/pixmaps/${pname}.png
    sed -i \
      -e "s|^Name=.*|Name=Longshot|" \
      -e "s|^Exec=.*|Exec=$out/bin/${pname}|" \
      -e "s|^Icon=.*|Icon=${pname}|" \
      $out/share/applications/${pname}.desktop
  '';

  meta = {
    description = "Launcher and builder for Longshot on Linux";
    homepage = "https://longshot.magicbean.dev/";
    platforms = [ "x86_64-linux" ];
    mainProgram = pname;
  };
}
