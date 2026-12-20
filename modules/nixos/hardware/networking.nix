_:

{
  flake.modules.nixos.networking =
    { config, pkgs, ... }:

    {
      networking.networkmanager.enable = true;

      services.resolved.enable = false;
      networking.resolvconf.enable = true;

      services.mullvad-vpn = {
        enable = true;
        gui.enable = true;
        enableEarlyBootBlocking = true;
      };

      services.cloudflare-warp = {
        enable = true;
        openFirewall = true;
      };

      systemd.services = {
        cloudflare-warp.preStart = ''
          for f in conf.json settings.json consumer-settings.json final-overrides-settings.json; do
            p="/var/lib/cloudflare-warp/$f"
            [ -f "$p" ] || continue
            if ${pkgs.jq}/bin/jq -e 'type == "object" and has("always_on")' "$p" >/dev/null 2>&1; then
              tmp="$(${pkgs.coreutils}/bin/mktemp "/var/lib/cloudflare-warp/.$f.XXXXXX")"
              ${pkgs.jq}/bin/jq '.always_on = false' "$p" > "$tmp"
              ${pkgs.coreutils}/bin/chmod 600 "$tmp"
              ${pkgs.coreutils}/bin/mv "$tmp" "$p"
            fi
          done
        '';

        mullvad-daemon = {
          environment.MULLVAD_SETTINGS_DIR = "/var/lib/mullvad-vpn";

          postStart =
            let
              mullvad = config.services.mullvad-vpn.package;
            in
            ''
              while ! ${mullvad}/bin/mullvad status >/dev/null 2>&1; do sleep 1; done
              ${mullvad}/bin/mullvad auto-connect set on || true
              ${mullvad}/bin/mullvad lan set allow || true
              ${mullvad}/bin/mullvad lockdown-mode set on || true
              ${mullvad}/bin/mullvad dns set default --block-ads --block-trackers --block-malware || true
            '';
        };

        mullvad-login = {
          after = [
            "mullvad-daemon.service"
            "network-online.target"
          ];
          requires = [ "mullvad-daemon.service" ];
          wants = [ "network-online.target" ];
          wantedBy = [ "multi-user.target" ];
          serviceConfig = {
            Type = "oneshot";
            ExecStart = pkgs.writeShellScript "mullvad-login" ''
              while ! ${pkgs.mullvad}/bin/mullvad status >/dev/null 2>&1; do sleep 1; done
              if ${pkgs.mullvad}/bin/mullvad account get 2>/dev/null | grep -qi 'not logged in'; then
                for _ in $(${pkgs.coreutils}/bin/seq 1 60); do
                  ${pkgs.mullvad}/bin/mullvad account login "$(cat /run/secrets/mullvad-account)" && exit 0
                  sleep 2
                done
                exit 1
              fi
            '';
          };
        };
      };
    };
}
