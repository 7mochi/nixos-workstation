{
  config,
  inputs,
  ...
}:

let
  nixSettings = import ../../lib/nix-settings.nix;
  identity = import ../../lib/identity.nix;
in
{
  imports = [
    inputs.flake-parts.flakeModules.modules
  ];

  systems = [ nixSettings.system ];

  flake.lib = {
    mkCacheSettings = caches: {
      extra-substituters = map (cache: cache.url) caches;
      extra-trusted-public-keys = map (cache: cache.key) caches;
    };

    mkNixos =
      {
        name,
        system ? nixSettings.system,
        modules ? [ ],
      }:
      inputs.nixpkgs.lib.nixosSystem {
        inherit system;

        specialArgs = { inherit identity inputs; };

        modules = [
          config.flake.modules.nixos.shared
          config.flake.modules.nixos.${name}
        ]
        ++ modules;
      };
  };
}
