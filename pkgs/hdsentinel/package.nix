{
  autoPatchelfHook,
  coreutils,
  curl,
  fetchzip,
  git,
  gnugrep,
  gnused,
  lib,
  stdenv,
  writeShellApplication,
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

  updateScriptBin = writeShellApplication {
    name = "update-hdsentinel";
    runtimeInputs = [
      coreutils
      curl
      git
      gnugrep
      gnused
    ];
    text = ''
      cd "$(git rev-parse --show-toplevel)"
      FILE="pkgs/hdsentinel/package.nix"
      PAGE="$(curl -fsSL "https://www.hdsentinel.com/hard_disk_sentinel_linux.php")"

      filename="$(printf '%s\n' "$PAGE" | grep -oE 'hdsentinel-[0-9]+[a-z]?-x64\.zip' | sort -Vu | tail -1)"
      [ -n "$filename" ] || { echo "update-hdsentinel: download link not found" >&2; exit 1; }

      code="$(printf '%s\n' "$filename" | sed -E 's/^hdsentinel-0?([0-9]+[a-z]?)-x64\.zip$/\1/')"
      version="0.$code"
      url="https://www.hdsentinel.com/hdslin/$filename"
      unpacked="$(nix-prefetch-url --unpack --print-path "$url" | tail -1)"
      tmpdir="$(mktemp -d)"
      mkdir "$tmpdir/source"
      cp "$unpacked" "$tmpdir/source/HDSentinel"
      hash="$(nix hash path --format sri "$tmpdir/source")"
      rm -rf "$tmpdir"

      sed -i -E "s|^  version = \"[^\"]+\";|  version = \"$version\";|" "$FILE"
      sed -i -E "s|url = \"https://www\.hdsentinel\.com/hdslin/hdsentinel-[^\"]+-x64\.zip\";|url = \"$url\";|" "$FILE"
      sed -i -E "s|^    hash = \"[^\"]+\";|    hash = \"$hash\";|" "$FILE"
    '';
  };

  updateScript = [ "${updateScriptBin}/bin/update-hdsentinel" ];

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
  passthru.updateScript = updateScript;
}
