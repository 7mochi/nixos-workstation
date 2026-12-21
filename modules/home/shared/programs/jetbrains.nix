{ inputs, ... }:

{
  flake.modules.homeManager.jetbrains =
    { pkgs, ... }:

    {
      home = {
        file = {
          ".config/JetBrains/IntelliJIdea2026.2/options/colors.scheme.xml".text = ''
            <application>
              <component name="EditorColorsManagerImpl">
                <global_color_scheme name="TokyoDark" />
              </component>
            </application>
          '';
          ".config/JetBrains/IntelliJIdea2026.2/options/laf.xml".text = ''
            <application>
              <component name="LafManager">
                <laf themeId="com.junkfactory.tokyodark" />
              </component>
            </application>
          '';
          ".jdks/jdk25" = {
            recursive = true;
            source = "${pkgs.jdk25.home}";
          };
          ".jdks/jdk8" = {
            recursive = true;
            source = "${pkgs.jdk8.home}";
          };
        };
        packages = [
          (inputs.nix-jetbrains-plugins.lib.buildIdeWithPlugins pkgs pkgs.intellij-idea [
            "izhangzhihao.rainbow.brackets"
            "com.junkfactory.tokyodark"
            "String Manipulation"
            "com.github.copilot"
            "org.intellij.scala"
            "org.mvnsearch.plugins.justPlugin"
          ])

          (inputs.nix-jetbrains-plugins.lib.buildIdeWithPlugins pkgs pkgs.rider [
            "com.junkfactory.tokyodark"
            "String Manipulation"
            "com.github.copilot"
          ])
        ];
      };
    };
}
