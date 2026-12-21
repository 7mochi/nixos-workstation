{ lib, ... }:

{
  flake.modules.homeManager.niri-bindings =
    let
      noArg = action: {
        action.${action} = [ ];
      };

      withArg = action: value: {
        action.${action} = value;
      };

      spawn = command: {
        action.spawn = command;
      };

      mkDirectionalBinds =
        modifier:
        {
          down,
          left,
          right,
          up,
        }:
        {
          "${modifier}+Down" = noArg down;
          "${modifier}+H" = noArg left;
          "${modifier}+J" = noArg down;
          "${modifier}+K" = noArg up;
          "${modifier}+L" = noArg right;
          "${modifier}+Left" = noArg left;
          "${modifier}+Right" = noArg right;
          "${modifier}+Up" = noArg up;
        };

      mkWorkspaceNumberBinds =
        modifier: action:
        builtins.listToAttrs (
          map (workspace: {
            name = "${modifier}+${toString workspace}";
            value = withArg action workspace;
          }) (lib.range 1 9)
        );

      mkScrollBinds =
        modifier:
        {
          down,
          left,
          right,
          up,
        }:
        {
          "${modifier}+WheelScrollDown" = {
            action.${down} = [ ];
            cooldown-ms = 150;
          };
          "${modifier}+WheelScrollLeft" = noArg left;
          "${modifier}+WheelScrollRight" = noArg right;
          "${modifier}+WheelScrollUp" = {
            action.${up} = [ ];
            cooldown-ms = 150;
          };
        };

      noctalia =
        command:
        [
          "noctalia"
          "msg"
        ]
        ++ command;
    in
    {
      programs.niri.settings.binds = lib.mkMerge [
        {
          "Alt+Print" = noArg "screenshot-window";
          "Ctrl+Alt+Delete" = noArg "quit";
          "Ctrl+Print" = noArg "screenshot-screen";
          "Mod+Alt+L" = spawn (noctalia [
            "session"
            "lock"
          ]);
          "Mod+B" = spawn "zen-beta";
          "Mod+BracketLeft" = noArg "consume-or-expel-window-left";
          "Mod+BracketRight" = noArg "consume-or-expel-window-right";
          "Mod+C" = noArg "center-column";
          "Mod+Comma" = spawn (noctalia [ "settings-toggle" ]);
          "Mod+Ctrl+Alt+T" = spawn "notice-now";
          "Mod+Ctrl+C" = noArg "center-visible-columns";
          "Mod+Ctrl+End" = noArg "move-column-to-last";
          "Mod+Ctrl+F" = noArg "expand-column-to-available-width";
          "Mod+Ctrl+Home" = noArg "move-column-to-first";
          "Mod+Ctrl+I" = noArg "move-column-to-workspace-up";
          "Mod+Ctrl+Page_Down" = noArg "move-column-to-workspace-down";
          "Mod+Ctrl+Page_Up" = noArg "move-column-to-workspace-up";
          "Mod+Ctrl+Print" = spawn "ocr-region";
          "Mod+Ctrl+R" = spawn "remind-prompt";
          "Mod+Ctrl+Shift+S" = spawn (noctalia [ "screenshot-fullscreen" ]);
          "Mod+Ctrl+Shift+Space" = spawn (noctalia [ "theme-mode-toggle" ]);
          "Mod+Ctrl+U" = noArg "move-column-to-workspace-down";
          "Mod+Ctrl+V" = spawn (noctalia [
            "panel-toggle"
            "clipboard"
          ]);
          "Mod+E" = spawn "nautilus";
          "Mod+End" = noArg "focus-column-last";
          "Mod+Equal" = withArg "set-column-width" "+10%";
          "Mod+Escape" = {
            action.toggle-keyboard-shortcuts-inhibit = [ ];
            allow-inhibiting = false;
          };
          "Mod+F" = noArg "maximize-column";
          "Mod+Home" = noArg "focus-column-first";
          "Mod+I" = noArg "focus-workspace-up";
          "Mod+M" = noArg "maximize-column";
          "Mod+Minus" = withArg "set-column-width" "-10%";
          "Mod+N" = spawn (noctalia [ "notification-clear-active" ]);
          "Mod+O" = {
            action.toggle-overview = [ ];
            repeat = false;
          };
          "Mod+Page_Down" = noArg "focus-workspace-down";
          "Mod+Page_Up" = noArg "focus-workspace-up";
          "Mod+Period" = noArg "expel-window-from-column";
          "Mod+Q" = noArg "close-window";
          "Mod+R" = noArg "switch-preset-column-width";
          "Mod+Return" = spawn "kitty";
          "Mod+S" = spawn (noctalia [
            "panel-toggle"
            "control-center"
          ]);
          "Mod+Shift+B" = spawn [
            "zen-beta"
            "--private-window"
          ];
          "Mod+Shift+Comma" = noArg "consume-window-into-column";
          "Mod+Shift+D" = spawn [
            "kitty"
            "-e"
            "lazydocker"
          ];
          "Mod+Shift+E" = noArg "quit";
          "Mod+Shift+Equal" = withArg "set-window-height" "+10%";
          "Mod+Shift+F" = noArg "fullscreen-window";
          "Mod+Shift+G" = spawn [
            "kitty"
            "-e"
            "lazygit"
          ];
          "Mod+Shift+I" = noArg "move-workspace-up";
          "Mod+Shift+M" = spawn [
            "kitty"
            "-e"
            "btop"
          ];
          "Mod+Shift+Minus" = withArg "set-window-height" "-10%";
          "Mod+Shift+N" = spawn (noctalia [ "notification-dnd-toggle" ]);
          "Mod+Shift+P" = noArg "power-off-monitors";
          "Mod+Shift+Page_Down" = noArg "move-workspace-down";
          "Mod+Shift+Page_Up" = noArg "move-workspace-up";
          "Mod+Shift+R" = noArg "switch-preset-column-width-back";
          "Mod+Shift+S" = spawn (noctalia [ "screenshot-region" ]);
          "Mod+Shift+Slash" = noArg "show-hotkey-overlay";
          "Mod+Shift+U" = noArg "move-workspace-down";
          "Mod+Shift+V" = noArg "switch-focus-between-floating-and-tiling";
          "Mod+Shift+W" = spawn (noctalia [
            "panel-toggle"
            "wallpaper"
          ]);
          "Mod+Space" = spawn (noctalia [
            "panel-toggle"
            "launcher"
          ]);
          "Mod+T" = spawn "kitty";
          "Mod+Tab" = noArg "focus-workspace-previous";
          "Mod+U" = noArg "focus-workspace-down";
          "Mod+V" = noArg "toggle-window-floating";
          "Mod+W" = noArg "toggle-column-tabbed-display";
          "Print" = noArg "screenshot";
          "XF86AudioLowerVolume" = spawn (noctalia [ "volume-down" ]);
          "XF86AudioMute" = spawn (noctalia [ "volume-mute" ]);
          "XF86AudioNext" = spawn [
            "playerctl"
            "next"
          ];
          "XF86AudioPlay" = spawn [
            "playerctl"
            "play-pause"
          ];
          "XF86AudioPrev" = spawn [
            "playerctl"
            "previous"
          ];
          "XF86AudioRaiseVolume" = spawn (noctalia [ "volume-up" ]);
          "XF86AudioStop" = spawn [
            "playerctl"
            "stop"
          ];
          "XF86MonBrightnessDown" = spawn (noctalia [ "brightness-down" ]);
          "XF86MonBrightnessUp" = spawn (noctalia [ "brightness-up" ]);
        }

        (mkDirectionalBinds "Mod" {
          down = "focus-window-down";
          left = "focus-column-left";
          right = "focus-column-right";
          up = "focus-window-up";
        })

        (mkDirectionalBinds "Mod+Ctrl" {
          down = "move-window-down";
          left = "move-column-left";
          right = "move-column-right";
          up = "move-window-up";
        })

        (mkDirectionalBinds "Mod+Shift" {
          down = "focus-monitor-down";
          left = "focus-monitor-left";
          right = "focus-monitor-right";
          up = "focus-monitor-up";
        })

        (mkDirectionalBinds "Mod+Shift+Ctrl" {
          down = "move-column-to-monitor-down";
          left = "move-column-to-monitor-left";
          right = "move-column-to-monitor-right";
          up = "move-column-to-monitor-up";
        })

        (mkScrollBinds "Mod" {
          down = "focus-workspace-down";
          left = "focus-column-left";
          right = "focus-column-right";
          up = "focus-workspace-up";
        })

        (mkScrollBinds "Mod+Ctrl" {
          down = "move-column-to-workspace-down";
          left = "move-column-left";
          right = "move-column-right";
          up = "move-column-to-workspace-up";
        })

        (mkWorkspaceNumberBinds "Mod" "focus-workspace")
        (mkWorkspaceNumberBinds "Mod+Ctrl" "move-column-to-workspace")
      ];
    };
}
