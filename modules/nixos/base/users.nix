_:

{
  flake.modules.nixos.users =
    {
      config,
      identity,
      pkgs,
      ...
    }:

    let
      normalUser = name: {
        description = name;
        extraGroups = [
          "docker"
          "libvirtd"
          "networkmanager"
          "users"
          "wheel"
        ];
        isNormalUser = true;
        shell = pkgs.fish;
      };
    in
    {
      programs.fish.enable = true;
      users.mutableUsers = false;
      users.users.${identity.username} = normalUser identity.username // {
        inherit (identity) uid;
        hashedPasswordFile = config.sops.secrets.password.path;
      };
    };
}
