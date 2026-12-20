_:

{
  flake.modules.nixos.packages =
    { config, pkgs, ... }:

    let
      packageListText = import ../../../lib/package-list.nix;
    in
    {
      environment = {
        localBinInPath = true;
        etc.packages.text = packageListText pkgs config.environment.systemPackages;
        systemPackages = with pkgs; [
          git
          wget
          curl
        ];
      };
    };
}
