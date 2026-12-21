_:

{
  flake.modules.nixos.fonts =
    { pkgs, ... }:

    {
      fonts = {
        fontconfig.defaultFonts = {
          emoji = [ "Noto Color Emoji" ];
          monospace = [ "JetBrainsMono Nerd Font" ];
          sansSerif = [ "Inter" ];
          serif = [ "Inter" ];
        };
        packages = with pkgs; [
          inter
          nerd-fonts.jetbrains-mono
          nerd-fonts.symbols-only
          noto-fonts
          noto-fonts-color-emoji
        ];
      };
    };
}
