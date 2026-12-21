{
  appimageTools,
  binutils-unwrapped,
  curl,
  fetchurl,
  jq,
  lib,
  makeDesktopItem,
  nix-update,
  runCommand,
  writeShellApplication,
  xz,
}:

let
  pname = "citron-nextendo";
  version = "d3df71e55";

  meta = {
    description = "Citron Nextendo - Nintendo Switch emulator with Nextendo Network online support (nightly)";
    homepage = "https://git.nextendo.network/NextendoNetwork/citron-nextendo";
    license = lib.licenses.gpl2Plus;
    mainProgram = pname;
    platforms = [ "x86_64-linux" ];
  };

  updateScriptBin = writeShellApplication {
    name = "update-citron-nextendo";
    runtimeInputs = [
      curl
      jq
      nix-update
    ];
    text = ''
      version="$(
        curl -fsSL "https://git.nextendo.network/api/v1/repos/NextendoNetwork/citron-nextendo/releases/tags/nightly-linux" \
          | jq -er '[.assets[].name | select(test("^citron_nightly-[0-9a-f]+-linux-x86_64_v3\\.AppImage$")) | capture("^citron_nightly-(?<version>[0-9a-f]+)-").version] | first'
      )"

      exec nix-update citron-nextendo --flake --version="$version"
    '';
  };

  updateScript = [ "${updateScriptBin}/bin/update-citron-nextendo" ];

  src = fetchurl {
    hash = "sha256-Z0qXQ3o1twWsud/tdtkeBJkJG//scfUTt+5gbLIAUPI=";
    url = "https://git.nextendo.network/NextendoNetwork/citron-nextendo/releases/download/nightly-linux/citron_nightly-${version}-linux-x86_64_v3.AppImage";
  };

  dwarfsextract =
    runCommand "dwarfs-dwarfsextract-0.15.10"
      {
        nativeBuildInputs = [ xz ];
        src = fetchurl {
          hash = "sha256-z5DG/KOwoGm/XworZsphPtePU/Cp0bxKc8CDMEks1LM=";
          url = "https://github.com/mhx/dwarfs/releases/download/v0.15.10/dwarfs-0.15.10-Linux-x86_64.tar.xz";
        };
      }
      ''
        mkdir -p $out/bin
        tar -xJf $src
        install -m755 dwarfs-0.15.10-Linux-x86_64/bin/dwarfsextract $out/bin/
      '';

  contents =
    runCommand "${pname}-${version}-extracted"
      {
        nativeBuildInputs = [
          dwarfsextract
          binutils-unwrapped
        ];
      }
      ''
        mkdir -p $out
        offset=$(LC_ALL=C readelf -h ${src} | awk 'NR==13{e_shoff=$5} NR==18{e_shentsize=$5} NR==19{e_shnum=$5} END{print e_shoff+e_shentsize*e_shnum}')
        dwarfsextract -i ${src} -o $out -O $offset
        chmod -R u+w $out
      '';

  desktopItem = makeDesktopItem {
    categories = [
      "Game"
      "Emulator"
    ];
    comment = "Nintendo Switch video game console emulator";
    desktopName = "Citron Nextendo";
    exec = pname;
    icon = pname;
    name = pname;
  };

  wrapped =
    (appimageTools.wrapAppImage {
      inherit
        pname
        version
        contents
        meta
        ;

      extraInstallCommands = ''
        for i in 16 32 48 64 96 128 256 512 1024; do
          install -D ${contents}/org.citron_emu.citron.png \
            $out/share/icons/hicolor/''${i}x$i/apps/${pname}.png
        done

        install -Dm444 ${desktopItem}/share/applications/${pname}.desktop \
          $out/share/applications/${pname}.desktop
      '';

      passthru.updateScript = updateScript;
    })
    // {
      inherit src;
    };
in
wrapped
