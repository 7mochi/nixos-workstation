{
  autoPatchelfHook,
  fetchzip,
  lib,
  stdenv,
}:

let
  pname = "hdsentinel";
  version = "0.20c";

  meta = {
    description = "Hard Disk Sentinel console edition (disk health, temperature and S.M.A.R.T. monitoring)";
    homepage = "https://www.hdsentinel.com/hard_disk_sentinel_linux.php";
    license = lib.licenses.unfreeRedistributable;
    mainProgram = "HDSentinel";
    platforms = [ "x86_64-linux" ];
    sourceProvenance = [ lib.sourceTypes.binaryNativeCode ];
  };

  src = fetchzip {
    hash = "sha256-bJj33Lv5q5Mj7jaxlEGpIZd4a0l3iUiFuG5bIBcTtIY=";
    url = "https://www.hdsentinel.com/hdslin/hdsentinel-020c-x64.zip";
  };
in
stdenv.mkDerivation {
  inherit
    pname
    version
    src
    meta
    ;
  buildInputs = [ stdenv.cc.cc.lib ];
  dontBuild = true;
  dontConfigure = true;
  dontStrip = true;
  installPhase = ''
    runHook preInstall
    install -Dm755 HDSentinel $out/bin/HDSentinel
    runHook postInstall
  '';
  nativeBuildInputs = [ autoPatchelfHook ];
}
