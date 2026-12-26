{
  lib,
  writeShellApplication,
  exiv2,
  imagemagick,
}:

writeShellApplication {
  name = "exiv2-thumbnailer";

  runtimeInputs = [
    exiv2
    imagemagick
  ];

  text = ''
    tmpdir="$(mktemp -d)"
    trap 'rm -rf "$tmpdir"' EXIT

    exiv2 -l "$tmpdir" --extract p1 "$1"

    base="$(basename "$1")"
    preview="$tmpdir/''${base%.*}-preview1.jpg"
    [ ! -f "$preview" ] && preview="''${preview%.*}.tif"

    [ ! -f "$preview" ] && exit 1

    magick "$preview" -thumbnail "''${3}x''${3}>" -strip "png:$2"
  '';

  meta = {
    mainProgram = "exiv2-thumbnailer";
    platforms = lib.platforms.linux;
  };
}
