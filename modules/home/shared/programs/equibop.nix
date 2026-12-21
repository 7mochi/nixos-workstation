_:

{
  flake.modules.homeManager.equibop =
    { pkgs, ... }:

    {
      programs.equibop = {
        enable = true;
        equicord = {
          settings = {
            autoUpdate = true;
            autoUpdateNotification = true;
            enabledThemes = [ "midnight-tokyo-night.css" ];
            plugins = {
              # preserved from runtime state
              BadgeAPI.enabled = true;
              BetterSettings.enabled = true;
              BiggerStreamPreview.enabled = true;
              BlurNSFW.enabled = true;
              CallTimer.enabled = true;
              CharacterCounter.enabled = true;
              ClearURLs.enabled = true;
              CommandsAPI.enabled = true;
              CrashHandler.enabled = true;
              FakeNitro.enabled = true;
              FixDiscordCss.enabled = true;
              FixImagesQuality.enabled = true;
              FriendInvites.enabled = true;
              GameActivityToggle.enabled = true;
              MessageAccessoriesAPI.enabled = true;
              MessageLogger.enabled = true;
              NoOnboardingDelay.enabled = true;
              NoTrack.disableAnalytics = true;
              NoTrack.enabled = true;
              PlatformIndicators.enabled = true;
              RevealAllSpoilers.enabled = true;
              Settings.enabled = true;
              Settings.settingsLocation = "aboveNitro";
              ShowHiddenChannels.enabled = true;
              ShowTimeoutDuration.enabled = true;
              SilentTyping.enabled = true;
              TypingIndicator.enabled = true;
              UserSettingsAPI.enabled = true;
              UserVoiceShow.enabled = true;
              ViewIcons.enabled = true;
              WebKeybinds.enabled = true;
              WebScreenShareFixes.enabled = true;
            };
            themeLinks = [ ];
            useQuickCss = true;
          };
          themes = {
            "midnight-tokyo-night" = pkgs.fetchurl {
              sha256 = "sha256-sRVvBcpqa7szUlwaPruXixozDdw4EPyAIgAKhJ2xEnk=";
              url = "https://raw.githubusercontent.com/refact0r/midnight-discord/842f3189d295265a17ad56df73326f74d40fbd19/themes/flavors/midnight-tokyo-night.theme.css";
            };
          };
        };
        # Discord blocks Discord + VPN + Linux, so pretend we're on
        # Windows until Discord stops being annoying
        package = pkgs.equibop.overrideAttrs (old: {
          postFixup = old.postFixup + ''
            wrapProgram $out/bin/equibop --add-flags "--user-agent-os windows"
          '';
        });
      };
    };
}
