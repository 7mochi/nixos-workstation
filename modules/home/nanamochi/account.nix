{ config, ... }:

{
  flake.modules.homeManager.nanamochi =
    { identity, ... }:

    {
      imports = [
        config.flake.modules.homeManager.shared
      ];

      home = {
        inherit (identity) username homeDirectory;
        stateVersion = "26.05";
        # https://github.com/nix-community/home-manager/issues/10231
        enableNixpkgsReleaseCheck = false;
      };

      programs.home-manager.enable = true;

      xdg.userDirs = {
        enable = true;
        createDirectories = true;
      };
    };
}
