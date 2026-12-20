{ config, ... }:

{
  flake.modules.nixos.system-minimal = {
    imports = map (name: config.flake.modules.nixos.${name}) [
      "kernel"
      "keyring"
      "local-packages"
      "locale"
      "motd"
      "networking"
      "nix"
      "packages"
      "sops"
      "ssh"
      "systemd"
      "users"
    ];
  };
}
