{ config, inputs, ... }:

let
  pkgsPolicy = import ../../../lib/pkgs-policy.nix { lib = inputs.nixpkgs.lib; };
  cacheSettings = config.flake.lib.mkCacheSettings (builtins.attrValues config.caches);
in
{
  flake.modules.nixos.nix =
    { identity, ... }:

    {
      imports = [ inputs.determinate.nixosModules.default ];

      nixpkgs.config.allowUnfreePredicate = pkgsPolicy.predicate pkgsPolicy.system;
      nixpkgs.config.allowInsecurePredicate = pkgsPolicy.predicate pkgsPolicy.insecure;

      nix = {
        channel.enable = false;

        registry = builtins.mapAttrs (_name: value: { flake = value; }) (
          removeAttrs inputs [
            "qylock"
            "quarkus-skills"
          ]
        );

        settings = {
          experimental-features = [
            "nix-command"
            "flakes"
          ];

          accept-flake-config = true;

          trusted-users = [
            "@wheel"
            identity.username
          ];

          inherit (cacheSettings) extra-substituters;
          inherit (cacheSettings) extra-trusted-public-keys;

          fallback = true;
          connect-timeout = 5;
          keep-going = true;
          log-lines = 50;

          auto-optimise-store = false;
          max-jobs = 4;
          cores = 0;
          keep-outputs = true;
        };

        gc.automatic = false;

        optimise = {
          automatic = true;
          dates = [ "03:45" ];
        };
      };

      documentation.nixos.enable = false;

      programs.nh = {
        enable = true;
        clean = {
          enable = true;
          dates = "daily";
          extraArgs = "--keep 5 --no-gcroots";
        };
      };
    };
}
