{
  flake.modules.nixos.samba =
    { identity, ... }:

    let
      sharePath = "${identity.homeDirectory}/Shared";
    in
    {
      networking.firewall.interfaces = {
        virbr0 = {
          allowedTCPPorts = [
            139
            445
          ];
          allowedUDPPorts = [
            137
            138
          ];
        };
        vmnet8 = {
          allowedTCPPorts = [
            139
            445
          ];
          allowedUDPPorts = [
            137
            138
          ];
        };
      };
      services.samba = {
        enable = true;
        settings = {
          global = {
            "hosts allow" = "192.168.122. 172.16.72. 127.0.0.1";
            "hosts deny" = "0.0.0.0/0";
            "map to guest" = "Bad User";
            "ntlm auth" = "yes";
            "server min protocol" = "NT1";
          };

          shared = {
            browseable = "yes";
            "create mask" = "0644";
            "directory mask" = "0755";
            "force group" = "users";
            "force user" = identity.username;
            "guest ok" = "yes";
            path = sharePath;
            "read only" = "no";
          };
        };
      };
      systemd.tmpfiles.rules = [ "d ${sharePath} 0755 ${identity.username} users -" ];
    };
}
