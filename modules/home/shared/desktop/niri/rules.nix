_:

{
  flake.modules.homeManager.niri-rules = {
    programs.niri.settings.window-rules = [
      {
        clip-to-geometry = true;
        geometry-corner-radius = {
          bottom-left = 18.0;
          bottom-right = 18.0;
          top-left = 18.0;
          top-right = 18.0;
        };
      }
      {
        draw-border-with-background = false;
        matches = [
          { app-id = "^zen-beta$"; }
        ];
      }
      {
        matches = [
          { app-id = "^steam$"; }
          { app-id = "^Steam$"; }
        ];
        variable-refresh-rate = true;
      }
      {
        default-column-width.proportion = 0.5;
        default-window-height.fixed = 720;
        matches = [
          {
            title = "^(Open|Save|Save As|Open File|Choose File|Select File|File Upload|Preferences|Settings)$";
          }
        ];
        open-floating = true;
      }
    ];
  };
}
