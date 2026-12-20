{
  lib,
  stdenv,
  fetchzip,
  patchelf,
  writers,
  makeDesktopItem,
  symlinkJoin,
  alsa-lib,
  dbus,
  gtk3,
  libayatana-appindicator,
  libdecor,
  libdrm,
  libgbm,
  libglvnd,
  libpulseaudio,
  mesa,
  pipewire,
  systemd,
  vulkan-loader,
  wayland,
  libX11,
  libxcb,
  libXcursor,
  libXext,
  libXfixes,
  libXi,
  libXrandr,
  libXScrnSaver,
  libXtst,
  libxkbcommon,
  nix-update-script,
}:

let
  pname = "tenkaichi3decomp";
  version = "0.1.39.6";

  meta = {
    description = "Dragon Ball Z: Budokai Tenkaichi 3 decompilation port (requires a disc image)";
    homepage = "https://github.com/z3xox/Tenkaichi3Decomp";
    license = lib.licenses.agpl3Plus;
    platforms = [ "x86_64-linux" ];
    mainProgram = pname;
    sourceProvenance = [ lib.sourceTypes.binaryNativeCode ];
  };

  updateScript = nix-update-script { extraArgs = [ "--flake" ]; };

  src = fetchzip {
    url = "https://github.com/z3xox/Tenkaichi3Decomp/releases/download/v${version}/Tenkaichi3Decomp-linux-x64.zip";
    hash = "sha256-5LRJFPgGCEkUxGJKynELCQQpqk/XBIkwJuXUfS2XCgM=";
  };

  runtimeLibs = lib.makeLibraryPath [
    alsa-lib
    dbus
    gtk3
    libayatana-appindicator
    libdecor
    libdrm
    libgbm
    libglvnd
    libpulseaudio
    mesa
    pipewire
    systemd
    vulkan-loader
    wayland
    libX11
    libxcb
    libXcursor
    libXext
    libXfixes
    libXi
    libXrandr
    libXScrnSaver
    libXtst
    libxkbcommon
  ];

  desktopItem = makeDesktopItem {
    name = pname;
    exec = pname;
    desktopName = "Tenkaichi 3 Decomp";
    comment = "Dragon Ball Z: Budokai Tenkaichi 3 PC port";
    categories = [ "Game" ];
  };

  launcher = writers.writeBashBin pname ''
    APP_DIR="''${XDG_DATA_HOME:-$HOME/.local/share}/tenkaichi3decomp"
    VERSION_MARKER="$APP_DIR/.tenkaichi3decomp-version"

    if [ ! -f "$VERSION_MARKER" ] || [ "$(cat "$VERSION_MARKER")" != "${version}" ]; then
      mkdir -p "$APP_DIR"
      cp -r ${drv}/lib/tenkaichi3decomp/. "$APP_DIR/"
      chmod -R u+w "$APP_DIR"
      echo "${version}" > "$VERSION_MARKER"
    fi

    patch_interpreter() {
      [ -x "$1" ] || return 0
      if [ "$(${patchelf}/bin/patchelf --print-interpreter "$1")" != "${stdenv.cc.bintools.dynamicLinker}" ]; then
        chmod u+w "$1"
        ${patchelf}/bin/patchelf --set-interpreter "${stdenv.cc.bintools.dynamicLinker}" "$1"
      fi
    }

    patch_interpreter "$APP_DIR/Tenkaichi3Decomp"
    patch_interpreter "$APP_DIR/Tenkaichi3Decomp-setup"

    export LD_LIBRARY_PATH="${runtimeLibs}''${LD_LIBRARY_PATH:+:$LD_LIBRARY_PATH}"

    cd "$APP_DIR"
    if [ "''${TENKAICHI_SETUP:-0}" = 1 ] || [ ! -d gamedata ]; then
      exec ./Tenkaichi3Decomp-setup "$@"
    fi
    exec ./Tenkaichi3Decomp "$@"
  '';

  setupLauncher = writers.writeBashBin "tenkaichi3decomp-setup" ''
    export TENKAICHI_SETUP=1
    exec ${launcher}/bin/${pname} "$@"
  '';

  drv = stdenv.mkDerivation {
    inherit
      pname
      version
      src
      meta
      ;

    dontBuild = true;
    dontStrip = true;

    installPhase = ''
      runHook preInstall
      mkdir -p $out/lib/tenkaichi3decomp
      cp -r . $out/lib/tenkaichi3decomp/
      runHook postInstall
    '';
  };
in
(symlinkJoin {
  name = "${pname}-${version}";
  paths = [
    drv
    launcher
    setupLauncher
    desktopItem
  ];
})
// {
  inherit
    version
    src
    updateScript
    meta
    ;
  passthru.updateScript = updateScript;
}
