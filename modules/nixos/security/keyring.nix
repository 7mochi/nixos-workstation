_:

{
  flake.modules.nixos.keyring =
    { pkgs, ... }:

    {
      environment.systemPackages = with pkgs; [
        age
        libsecret
        pass
        seahorse
        sops
        ssh-to-age
      ];
      services.gnome.gnome-keyring.enable = true;
    };
}
