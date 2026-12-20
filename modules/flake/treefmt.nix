{ inputs, ... }:

{
  imports = [ inputs.treefmt-nix.flakeModule ];

  perSystem = _: {
    treefmt = {
      projectRootFile = "flake.nix";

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
        nixfmt.enable = true;
        shellcheck.enable = true;
        shfmt.enable = true;
        statix.enable = true;
        taplo.enable = true;
        yamlfmt.enable = true;
      };

      settings = {
        formatter = {
          deadnix.priority = 1;
          nixfmt.priority = 3;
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
