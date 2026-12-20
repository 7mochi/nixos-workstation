{ inputs, ... }:

{
  flake.modules.homeManager.packages =
    { config, pkgs, ... }:

    let
      packageListText = import ../../../../lib/package-list.nix;

      dotnetCombined = pkgs.dotnetCorePackages.combinePackages [
        pkgs.dotnetCorePackages.sdk_10_0
        pkgs.dotnetCorePackages.sdk_8_0
      ];

      ocrRegion = pkgs.writeShellApplication {
        name = "ocr-region";
        runtimeInputs = with pkgs; [
          coreutils
          gnused
          grim
          libnotify
          slurp
          tesseract
          wl-clipboard
        ];
        text = ''
          image="$(mktemp --suffix=.png)"
          trap 'rm -f "$image"' EXIT

          geometry="$(slurp)" || exit 0
          grim -g "$geometry" "$image"

          text="$(tesseract "$image" stdout --psm 6 2>/dev/null | sed '/^[[:space:]]*$/d')"
          if [ -n "$text" ]; then
            printf '%s' "$text" | wl-copy
            notify-send "OCR copied" "Recognized text is in the clipboard."
          else
            notify-send "OCR empty" "No text was recognized in the selected region."
          fi
        '';
      };

      remind = pkgs.writeShellApplication {
        name = "remind";
        runtimeInputs = with pkgs; [
          coreutils
          libnotify
          systemd
        ];
        text = ''
          if [ "$#" -lt 2 ]; then
            echo "usage: remind <delay> <message...>"
            echo "example: remind 20m stretch"
            exit 1
          fi

          delay="$1"
          shift
          message="$*"
          unit="reminder-$(date +%s)"

          systemd-run --user --quiet --unit="$unit" --on-active="$delay" \
            ${pkgs.libnotify}/bin/notify-send "Reminder" "$message"
        '';
      };

      remindPrompt = pkgs.writeShellApplication {
        name = "remind-prompt";
        runtimeInputs = with pkgs; [
          coreutils
          libnotify
          systemd
          zenity
        ];
        text = ''
          result="$(
            zenity --forms \
              --title="Reminder" \
              --text="Schedule a reminder" \
              --add-entry="Delay, e.g. 20m or 2h" \
              --add-entry="Message"
          )" || exit 0

          delay="''${result%%|*}"
          message="''${result#*|}"

          if [ -z "$delay" ] || [ -z "$message" ]; then
            notify-send "Reminder skipped" "Both delay and message are required."
            exit 1
          fi

          unit="reminder-$(date +%s)"
          systemd-run --user --quiet --unit="$unit" --on-active="$delay" \
            ${pkgs.libnotify}/bin/notify-send "Reminder" "$message"

          notify-send "Reminder set" "$message in $delay"
        '';
      };

      hldsConsole = pkgs.writeShellApplication {
        name = "hlds-console";
        runtimeInputs = with pkgs; [
          coreutils
          docker
        ];
        text = ''
          container="''${HLDS_CONTAINER:-hlds}"

          cleanup() {
            if [ -n "''${log_pid:-}" ]; then
              kill "$log_pid" 2>/dev/null || true
              wait "$log_pid" 2>/dev/null || true
            fi
          }

          trap cleanup EXIT INT TERM

          docker logs --tail 0 -f "$container" &
          log_pid=$!

          docker exec -i "$container" sh -c 'cat > /proc/1/fd/0'
        '';
      };

      noticeNow = pkgs.writeShellApplication {
        name = "notice-now";
        runtimeInputs = with pkgs; [
          coreutils
          libnotify
        ];
        text = ''
          notify-send "Now" "$(date '+%A, %d %B %Y %H:%M')"
        '';
      };
    in
    {
      imports = [ inputs.nix-index-database.homeModules.nix-index ];

      home.packages =
        (with pkgs; [
          # Desktop
          adw-gtk3
          obsidian
          zed-editor
          virt-viewer
          bruno
          dbeaver-bin
          inputs.self.packages.${pkgs.stdenv.hostPlatform.system}.yapfast

          # Files/media
          celluloid
          file-roller
          filezilla
          kdePackages.breeze-icons
          nautilus
          loupe
          papers
          mpv
          obs-studio
          qbittorrent
          resources
          mission-center

          # Games
          gamescope
          mangohud
          inputs.self.packages.${pkgs.stdenv.hostPlatform.system}.ctr-nitro-fueled-appimage
          inputs.self.packages.${pkgs.stdenv.hostPlatform.system}.osu-lazer-torii-appimage
          inputs.self.packages.${pkgs.stdenv.hostPlatform.system}.retrogecko
          inputs.self.packages.${pkgs.stdenv.hostPlatform.system}.power-bomberman
          inputs.self.packages.${pkgs.stdenv.hostPlatform.system}.citron-nextendo
          inputs.self.packages.${pkgs.stdenv.hostPlatform.system}.tenkaichi3decomp
          inputs.self.packages.${pkgs.stdenv.hostPlatform.system}.pengvin

          # Music
          pear-desktop

          # CLI
          atuin
          bat
          btop
          clang
          clang-tools
          cmake
          comma
          dotnetCombined
          duf
          dust
          entr
          eza
          fastfetch
          fd
          fzf
          gh-dash
          inputs.self.packages.${pkgs.stdenv.hostPlatform.system}.hdsentinel
          hyperfine
          ilspycmd
          jq
          p7zip
          just
          lsof
          mailpit
          nh
          ninja
          nix-index
          nix-output-monitor
          nvd
          inputs.llm-agents.packages.${pkgs.stdenv.hostPlatform.system}.command-code
          inputs.llm-agents.packages.${pkgs.stdenv.hostPlatform.system}.opencode
          inputs.llm-agents.packages.${pkgs.stdenv.hostPlatform.system}.claude-code
          procs
          python313
          ripgrep
          ripgrep-all
          tokei
          tree
          unrar
          unzip
          watchexec
          xmake
          yt-dlp
          zoxide

          # Infra
          lazydocker
        ])
        ++ [
          hldsConsole
          noticeNow
          ocrRegion
          remind
          remindPrompt
        ];

      systemd.user.services.warp-taskbar = {
        Unit = {
          Description = "Cloudflare One Client Taskbar";
          After = [ "graphical-session.target" ];
          PartOf = [ "graphical-session.target" ];
        };
        Service = {
          Type = "dbus";
          BusName = "com.cloudflare.WarpTaskbar";
          ExecStart = "${pkgs.cloudflare-warp}/bin/warp-taskbar";
          Restart = "always";
          RestartSec = 5;
        };
        Install.WantedBy = [ "graphical-session.target" ];
      };

      xdg.configFile."packages-hm".text = packageListText pkgs config.home.packages;

      xdg.mimeApps = {
        enable = true;
        defaultApplications = {
          "inode/directory" = "org.gnome.Nautilus.desktop";

          "text/html" = "zen-beta.desktop";
          "text/xml" = "zen-beta.desktop";
          "application/xhtml+xml" = "zen-beta.desktop";
          "application/xml" = "zen-beta.desktop";
          "x-scheme-handler/http" = "zen-beta.desktop";
          "x-scheme-handler/https" = "zen-beta.desktop";

          "application/pdf" = "org.gnome.Papers.desktop";
          "application/x-bzpdf" = "org.gnome.Papers.desktop";
          "application/x-gzpdf" = "org.gnome.Papers.desktop";
          "application/x-xzpdf" = "org.gnome.Papers.desktop";

          "image/avif" = "org.gnome.Loupe.desktop";
          "image/bmp" = "org.gnome.Loupe.desktop";
          "image/gif" = "org.gnome.Loupe.desktop";
          "image/heic" = "org.gnome.Loupe.desktop";
          "image/jpeg" = "org.gnome.Loupe.desktop";
          "image/jxl" = "org.gnome.Loupe.desktop";
          "image/png" = "org.gnome.Loupe.desktop";
          "image/svg+xml" = "org.gnome.Loupe.desktop";
          "image/tiff" = "org.gnome.Loupe.desktop";
          "image/webp" = "org.gnome.Loupe.desktop";

          "audio/flac" = "io.github.celluloid_player.Celluloid.desktop";
          "audio/mp4" = "io.github.celluloid_player.Celluloid.desktop";
          "audio/mpeg" = "io.github.celluloid_player.Celluloid.desktop";
          "audio/ogg" = "io.github.celluloid_player.Celluloid.desktop";
          "audio/wav" = "io.github.celluloid_player.Celluloid.desktop";
          "audio/webm" = "io.github.celluloid_player.Celluloid.desktop";
          "video/mp4" = "io.github.celluloid_player.Celluloid.desktop";
          "video/mpeg" = "io.github.celluloid_player.Celluloid.desktop";
          "video/quicktime" = "io.github.celluloid_player.Celluloid.desktop";
          "video/webm" = "io.github.celluloid_player.Celluloid.desktop";
          "video/x-matroska" = "io.github.celluloid_player.Celluloid.desktop";
          "video/x-msvideo" = "io.github.celluloid_player.Celluloid.desktop";

          "application/bzip2" = "org.gnome.FileRoller.desktop";
          "application/gzip" = "org.gnome.FileRoller.desktop";
          "application/vnd.rar" = "org.gnome.FileRoller.desktop";
          "application/zip" = "org.gnome.FileRoller.desktop";
          "application/zstd" = "org.gnome.FileRoller.desktop";
          "application/x-7z-compressed" = "org.gnome.FileRoller.desktop";
          "application/x-bzip" = "org.gnome.FileRoller.desktop";
          "application/x-bzip2" = "org.gnome.FileRoller.desktop";
          "application/x-bzip-compressed-tar" = "org.gnome.FileRoller.desktop";
          "application/x-compressed-tar" = "org.gnome.FileRoller.desktop";
          "application/x-gzip" = "org.gnome.FileRoller.desktop";
          "application/x-rar" = "org.gnome.FileRoller.desktop";
          "application/x-rar-compressed" = "org.gnome.FileRoller.desktop";
          "application/x-tar" = "org.gnome.FileRoller.desktop";
          "application/x-xz" = "org.gnome.FileRoller.desktop";
          "application/x-xz-compressed-tar" = "org.gnome.FileRoller.desktop";

          "application/json" = "dev.zed.Zed.desktop";
          "application/x-yaml" = "dev.zed.Zed.desktop";
          "text/css" = "dev.zed.Zed.desktop";
          "text/javascript" = "dev.zed.Zed.desktop";
          "text/markdown" = "dev.zed.Zed.desktop";
          "text/plain" = "dev.zed.Zed.desktop";
          "text/x-python" = "dev.zed.Zed.desktop";
          "text/x-shellscript" = "dev.zed.Zed.desktop";
          "text/yaml" = "dev.zed.Zed.desktop";
        };
      };
    };
}
