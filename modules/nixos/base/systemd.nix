_:

{
  flake.modules.nixos.systemd = {
    services.journald.settings.Journal.SystemMaxUse = "50M";

    systemd = {
      oomd = {
        enableSystemSlice = true;
        enableUserSlices = true;
      };
      settings.Manager.DefaultTimeoutStopSec = "10s";
    };
  };
}
