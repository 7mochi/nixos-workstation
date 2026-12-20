{ inputs, ... }:

{
  flake.modules.homeManager.jetbrains =
    { pkgs, ... }:

    {
      home = {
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

        file = {
          ".jdks/jdk25" = {
            source = "${pkgs.jdk25.home}";
            recursive = true;
          };

          ".jdks/jdk8" = {
            source = "${pkgs.jdk8.home}";
            recursive = true;
          };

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
        };
      };
    };
}
