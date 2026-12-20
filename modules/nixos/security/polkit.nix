_:

{
  flake.modules.nixos.polkit = {
    networking.firewall.enable = true;
    security = {
      polkit = {
        enable = true;
        extraConfig = ''
          polkit.addRule(function(action, subject) {
              if (subject.isInGroup("wheel")) {
                  if (action.id.startsWith("org.freedesktop.udisks2.")) {
                      return polkit.Result.YES;
                  }
              }
          });
        '';
      };
      sudo = {
        execWheelOnly = true;
        extraConfig = "Defaults !lecture,!pwfeedback";
      };
    };
  };
}
