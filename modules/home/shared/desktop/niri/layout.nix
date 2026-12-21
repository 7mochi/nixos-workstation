_:

{
  flake.modules.homeManager.niri-layout = {
    programs.niri.settings = {
      input = {
        keyboard.xkb = {
          layout = "us";
          variant = "altgr-intl";
        };
        touchpad = {
          disabled-on-external-mouse = true;
          natural-scroll = true;
          tap = true;
        };
      };

      layout = {
        border.enable = false;
        center-focused-column = "never";
        default-column-width.proportion = 0.5;
        focus-ring.enable = true;
        gaps = 28;
        preset-column-widths = [
          { proportion = 0.33333; }
          { proportion = 0.5; }
          { proportion = 0.66667; }
          { proportion = 1.0; }
        ];
      };
    };
  };
}
