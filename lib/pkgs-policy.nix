{ lib }:

let
  system = [
    "cloudflare-warp"
    "intellij-idea"
    "intellij-idea-with-plugins"
    "obsidian"
    "rider"
    "rider-with-plugins"
    "steam"
    "steam-run"
    "steam-unwrapped"
    "vscode"
    "unrar"
    "vmware-workstation"
    "wootility"
  ];

  insecure = [
    "rider"
    "rider-with-plugins"
  ];

  perSystem = [
    "hdsentinel"
    "retrogecko"
    "power-bomberman"
  ];
in
{
  inherit system insecure perSystem;

  predicate = names: pkg: builtins.elem (lib.getName pkg) names;
}
