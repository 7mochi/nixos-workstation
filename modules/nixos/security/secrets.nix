{ inputs, ... }:

{
  flake.modules.nixos.sops =
    { config, identity, ... }:
    let
      user = config.users.users.${identity.username};
    in
    {
      imports = [ inputs.sops-nix.nixosModules.sops ];

      sops = {
        validateSopsFiles = true;
        defaultSopsFile = ../../../secrets/secrets.yaml;
        age = {
          keyFile = "/var/lib/sops-nix/age_key";
          generateKey = false;
          sshKeyPaths = [ ];
        };
        gnupg.sshKeyPaths = [ ];
        secrets = {
          "opencode-api-key" = {
            owner = user.name;
            inherit (user) group;
            mode = "0440";
          };
          "commandcode-api-key" = {
            owner = user.name;
            inherit (user) group;
            mode = "0440";
          };
          "inferx-api-key" = {
            owner = user.name;
            inherit (user) group;
            mode = "0440";
          };
          "radeon-api-key" = {
            owner = user.name;
            inherit (user) group;
            mode = "0440";
          };
          "mullvad-account" = {
            owner = "root";
          };
          password.neededForUsers = true;
        };
      };

      systemd.tmpfiles.rules = [
        "d /var/lib/sops-nix 1700 root root - -"
        "z /var/lib/sops-nix/age_key 0600 root root - -"
      ];
    };
}
