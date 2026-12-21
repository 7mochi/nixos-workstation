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
        age = {
          generateKey = false;
          keyFile = "/var/lib/sops-nix/age_key";
          sshKeyPaths = [ ];
        };
        defaultSopsFile = ../../../secrets/secrets.yaml;
        gnupg.sshKeyPaths = [ ];
        secrets = {
          "commandcode-api-key" = {
            inherit (user) group;
            mode = "0440";
            owner = user.name;
          };
          "inferx-api-key" = {
            inherit (user) group;
            mode = "0440";
            owner = user.name;
          };
          "mullvad-account" = {
            owner = "root";
          };
          "opencode-api-key" = {
            inherit (user) group;
            mode = "0440";
            owner = user.name;
          };
          password.neededForUsers = true;
          "radeon-api-key" = {
            inherit (user) group;
            mode = "0440";
            owner = user.name;
          };
        };
        validateSopsFiles = true;
      };

      systemd.tmpfiles.rules = [
        "d /var/lib/sops-nix 1700 root root - -"
        "z /var/lib/sops-nix/age_key 0600 root root - -"
      ];
    };
}
