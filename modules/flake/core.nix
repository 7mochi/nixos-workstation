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
  flake.lib = {
    mkCacheSettings = caches: {
      extra-substituters = map (cache: cache.url) caches;
      extra-trusted-public-keys = map (cache: cache.key) caches;
    };

    mkNixos =
      {
        modules ? [ ],
        name,
        system ? nixSettings.system,
      }:
      inputs.nixpkgs.lib.nixosSystem {
        inherit system;
        modules = [
          config.flake.modules.nixos.shared
          config.flake.modules.nixos.${name}
        ]
        ++ modules;
        specialArgs = { inherit identity inputs; };
      };
  };
  imports = [
    inputs.flake-parts.flakeModules.modules
  ];
  systems = [ nixSettings.system ];
}
