{
  alsa-lib,
  coreutils,
  curl,
  fetchzip,
  git,
  gnugrep,
  gnused,
  icu,
  jq,
  lib,
  libGL,
  libX11,
  libXcursor,
  libXext,
  libXfixes,
  libXi,
  libXrandr,
  libgdiplus,
  libudev-zero,
  libxcb,
  libxkbcommon,
  makeDesktopItem,
  mesa,
  nix,
  openssl,
  patchelf,
  pipewire,
  stdenv,
  symlinkJoin,
  vulkan-loader,
  wayland,
  writeShellApplication,
  writers,
}:

let
  pname = "retrogecko";
  version = "b1135";

  meta = {
    description = "RetroGecko osu! client (titanic.sh)";
    homepage = "https://osu.titanic.sh/forum/23/t/1290/";
    license = lib.licenses.unfree;
    mainProgram = "retrogecko";
    platforms = [ "x86_64-linux" ];
  };

  updateScriptBin = writeShellApplication {
    name = "update-retrogecko";
    runtimeInputs = [
      coreutils
      curl
      git
      gnugrep
      gnused
      jq
      nix
    ];
    text = ''
      cd "$(git rev-parse --show-toplevel)"
      FILE="pkgs/retrogecko/package.nix"

      new_version="$(curl -fsSL "https://jvyden.xyz/gex/retro/" | grep -oE 'retrogecko-b[0-9]+-linux-x64\.zip' | sort -Vu | tail -1 | sed -E 's/retrogecko-(b[0-9]+)-linux-x64\.zip/\1/')"

      new_url="https://jvyden.xyz/gex/retro/retrogecko-$new_version-linux-x64.zip"
      sri_hash="$(nix-prefetch-url --unpack "$new_url" | xargs nix hash convert --hash-algo sha256 --to sri)"

      sed -i -e "s|version = \".*\"|version = \"$new_version\"|g" "$FILE"
      sed -i -e "s|hash = \".*\"|hash = \"$sri_hash\"|g" "$FILE"
    '';
  };

  updateScript = [ "${updateScriptBin}/bin/update-retrogecko" ];

  src = fetchzip {
    inherit version;
    hash = "sha256-YMa3JxkqmAlMAPckQT3YuPx+tiqOXlWl2YISMiefvso=";
    pname = "retrogecko-src";
    stripRoot = false;
    url = "https://jvyden.xyz/gex/retro/retrogecko-${version}-linux-x64.zip";
  };

  runtimeLibs = lib.makeLibraryPath [
    stdenv.cc.cc.lib
    mesa
    libGL
    wayland
    libxkbcommon
    icu
    libX11
    libxcb
    libXext
    libXrandr
    libXcursor
    libXi
    libXfixes
    vulkan-loader
    alsa-lib
    pipewire
    openssl
    libudev-zero
    libgdiplus
  ];

  rpath = "${stdenv.cc.cc.lib}/lib:\$ORIGIN";

  desktopItem = makeDesktopItem {
    categories = [ "Game" ];
    comment = "osu! client for titanic.sh";
    desktopName = "RetroGecko";
    exec = "retrogecko";
    icon = "retrogecko";
    name = "retrogecko";
  };

  launcher = writers.writeBashBin pname ''
    APP_DIR="''${XDG_DATA_HOME:-$HOME/.local/share}/retrogecko"
    VERSION_MARKER="$APP_DIR/.retrogecko-version"
    if [ ! -f "$VERSION_MARKER" ] || [ "$(cat "$VERSION_MARKER")" != "${version}" ]; then
      mkdir -p "$APP_DIR"
      cp -r ${drv}/lib/retrogecko/. "$APP_DIR/"
      chmod -R u+w "$APP_DIR"
      echo "${version}" > "$VERSION_MARKER"
    fi
    export LD_LIBRARY_PATH="$APP_DIR:${runtimeLibs}''${LD_LIBRARY_PATH:+:$LD_LIBRARY_PATH}"
    exec "$APP_DIR/osu!" "$@"
  '';

  drv = stdenv.mkDerivation {
    inherit
      pname
      version
      src
      meta
      ;
    buildPhase = ''
      runHook preBuild
      for f in osu! createdump; do
        patchelf --set-interpreter ${stdenv.cc.bintools.dynamicLinker} --set-rpath ${rpath} "$f"
      done
      runHook postBuild
    '';
    dontStrip = true;
    installPhase = ''
      runHook preInstall
      mkdir -p $out/lib/retrogecko
      cp -r * $out/lib/retrogecko/
      for f in $out/lib/retrogecko/*.so; do
        patchelf --set-rpath ${rpath} "$f"
      done
      install -Dm644 osu!.png $out/share/icons/hicolor/256x256/apps/retrogecko.png
      runHook postInstall
    '';
    nativeBuildInputs = [ patchelf ];

  };
in
(symlinkJoin {
  name = "${pname}-${version}";
  paths = [
    drv
    launcher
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
