_:

{
  flake.modules.homeManager.osu-stable =
    { inputs, lib, ... }:
    {
      home.activation.osuStableLink = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
        mkdir -p "$HOME/.local/share/nix-osu-stable"
        if [ -e "/media/ssd/other_games/osu!stable/osu!" ]; then
          ln -sfn "/media/ssd/other_games/osu!stable/osu!" "$HOME/.local/share/nix-osu-stable/osu"
        else
          echo "osu!stable source not found under /media/ssd; skipping symlink" >&2
        fi
      '';
      imports = [ inputs.nix-osu-stable.homeModules.osu-stable ];
      programs.osu-stable = {
        arrpc = true;
        enable = true;
        environment.WINE_OSU_USE_X11 = "1";
        settings = {
          AutomaticCursorSizing = 0;
          ConfineMouse = "Fullscreen";
          CursorSize = 1.04;
          CustomFrameLimit = 240;
          DimLevel = 100;
          DiscordRichPresence = 1;
          FrameSync = "Unlimited";
          Fullscreen = 0;
          HeightFullscreen = 1080;
          HighResolution = 0;
          IHateHavingFun = 1;
          IgnoreBeatmapSamples = 1;
          IgnoreBeatmapSkins = 1;
          KeyOverlay = 1;
          ManiaSpeed = 20;
          MenuTriangles = 1;
          MinimiseOnAltTabFullscreen = 1;
          MouseDisableButtons = 1;
          MouseSpeed = 1;
          Offset = -35;
          PopupDuringGameplay = 0;
          ProgressBarType = "Pie";
          RankType = "Local";
          RawInput = 0;
          RefreshRate = 60;
          ScaleMode = "WidescreenConservative";
          ScoreMeter = "Error";
          Shaders = 0;
          ShowSpectators = 1;
          ShowStoryboard = 0;
          Skin = "Default";
          SkinSamples = 1;
          SongSelectThumbnails = 1;
          UsePerBeatmapManiaSpeed = 0;
          UseSkinCursor = 0;
          Video = 0;
          VolumeEffect = 50;
          VolumeMusic = 60;
          VolumeUniversal = 5;
          WidthFullscreen = 1920;
          keyAuto = "V";
          keyAutopilot = "X";
          keyBossKey = "Insert";
          keyDecreaseAudioOffset = "OemMinus";
          keyDecreaseSpeed = "F3";
          keyDisableMouseButtons = "F10";
          keyDoubleTime = "D";
          keyEasy = "Q";
          keyFlashlight = "G";
          keyFruitsDash = "S";
          keyFruitsLeft = "H";
          keyFruitsRight = "K";
          keyHalfTime = "E";
          keyHardRock = "A";
          keyHidden = "F";
          keyIncreaseAudioOffset = "OemPlus";
          keyIncreaseSpeed = "F4";
          keyNoFail = "W";
          keyOsuLeft = "C";
          keyOsuRight = "Z";
          keyOsuSmoke = "H";
          keyPause = "Escape";
          keyQuickRetry = "OemTilde";
          keyRelax = "Z";
          keyScoreV2 = "B";
          keyScreenshot = "F12";
          keySkip = "Space";
          keySpunOut = "C";
          keySuddenDeath = "S";
          keyTaikoInnerLeft = "X";
          keyTaikoInnerRight = "C";
          keyTaikoOuterLeft = "Z";
          keyTaikoOuterRight = "V";
          keyToggleChat = "F8";
          keyToggleExtendedChat = "F9";
          keyToggleFrameLimiter = "F7";
          keyToggleScoreboard = "Tab";
          keyVolumeDecrease = "Down";
          keyVolumeIncrease = "Up";
        };
      };
    };
}
