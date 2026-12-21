{ config, ... }:

{
  flake.modules.homeManager.nanamochi =
    { identity, ... }:

    {
      home = {
        inherit (identity) username homeDirectory;
        # https://github.com/nix-community/home-manager/issues/10231
        enableNixpkgsReleaseCheck = false;
        stateVersion = "26.05";
      };
      imports = [
        config.flake.modules.homeManager.shared
      ];
      programs.home-manager.enable = true;
      xdg.userDirs = {
        createDirectories = true;
        enable = true;
      };
    };
}
