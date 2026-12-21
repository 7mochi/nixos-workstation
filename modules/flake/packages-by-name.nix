{ inputs, ... }:

let
  directory = ../../pkgs;
in
{
  flake.modules.nixos.local-packages = _: {
    nixpkgs.overlays = [
      (final: _prev: {
        local = inputs.self.packages.${final.stdenv.hostPlatform.system};
      })
    ];
  };
  imports = [ inputs.pkgs-by-name-for-flake-parts.flakeModule ];
  perSystem = {
    pkgsDirectory = directory;
  };
}
