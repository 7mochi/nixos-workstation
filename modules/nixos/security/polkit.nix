_:

{
  flake.modules.nixos.polkit = {
    networking.firewall.enable = true;
    security = {
      polkit.enable = true;
      sudo = {
        execWheelOnly = true;
        extraConfig = "Defaults !lecture,!pwfeedback";
      };
    };
  };
}
