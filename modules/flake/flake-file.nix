{ config, inputs, ... }:

{
  flake-file = {
    description = "7mochi's Niri Noctalia setup";

    inputs = {
      agent-skills = {
        inputs.nixpkgs.follows = "nixpkgs";
        url = "github:Kyure-A/agent-skills-nix";
      };
      deslop-text = {
        flake = false;
        url = "github:adamdunkels/deslop-text";
      };
      determinate.url = "https://flakehub.com/f/DeterminateSystems/determinate/3";
      firefox-addons = {
        inputs.nixpkgs.follows = "nixpkgs";
        url = "gitlab:rycee/nur-expressions?dir=pkgs/firefox-addons";
      };
      flake-file.url = "github:denful/flake-file";
      flake-parts = {
        inputs.nixpkgs-lib.follows = "nixpkgs";
        url = "github:hercules-ci/flake-parts";
      };
      git-hooks = {
        inputs.nixpkgs.follows = "nixpkgs";
        url = "github:cachix/git-hooks.nix";
      };
      home-manager = {
        inputs.nixpkgs.follows = "nixpkgs";
        url = "github:nix-community/home-manager/master";
      };
      import-tree.url = "github:vic/import-tree";
      llm-agents.url = "github:numtide/llm-agents.nix";
      niri.url = "github:sodiboo/niri-flake";
      nix-cachyos-kernel.url = "github:xddxdd/nix-cachyos-kernel/release";
      nix-flatpak.url = "github:gmodena/nix-flatpak?ref=v0.7.0";
      nix-index-database = {
        inputs.nixpkgs.follows = "nixpkgs";
        url = "github:nix-community/nix-index-database";
      };
      nix-jetbrains-plugins = {
        inputs.nixpkgs.follows = "nixpkgs";
        url = "github:nix-community/nix-jetbrains-plugins";
      };
      nix-osu-stable = {
        inputs.nixpkgs.follows = "nixpkgs";
        url = "github:gaavin/nix-osu-stable";
      };
      nix-vscode-extensions = {
        inputs.nixpkgs.follows = "nixpkgs";
        url = "github:nix-community/nix-vscode-extensions";
      };
      nixpkgs.url = "https://channels.nixos.org/nixos-unstable/nixexprs.tar.zst";
      noctalia.url = "github:noctalia-dev/noctalia/cachix";
      pedantix = {
        inputs = {
          flake-parts.follows = "flake-parts";
          git-hooks-nix.follows = "git-hooks";
          nixpkgs.follows = "nixpkgs";
          treefmt-nix.follows = "treefmt-nix";
        };
        url = "github:Swarsel/pedantix";
      };
      pkgs-by-name-for-flake-parts.url = "github:drupol/pkgs-by-name-for-flake-parts";
      quarkus-skills = {
        flake = false;
        url = "github:quarkusio/skills";
      };
      qylock = {
        flake = false;
        url = "github:Darkkal44/qylock";
      };
      rea-skills = {
        flake = false;
        url = "https://registry.npmjs.org/rea-agents/-/rea-agents-6.8.0.tgz";
      };
      sops-nix = {
        inputs.nixpkgs.follows = "nixpkgs";
        url = "github:Mic92/sops-nix";
      };
      treefmt-nix = {
        inputs.nixpkgs.follows = "nixpkgs";
        url = "github:numtide/treefmt-nix";
      };
      zen-browser = {
        inputs.home-manager.follows = "home-manager";
        inputs.nixpkgs.follows = "nixpkgs";
        url = "github:0xc000022070/zen-browser-flake";
      };
      zword = {
        inputs.nixpkgs.follows = "nixpkgs";
        url = "github:sai2fast/zword";
      };
    };

    nixConfig = config.flake.lib.mkCacheSettings (builtins.attrValues config.caches);
  };
  imports = [
    inputs.flake-file.flakeModules.dendritic
  ];
}
