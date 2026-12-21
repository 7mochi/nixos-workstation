{
  flake.modules.nixos.syncthing =
    { identity, ... }:

    {
      services.syncthing = {
        configDir = "${identity.homeDirectory}/.config/syncthing";
        dataDir = identity.homeDirectory;
        enable = true;
        group = "users";
        openDefaultPorts = true;
        user = identity.username;
      };
    };
}
