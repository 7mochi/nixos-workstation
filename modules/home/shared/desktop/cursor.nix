_:

{
  flake.modules.homeManager.cursor =
    { pkgs, ... }:

    let
      cursorTheme = "Bibata-Modern-Ice";
      cursorSize = 22;
    in
    {
      dconf.settings."org/gnome/desktop/interface" = {
        cursor-size = cursorSize;
        cursor-theme = cursorTheme;
      };
      home.pointerCursor = {
        enable = true;
        gtk.enable = true;
        name = cursorTheme;
        package = pkgs.bibata-cursors;
        size = cursorSize;
        x11.enable = true;
      };
      home.sessionVariables = {
        XCURSOR_SIZE = toString cursorSize;
        XCURSOR_THEME = cursorTheme;
      };
      programs.niri.settings = {
        cursor = {
          size = cursorSize;
          theme = cursorTheme;
        };

        environment = {
          XCURSOR_SIZE = toString cursorSize;
          XCURSOR_THEME = cursorTheme;
        };
      };
    };
}
