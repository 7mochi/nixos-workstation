{ inputs, ... }:

{
  flake.modules.homeManager.commandcode =
    { config, pkgs, ... }:

    let
      zword = inputs.zword.packages.${pkgs.stdenv.hostPlatform.system}.zword;
    in
    {
      home.file.".commandcode/mcp.json" = {
        force = true;
        text = ''
          {
            "mcpServers": {
              "rea": {
                "transport": "stdio",
                "enabled": true,
                "command": "npx",
                "args": ["-y", "rea-agents@6.8.0", "mcp"]
              },
              "zword": {
                "transport": "stdio",
                "enabled": true,
                "command": "${zword}/bin/zword-mcp",
                "args": [
                  "--store",
                  "${config.home.homeDirectory}/zword/store",
                  "--import-root",
                  "${config.home.homeDirectory}/zword/samples",
                  "--tools",
                  "compact"
                ]
              }
            }
          }
        '';
      };
    };
}
