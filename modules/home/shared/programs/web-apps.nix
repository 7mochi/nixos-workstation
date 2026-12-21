_:

{
  flake.modules.homeManager.web-apps = {
    xdg.desktopEntries = {
      chatgpt = {
        categories = [
          "Network"
          "Office"
        ];
        comment = "Open ChatGPT as a web app";
        exec = "zen-beta --app=https://chatgpt.com";
        genericName = "AI assistant";
        icon = "zen-browser";
        name = "ChatGPT";
        terminal = false;
      };
      github = {
        categories = [
          "Development"
          "Network"
        ];
        comment = "Open GitHub as a web app";
        exec = "zen-beta --app=https://github.com";
        genericName = "Code hosting";
        icon = "zen-browser";
        name = "GitHub";
        terminal = false;
      };
      localhost-3000 = {
        categories = [
          "Development"
          "Network"
        ];
        comment = "Open localhost:3000 as a web app";
        exec = "zen-beta --app=http://localhost:3000";
        genericName = "Local web app";
        icon = "zen-browser";
        name = "Localhost 3000";
        terminal = false;
      };
      notion = {
        categories = [
          "Network"
          "Office"
        ];
        comment = "Open Notion as a web app";
        exec = "zen-beta --app=https://www.notion.so";
        genericName = "Workspace";
        icon = "zen-browser";
        name = "Notion";
        terminal = false;
      };
      reddit = {
        categories = [
          "Network"
        ];
        comment = "Open Reddit as a web app";
        exec = "zen-beta --app=https://www.reddit.com";
        genericName = "Social news";
        icon = "zen-browser";
        name = "Reddit";
        terminal = false;
      };
    };
  };
}
