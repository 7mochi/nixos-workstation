{ inputs, ... }:

{
  flake.modules.homeManager.noctalia =
    { config, pkgs, ... }:

    let
      qtctSettings = qtct: {
        Appearance = {
          color_scheme_path = "${config.home.homeDirectory}/.config/${qtct}/colors/noctalia.conf";
          custom_palette = true;
          icon_theme = "breeze-dark";
          standard_dialogs = "xdgdesktopportal";
          style = "kvantum";
        };

        Interface = {
          activate_item_on_single_click = 1;
          buttonbox_layout = 0;
          cursor_flash_time = 1000;
          dialog_buttons_have_icons = 1;
          double_click_interval = 400;
          keyboard_scheme = 2;
          menus_have_icons = true;
          show_shortcuts_in_context_menus = true;
          toolbutton_style = 4;
          underline_shortcut = 1;
          wheel_scroll_lines = 3;
        };
      };
    in

    {
      imports = [ inputs.noctalia.homeModules.default ];
      programs.noctalia = {
        enable = true;

        settings = {
          backdrop = {
            blur_intensity = 0.85;
            enabled = true;
            tint_intensity = 0.45;
          };
          bar.default = {
            background_opacity = 0.58;
            center = [
              "clock"
            ];
            end = [
              "media"
              "tray"
              "notifications"
              "clipboard"
              "network"
              "volume"
              "brightness"
              "battery"
              "screenshot"
              "theme_mode"
              "control-center"
              "session"
            ];
            margin_edge = 10;
            margin_ends = 300;
            radius = 18;
            shadow = true;
            start = [
              "launcher"
              "wallpaper"
              "workspaces"
              "active_window"
            ];
          };
          notification.background_opacity = 0.78;
          osd.background_opacity = 0.78;
          shell = {
            corner_radius_scale = 1.25;
            panel = {
              background_blur = true;
              borders = true;
              clipboard_placement = "centered";
              control_center_placement = "attached";
              launcher_placement = "centered";
              session_placement = "attached";
              shadow = true;
              transparency_mode = "glass";
              wallpaper_placement = "attached";
            };
            shadow = {
              alpha = 0.52;
              direction = "down";
            };
          };
          theme = {
            builtin = "Tokyo-Night";
            mode = "dark";
            source = "builtin";
            templates = {
              builtin_ids = [
                "gtk3"
                "gtk4"
                "kcolorscheme"
                "kitty"
                "niri"
                "qt"
                "starship"
              ];
              enable_builtin_templates = true;
              user.kvantum = {
                index = 20;
                input_path = "$XDG_CONFIG_HOME/noctalia/templates/kvantum/Noctalia.kvconfig";
                output_path = "$XDG_CONFIG_HOME/Kvantum/Noctalia/Noctalia.kvconfig";
              };
            };
          };
          wallpaper = {
            directory = "~/Pictures/Wallpapers";
            edge_smoothness = 0.3;
            enabled = true;
            fill_mode = "crop";
            transition = [
              "fade"
              "wipe"
              "disc"
              "stripes"
              "zoom"
              "honeycomb"
            ];
            transition_duration = 1500;
          };
          widget.workspaces = {
            minimal = true;
            type = "workspaces";
          };
        };
      };
      qt = {
        enable = true;
        kvantum = {
          enable = true;
          settings.General.theme = "Noctalia";
        };
        platformTheme.name = "qtct";
        qt5ctSettings = qtctSettings "qt5ct";
        qt6ctSettings = qtctSettings "qt6ct";
        style.name = "kvantum";
      };
      xdg.configFile = {
        "Kvantum/Noctalia/Noctalia.svg".source =
          "${pkgs.qt6Packages.qtstyleplugin-kvantum}/share/Kvantum/KvAdaptaDark/KvAdaptaDark.svg";
        "noctalia/templates/kvantum/Noctalia.kvconfig".source =
          ../config/noctalia/templates/kvantum/Noctalia.kvconfig;
      };
    };
}
