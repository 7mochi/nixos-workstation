{
  appimageTools,
  fetchurl,
  imagemagick,
  lib,
  makeWrapper,
  nix-update-script,
  runCommand,
}:

let
  pname = "osu-lazer-torii-appimage";
  version = "2026.1220.1-torii";

  meta = {
    description = "Torii osu! client (osu!lazer fork)";
    homepage = "https://github.com/ShikkesoraSIM/torii-osu";
    license = lib.licenses.mit;
    mainProgram = "torii";
    platforms = [ "x86_64-linux" ];
  };

  updateScript = nix-update-script { extraArgs = [ "--flake" ]; };

  src = fetchurl {
    hash = "sha256-L6WGwCg4HwnekWWRH7+Q5Uetc4fF9qnQjuBHuO1YYZw=";
    url = "https://github.com/ShikkesoraSIM/torii-osu/releases/download/v${version}/torii-linux-x64.AppImage";
  };

  icon =
    let
      extracted = appimageTools.extract { inherit pname version src; };
    in
    runCommand "torii-icon"
      {
        nativeBuildInputs = [ imagemagick ];
      }
      ''
        mkdir -p $out
        magick "${extracted}/.DirIcon" -resize 512x512 png:$out/torii.png
      '';
in
appimageTools.wrapType2 (finalAttrs: {
  inherit
    pname
    version
    src
    meta
    ;
  extraInstallCommands = ''
    . ${makeWrapper}/nix-support/setup-hook
    mv -v $out/bin/${pname} $out/bin/torii
    wrapProgram $out/bin/torii --set OSU_EXTERNAL_UPDATE_PROVIDER 1
    install -m 444 -D ${finalAttrs.contents}/*.desktop -t $out/share/applications
    for i in 16 32 48 64 96 128 256 512 1024; do
      install -D ${icon}/torii.png $out/share/icons/hicolor/''${i}x$i/apps/torii.png
    done
  '';
  extraPkgs = pkgs: with pkgs; [ icu ];
  passthru.updateScript = updateScript;
})
