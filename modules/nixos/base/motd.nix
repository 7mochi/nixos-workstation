{ inputs, ... }:

{
  flake.modules.nixos.motd =
    { config, lib, ... }:
    {
      console.earlySetup = true;

      environment.etc.motd.text =
        let
          d = inputs.nixpkgs.lastModifiedDate;
          nixpkgsDate = "${part 0 4}-${part 4 2}-${part 6 2} ${part 8 2}:${part 10 2}:${part 12 2} UTC";
          part = start: len: lib.substring start len d;
        in
        ''
          NixOS release: ${config.system.nixos.release}
          Nixpkgs revision: ${inputs.nixpkgs.rev} (${nixpkgsDate})
        '';

      users.motdFile = "/etc/motd";
    };
}
