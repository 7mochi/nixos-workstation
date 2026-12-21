{
  config,
  lib,
  ...
}:

{
  perSystem =
    {
      pkgs,
      self',
      ...
    }:
    let
      hosts = config.flake.nixosConfigurations;
      hostName = builtins.head (builtins.attrNames hosts);
      host = hosts.${hostName};

      updatable = lib.filterAttrs (
        name: pkg: (pkg.passthru.updateScript or null) != null && !(lib.hasPrefix "write-" name)
      ) self'.packages;

      skipped = lib.filterAttrs (
        name: pkg: (pkg.passthru.updateScript or null) == null && !(lib.hasPrefix "write-" name)
      ) self'.packages;

      updatePkgs = pkgs.writeShellApplication {
        name = "update-pkgs";
        runtimeInputs = [ pkgs.nix-update ];
        text = ''
          if [[ ! -f flake.nix ]]; then
            echo "update-pkgs: run this from the repository root" >&2
            exit 1
          fi

          # Keep the helper's impure `<nixpkgs>` lookups on the flake's nixpkgs
          # and avoid probing missing root channels.
          export NIX_PATH="nixpkgs=flake:nixpkgs"

          ${lib.concatMapStrings (name: ''
            echo "==> ${name}"
            nix-update ${lib.escapeShellArg name} --flake --use-update-script
          '') (lib.attrNames updatable)}
          ${lib.optionalString (skipped != { }) ''
            echo
            echo "Without an automatic updater: ${lib.concatStringsSep " " (lib.attrNames skipped)}"
          ''}
        '';
      };
    in
    {
      apps = {
        update-pkgs = {
          program = "${updatePkgs}/bin/update-pkgs";
          type = "app";
        };
        vm = {
          program = "${host.config.system.build.vm}/bin/run-${hostName}-vm";
          type = "app";
        };
      };
    };
}
