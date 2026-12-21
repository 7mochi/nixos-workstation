{
  flake.modules.nixos.monitors =
    { identity, ... }:

    {
      home-manager.users.${identity.username}.programs.niri.settings.outputs = {
        "GIGA-BYTE TECHNOLOGY CO., LTD. GIGABYTE G24F 21180B001914" = {
          mode = {
            height = 1080;
            refresh = 165.0;
            width = 1920;
          };
          position = {
            x = 2560;
            y = 0;
          };
          scale = 1.0;
        };
        "Xiaomi Corporation Mi Monitor 5745300008782" = {
          focus-at-startup = true;
          mode = {
            height = 1440;
            refresh = 180.0;
            width = 2560;
          };
          position = {
            x = 0;
            y = 0;
          };
          scale = 1.0;
        };
      };
    };
}
