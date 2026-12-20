{
  lib,
  stdenv,
  fetchgit,
  fetchFromGitLab,
  meson,
  ninja,
  pkg-config,
  bison,
  flex,
  glslang,
  python3,
  python3Packages,
  wayland,
  wayland-protocols,
  wayland-scanner,
  libdrm,
  libx11,
  libxcb,
  libxrandr,
  libxshmfence,
  libxext,
  libxfixes,
  libxxf86vm,
  xorgproto,
  spirv-tools,
  zlib,
  zstd,
  udev,
  expat,
}:

let
  pname = "pengvin-radv";
  version = "26.3.1";

  # The PengVIn source carries the RADV patch, and its own checks expect the
  # pin and build options of this exact commit.
  pengvinSrc = fetchgit {
    url = "https://iris.radicle.network/z2K8fticzSEZb5PF9YDFk2GHY3V3b";
    rev = "bd66bedcb0c35edd55cee7e90a3a0a9e207dce47";
    hash = "sha256-+ActWcf2rV1nOIIDdbHGiRLF94sw0rfBeuM0vv3Jc4s=";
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

  src = fetchFromGitLab {
    domain = "gitlab.freedesktop.org";
    owner = "mesa";
    repo = "mesa";
    rev = "mesa-${version}";
    hash = "sha256-wOftyyAhQT/gtCZrmVPnqkSPvUKJlSExTe0++5MZj44=";
  };

  patches = [ "${pengvinSrc}/patches/mesa.patch" ];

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

  postInstall = ''
    printf '%s\n' '{"tree":"${mesaCommit}","pin":"${mesaCommit} ${patchHash}","options":"${options}","probe_schema":1135371549203057475}' > "$out/.pengvin.json"
  '';

  meta = {
    description = "Mesa RADV patched for PengVIn";
    homepage = "https://radicle.network/nodes/iris.radicle.network/rad%3Az2K8fticzSEZb5PF9YDFk2GHY3V3b";
    license = lib.licenses.mit;
    platforms = [ "x86_64-linux" ];
  };
}
