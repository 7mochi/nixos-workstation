{ inputs, ... }:

{
  imports = [
    inputs.treefmt-nix.flakeModule
    inputs.pedantix.flakeModules.default
  ];

  perSystem = _: {
    treefmt = {
      programs = {
        deadnix = {
          enable = true;
          no-lambda-pattern-names = true;
        };
        dos2unix.enable = true;
        fish_indent.enable = true;
        json-sort.enable = true;
        jsonfmt.enable = true;
        just.enable = true;
        kdlfmt.enable = true;
        keep-sorted.enable = true;
        mdformat.enable = true;
        nixfmt.enable = true;
        pedantix = {
          enable = true;
          excludes = [
            "flake.nix"
          ];
        };
        shellcheck.enable = true;
        shfmt.enable = true;
        statix.enable = true;
        taplo.enable = true;
        yamlfmt.enable = true;
      };
      projectRootFile = "flake.nix";
      settings = {
        formatter = {
          deadnix.priority = 1;
          nixfmt.priority = 3;
          pedantix.priority = 4;
          statix.priority = 2;
        };
        global.excludes = [
          ".envrc"
          "**/.envrc"
          ".sops.yaml"
          "secrets/*"
          "flake.lock"
          "result"
          "result-*"
          ".direnv/*"
          "*.age"
        ];
        on-unmatched = "info";
      };
    };
  };
}
