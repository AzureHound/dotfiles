{
  lib,
  stdenv,
  fetchFromGitHub,
  cargo,
  meson,
  ninja,
  pkg-config,
  protobuf,
  rustPlatform,
  rustc,
  wrapGAppsHook4,
  blueprint-compiler,
  desktop-file-utils,
  appstream,
  cairo,
  dbus,
  gdk-pixbuf,
  glib,
  gtk4,
  libadwaita,
  pango,
  writeShellApplication,
  coreutils,
  gnugrep,
  jq,
}:

let
  quickshare = writeShellApplication {
    name = "Quick Share";

    runtimeInputs = [
      coreutils
      glib
      gnugrep
      jq
    ];

    text = ''
      [ "$#" -gt 0 ] || exit 0

      dest=io.github.nozwock.Packet
      path=/io/github/nozwock/Packet/Share

      if ! gdbus call --session --dest org.freedesktop.DBus --object-path /org/freedesktop/DBus \
        --method org.freedesktop.DBus.NameHasOwner "$dest" | grep -q true; then
        gdbus call --session --dest "$dest" --object-path /io/github/nozwock/Packet \
          --method org.freedesktop.Application.Activate "{}" >/dev/null 2>&1 || true
        for _ in 1 2 3 4 5 6 7 8 9 10; do
          gdbus introspect --session --dest "$dest" --object-path "$path" >/dev/null 2>&1 && break
          sleep 0.25
        done
      fi

      paths=$(realpath "$@" | jq -R . | jq -s .)
      gdbus call --session --dest "$dest" --object-path "$path" \
        --method org.gtk.Actions.Activate "send-files" "[<$paths>]" "{}" >/dev/null
    '';
  };
in

stdenv.mkDerivation (finalAttrs: {
  pname = "packet";
  version = "0.7.3";

  src = fetchFromGitHub {
    owner = "nozwock";
    repo = "packet";
    tag = finalAttrs.version;
    hash = "sha256-1dSdvWScywpNlZZ+ZNK/5KH+uCfFgo/PuAf7T1yvdQA=";
  };

  cargoDeps = rustPlatform.fetchCargoVendor {
    inherit (finalAttrs) pname version src;
    hash = "sha256-jseOUOEykYBOYldY1YeuCMyB4cQSlCNthRez3rBOcy0=";
  };

  nativeBuildInputs = [
    cargo
    meson
    ninja
    pkg-config
    protobuf
    rustPlatform.cargoSetupHook
    rustc
    wrapGAppsHook4
    blueprint-compiler
    desktop-file-utils
    appstream
    glib
    gtk4
  ];

  buildInputs = [
    cairo
    dbus
    gdk-pixbuf
    libadwaita
    pango
  ];

  passthru = {
    inherit quickshare;
  };

  meta = {
    description = "Quick Share client for Linux";
    homepage = "https://github.com/nozwock/packet";
    changelog = "https://github.com/nozwock/packet/releases/tag/${finalAttrs.src.tag}";
    license = lib.licenses.gpl3Plus;
    mainProgram = "packet";
    platforms = lib.platforms.linux;
  };
})
