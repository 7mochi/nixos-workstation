{ config, inputs, ... }:

let
  pkgsPolicy = import ../../../lib/pkgs-policy.nix { lib = inputs.nixpkgs.lib; };
  cacheSettings = config.flake.lib.mkCacheSettings (builtins.attrValues config.caches);
in
{
  flake.modules.nixos.nix =
    { identity, ... }:

    {
      documentation.nixos.enable = false;
      imports = [ inputs.determinate.nixosModules.default ];
      nix = {
        channel.enable = false;
        gc.automatic = false;
        optimise = {
          automatic = true;
          dates = [ "03:45" ];
        };
        registry = builtins.mapAttrs (_name: value: { flake = value; }) (
          removeAttrs inputs [
            "qylock"
            "quarkus-skills"
          ]
        );
        settings = {
          inherit (cacheSettings) extra-substituters;
          inherit (cacheSettings) extra-trusted-public-keys;
          accept-flake-config = true;
          auto-optimise-store = false;
          connect-timeout = 5;
          cores = 0;
          experimental-features = [
            "nix-command"
            "flakes"
            "pipe-operators"
          ];
          fallback = true;
          keep-going = true;
          keep-outputs = true;
          log-lines = 50;
          max-jobs = 4;
          trusted-users = [
            "@wheel"
            identity.username
          ];
          warn-dirty = false;
        };
      };
      nixpkgs.config.allowInsecurePredicate = pkgsPolicy.predicate pkgsPolicy.insecure;
      nixpkgs.config.allowUnfreePredicate = pkgsPolicy.predicate (
        pkgsPolicy.system ++ pkgsPolicy.perSystem
      );
      programs.nh = {
        clean = {
          dates = "daily";
          enable = true;
          extraArgs = "--keep 5 --no-gcroots";
        };
        enable = true;
      };
    };
}
