{ inputs, lib, ... }:

let
  pkgsPolicy = import ../../lib/pkgs-policy.nix { inherit lib; };
  localPackagesOverlay = import ../../lib/local-packages.nix;
in
{
  # This override replaces the `pkgs` argument for EVERY perSystem module
  # (packages, checks, formatter, devShells), not only `packages`, and it does
  # NOT include the system host overlays. Local packages come from the shared
  # overlay, which builds them from `final` so later overlays compose.
  perSystem =
    { system, ... }:
    {
      _module.args.pkgs = import inputs.nixpkgs {
        inherit system;
        config = {
          allowUnfreePredicate = pkgsPolicy.predicate pkgsPolicy.perSystem;
        };
        overlays = [ localPackagesOverlay ];
      };
    };
}
