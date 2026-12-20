{ inputs, ... }:

let
  directory = ../../pkgs;
in
{
  imports = [ inputs.pkgs-by-name-for-flake-parts.flakeModule ];

  flake.modules.nixos.local-packages = _: {
    nixpkgs.overlays = [
      (final: _prev: {
        local = inputs.self.packages.${final.stdenv.hostPlatform.system};
      })
    ];
  };

  perSystem = {
    pkgsDirectory = directory;
  };
}
