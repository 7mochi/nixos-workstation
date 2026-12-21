{
  appimageTools,
  fetchurl,
  lib,
  nix-update-script,
}:

let
  pname = "yapfast";
  version = "0.5.0";

  meta = {
    description = "Yapfast, a native Discord client";
    homepage = "https://github.com/yapfast/yapfast";
    license = lib.licenses.gpl3Only;
    mainProgram = pname;
    platforms = [ "x86_64-linux" ];
  };

  updateScript = nix-update-script { extraArgs = [ "--flake" ]; };

  src = fetchurl {
    hash = "sha256-1AUHfUAQbGKg6RB25L/JSXFzt9T0ZtDnA3IkD72bKww=";
    url = "https://github.com/yapfast/yapfast/releases/download/v${version}/Yapfast-${version}-x86_64.AppImage";
  };
in
appimageTools.wrapType2 (finalAttrs: {
  inherit
    pname
    version
    src
    meta
    ;
  extraInstallCommands = ''
    install -m 444 -D ${finalAttrs.contents}/usr/share/applications/io.github.yapfast.Yapfast.desktop \
      $out/share/applications/io.github.yapfast.Yapfast.desktop
    install -m 444 -D ${finalAttrs.contents}/usr/share/icons/hicolor/scalable/apps/io.github.yapfast.Yapfast.svg \
      $out/share/icons/hicolor/scalable/apps/io.github.yapfast.Yapfast.svg
  '';
  extraPkgs =
    pkgs: with pkgs; [
      libGL
      libgbm
      alsa-lib
      libpulseaudio
    ];
  passthru.updateScript = updateScript;
})
