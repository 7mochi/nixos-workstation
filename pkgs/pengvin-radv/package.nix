{
  bison,
  coreutils,
  expat,
  fetchFromGitLab,
  fetchgit,
  flex,
  git,
  glslang,
  gnused,
  jq,
  lib,
  libdrm,
  libx11,
  libxcb,
  libxext,
  libxfixes,
  libxrandr,
  libxshmfence,
  libxxf86vm,
  meson,
  ninja,
  nix-prefetch-git,
  pkg-config,
  python3,
  python3Packages,
  spirv-tools,
  stdenv,
  udev,
  wayland,
  wayland-protocols,
  wayland-scanner,
  writeShellApplication,
  xorgproto,
  zlib,
  zstd,
}:

let
  pname = "pengvin-radv";
  version = "26.3.1";

  updateScriptBin = writeShellApplication {
    name = "update-pengvin-radv";
    runtimeInputs = [
      coreutils
      git
      gnused
      jq
      nix-prefetch-git
    ];
    text = ''
      cd "$(git rev-parse --show-toplevel)"
      FILE="pkgs/pengvin-radv/package.nix"
      URL="https://iris.radicle.network/z2K8fticzSEZb5PF9YDFk2GHY3V3b"

      rev="$(git ls-remote "$URL" HEAD | cut -f1)"
      info="$(nix-prefetch-git --quiet --url "$URL" --rev "$rev")"
      path="$(printf '%s\n' "$info" | jq -r .path)"
      hash="$(printf '%s\n' "$info" | jq -r .hash)"

      radv_rs="$path/crates/pengvin-core/src/radv.rs"
      tag="$(sed -n 's/^pub const TAG: &str = "\(.*\)";/\1/p' "$radv_rs")"
      commit="$(sed -n 's/^pub const COMMIT: &str = "\(.*\)";/\1/p' "$radv_rs")"
      version="''${tag#mesa-}"
      mesa_url="https://gitlab.freedesktop.org/api/v4/projects/mesa%2Fmesa/repository/archive.tar.gz?sha=''${tag}"
      mesa_hash="$(nix hash convert --hash-algo sha256 --to sri "$(nix-prefetch-url --unpack "$mesa_url")")"

      sed -i -E "s|^  version = \"[^\"]+\";|  version = \"$version\";|" "$FILE"
      sed -i -E "/pengvinSrc = fetchgit \{/,/\};/ s|^    hash = \"[^\"]+\";|    hash = \"$hash\";|" "$FILE"
      sed -i -E "/pengvinSrc = fetchgit \{/,/\};/ s|^    rev = \"[^\"]+\";|    rev = \"$rev\";|" "$FILE"
      sed -i -E "s|^  mesaCommit = \"[^\"]+\";|  mesaCommit = \"$commit\";|" "$FILE"
      sed -i -E "/src = fetchFromGitLab \{/,/\};/ s|^    hash = \"[^\"]+\";|    hash = \"$mesa_hash\";|" "$FILE"
    '';
  };

  updateScript = [ "${updateScriptBin}/bin/update-pengvin-radv" ];

  pengvinSrc = fetchgit {
    hash = "sha256-+ActWcf2rV1nOIIDdbHGiRLF94sw0rfBeuM0vv3Jc4s=";
    rev = "bd66bedcb0c35edd55cee7e90a3a0a9e207dce47";
    url = "https://iris.radicle.network/z2K8fticzSEZb5PF9YDFk2GHY3V3b";
  };

  mesaCommit = "fec8830e9c94b1d67f3d8469467d5529fb2978cd";

  patchHash = builtins.hashFile "sha256" "${pengvinSrc}/patches/mesa.patch";

  options = lib.concatStringsSep " " [
    "--buildtype"
    "release"
    "-Dc_args=-march=native"
    "-Dcpp_args=-march=native"
    "-Db_ndebug=true"
    "-Dvulkan-drivers=amd"
    "-Dgallium-drivers="
    "-Dplatforms=x11,wayland"
    "-Dllvm=disabled"
    "-Dgles1=disabled"
    "-Dgles2=disabled"
    "-Dopengl=false"
    "-Dgbm=disabled"
    "-Dglx=disabled"
    "-Degl=disabled"
    "-Dvideo-codecs="
    "-Dvulkan-layers="
    "-Dtools="
    "-Dallow-fallback-for=libdrm"
    "-Dlibdrm:default_library=static"
  ];
in
stdenv.mkDerivation {
  inherit pname version;
  buildInputs = [
    libdrm
    libx11
    libxcb
    libxrandr
    libxshmfence
    libxext
    libxfixes
    libxxf86vm
    xorgproto
    wayland
    wayland-protocols
    spirv-tools
    zlib
    zstd
    udev
    expat
  ];
  mesonFlags = [
    "--buildtype"
    "release"
    "-Dc_args=-march=native"
    "-Dcpp_args=-march=native"
    "-Db_ndebug=true"
    "-Dvulkan-drivers=amd"
    "-Dgallium-drivers="
    "-Dplatforms=x11,wayland"
    "-Dllvm=disabled"
    "-Dgles1=disabled"
    "-Dgles2=disabled"
    "-Dopengl=false"
    "-Dgbm=disabled"
    "-Dglx=disabled"
    "-Degl=disabled"
    "-Dvideo-codecs="
    "-Dvulkan-layers="
    "-Dtools="
    "-Dallow-fallback-for=libdrm"
    "-Dlibdrm:default_library=static"
    "-Dauto_features=auto"
    "-Dradv-build-id=${mesaCommit}"
  ];
  meta = {
    description = "Mesa RADV patched for PengVIn";
    homepage = "https://radicle.network/nodes/iris.radicle.network/rad%3Az2K8fticzSEZb5PF9YDFk2GHY3V3b";
    license = lib.licenses.mit;
    platforms = [ "x86_64-linux" ];
  };
  nativeBuildInputs = [
    meson
    ninja
    pkg-config
    bison
    flex
    glslang
    python3
    python3Packages.mako
    python3Packages.pyyaml
    python3Packages.packaging
    wayland-scanner
  ];
  passthru.updateScript = updateScript;
  patches = [ "${pengvinSrc}/patches/mesa.patch" ];
  postInstall = ''
    printf '%s\n' '{"tree":"${mesaCommit}","pin":"${mesaCommit} ${patchHash}","options":"${options}","probe_schema":1135371549203057475}' > "$out/.pengvin.json"
  '';
  src = fetchFromGitLab {
    domain = "gitlab.freedesktop.org";
    hash = "sha256-wOftyyAhQT/gtCZrmVPnqkSPvUKJlSExTe0++5MZj44=";
    owner = "mesa";
    repo = "mesa";
    rev = "mesa-${version}";
  };
}
