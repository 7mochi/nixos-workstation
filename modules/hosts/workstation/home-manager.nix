{ config, ... }:

let
  userModule = config.flake.modules.homeManager.nanamochi;
in
{
  flake.modules.nixos.workstation-home-manager =
    {
      identity,
      inputs,
      ...
    }:
    {
      home-manager = {
        backupFileExtension = "backup";
        extraSpecialArgs = {
          inherit inputs identity;
        };
        useGlobalPkgs = true;
        useUserPackages = true;
        users.${identity.username} = userModule;
      };
    };
}
