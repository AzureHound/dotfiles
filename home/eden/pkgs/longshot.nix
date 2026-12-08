{
  appimageTools,
  cacert,
  coreutils,
  fetchurl,
  writeShellScript,
}:

let
  pname = "longshot";
  version = "2.1.0";

  src = fetchurl {
    url = "https://git.magicbean.dev/MagicBeanDev/LongshotLauncher/releases/download/v${version}/LongshotLauncher-v${version}-linux-x64.AppImage";
    hash = "sha256-28iFjOqKZmBgp3uo/yK6xZ92f7PXdUctgIj5kQDmYrY=";
  };

  appimageContents = appimageTools.extract {
    inherit pname version src;
  };

  appimageBypass = writeShellScript "appimage-bypass" ''
    target="$(${coreutils}/bin/realpath "$1")"
    shift
    link="/tmp/appimage-bypass-$$"
    ${coreutils}/bin/ln -sf "$target" "$link"
    "$link" "$@"
    rc=$?
    ${coreutils}/bin/rm -f "$link"
    exit $rc
  '';
in

appimageTools.wrapType2 {
  inherit pname version src;

  extraBwrapArgs = [
    "--tmpfs"
    "/run/binfmt"
    "--ro-bind"
    "${appimageBypass}"
    "/run/binfmt/AppImage"
    "--setenv"
    "SSL_CERT_FILE"
    "${cacert}/etc/ssl/certs/ca-bundle.crt"
  ];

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
