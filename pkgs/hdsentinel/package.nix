{
  lib,
  stdenv,
  fetchzip,
  autoPatchelfHook,
}:

let
  pname = "hdsentinel";
  version = "0.20c";

  meta = {
    description = "Hard Disk Sentinel console edition (disk health, temperature and S.M.A.R.T. monitoring)";
    homepage = "https://www.hdsentinel.com/hard_disk_sentinel_linux.php";
    license = lib.licenses.unfreeRedistributable;
    platforms = [ "x86_64-linux" ];
    mainProgram = "HDSentinel";
    sourceProvenance = [ lib.sourceTypes.binaryNativeCode ];
  };

  src = fetchzip {
    url = "https://www.hdsentinel.com/hdslin/hdsentinel-020c-x64.zip";
    hash = "sha256-bJj33Lv5q5Mj7jaxlEGpIZd4a0l3iUiFuG5bIBcTtIY=";
  };
in
stdenv.mkDerivation {
  inherit
    pname
    version
    src
    meta
    ;

  nativeBuildInputs = [ autoPatchelfHook ];
  buildInputs = [ stdenv.cc.cc.lib ];

  dontConfigure = true;
  dontBuild = true;
  dontStrip = true;

  installPhase = ''
    runHook preInstall
    install -Dm755 HDSentinel $out/bin/HDSentinel
    runHook postInstall
  '';
}
