_:

{
  flake.modules.nixos.packages =
    { config, pkgs, ... }:

    let
      packageListText = import ../../../lib/package-list.nix;
    in
    {
      environment = {
        etc.packages.text = packageListText pkgs config.environment.systemPackages;
        localBinInPath = true;
        systemPackages = with pkgs; [
          git
          wget
          curl
        ];
      };
    };
}
