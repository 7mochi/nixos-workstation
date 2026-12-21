{
  copyDesktopItems,
  coreutils,
  dbus,
  fetchgit,
  fontconfig,
  git,
  glslang,
  gnused,
  jq,
  lib,
  libX11,
  libXcursor,
  libXi,
  libXrandr,
  libglvnd,
  libpulseaudio,
  libxcb,
  libxkbcommon,
  makeDesktopItem,
  makeRustPlatform,
  makeWrapper,
  nix-prefetch-git,
  pengvin-radv,
  pipewire,
  pkg-config,
  rustPackages_1_100,
  sqlite,
  vulkan-loader,
  wayland,
  writeShellApplication,
  zstd,
}:

let
  pname = "pengvin";
  version = "0.3.0-unstable-2026-12-19";

  updateScriptBin = writeShellApplication {
    name = "update-pengvin";
    runtimeInputs = [
      coreutils
      git
      gnused
      jq
      nix-prefetch-git
    ];
    text = ''
      cd "$(git rev-parse --show-toplevel)"
      FILE="pkgs/pengvin/package.nix"
      URL="https://iris.radicle.network/z2K8fticzSEZb5PF9YDFk2GHY3V3b"

      rev="$(git ls-remote "$URL" HEAD | cut -f1)"
      info="$(nix-prefetch-git --quiet --url "$URL" --rev "$rev")"
      path="$(printf '%s\n' "$info" | jq -r .path)"
      hash="$(printf '%s\n' "$info" | jq -r .hash)"
      date="$(printf '%s\n' "$info" | jq -r .date | cut -dT -f1)"
      version="$(sed -n '/^\[workspace\.package\]/,/^\[/p' "$path/Cargo.toml" | sed -n 's/^version = "\(.*\)"/\1/p')-unstable-$date"

      sed -i -E "s|^  version = \"[^\"]+\";|  version = \"$version\";|" "$FILE"
      sed -i -E "s|^    hash = \"[^\"]+\";|    hash = \"$hash\";|" "$FILE"
      sed -i -E "s|^    rev = \"[^\"]+\";|    rev = \"$rev\";|" "$FILE"
    '';
  };

  updateScript = [ "${updateScriptBin}/bin/update-pengvin" ];

  src = fetchgit {
    hash = "sha256-+ActWcf2rV1nOIIDdbHGiRLF94sw0rfBeuM0vv3Jc4s=";
    rev = "bd66bedcb0c35edd55cee7e90a3a0a9e207dce47";
    url = "https://iris.radicle.network/z2K8fticzSEZb5PF9YDFk2GHY3V3b";
  };

  rustPlatform = makeRustPlatform {
    inherit (rustPackages_1_100) rustc;
    inherit (rustPackages_1_100) cargo;
  };

  desktopItem = makeDesktopItem {
    categories = [ "Game" ];
    comment = "Setup and run the title";
    desktopName = "PengVIn";
    exec = "${pname} gui";
    icon = pname;
    name = pname;
    startupWMClass = pname;
  };
in
rustPlatform.buildRustPackage {
  inherit pname version src;
  buildInputs = [
    zstd
    sqlite
  ];
  cargoBuildFlags = [
    "-p"
    "pengvin"
  ];
  cargoLock.lockFile = "${src}/Cargo.lock";
  desktopItems = [ desktopItem ];
  doCheck = false;
  meta = {
    description = "Native Linux Xbox Series (Scarlett) runtime with D3D12.X translation for AMD RDNA 2/3/4";
    homepage = "https://radicle.network/nodes/iris.radicle.network/rad%3Az2K8fticzSEZb5PF9YDFk2GHY3V3b";
    license = lib.licenses.gpl3Plus;
    mainProgram = pname;
    platforms = [ "x86_64-linux" ];
  };
  nativeBuildInputs = [
    copyDesktopItems
    makeWrapper
    pkg-config
    (lib.getBin glslang)
  ];
  passthru.updateScript = updateScript;
  postInstall = ''
        install -Dm644 crates/pengvin-gui/assets/icon-256.png $out/share/icons/hicolor/256x256/apps/pengvin.png
        install -Dm644 udev/70-dualsense.rules $out/lib/udev/rules.d/70-dualsense.rules
        install -Dm644 config.example.toml $out/share/pengvin/config.example.toml

        wrapProgram $out/bin/pengvin \
          --prefix LD_LIBRARY_PATH : ${
            lib.makeLibraryPath [
              vulkan-loader
              libglvnd
              wayland
              libxkbcommon
              libX11
              libxcb
              libXcursor
              libXrandr
              libXi
              libpulseaudio
              pipewire
              dbus
              fontconfig
              zstd
              sqlite
            ]
          } \
          --run '
    deps="''${XDG_DATA_HOME:-$HOME/.local/share}/PengVIn/deps"
    mkdir -p "$deps"
    if [ -L "$deps/mesa-inst" ] || [ ! -e "$deps/mesa-inst" ]; then
      ln -sfn "'"${pengvin-radv}"'" "$deps/mesa-inst"
    fi
    '
  '';
}
