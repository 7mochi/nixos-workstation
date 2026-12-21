{ inputs, ... }:

let
  directory = ../../pkgs;
  localPackagesOverlay = import ../../lib/local-packages.nix;
in
{
  flake.modules.nixos.local-packages = _: {
    nixpkgs.overlays = [ localPackagesOverlay ];
  };
  flake.overlays.default = localPackagesOverlay;
  imports = [ inputs.pkgs-by-name-for-flake-parts.flakeModule ];
  perSystem = {
    pkgsDirectory = directory;
  };
}
