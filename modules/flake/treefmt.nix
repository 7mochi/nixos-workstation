{ inputs, ... }:

{
  imports = [ inputs.treefmt-nix.flakeModule ];

  perSystem = _: {
    treefmt = {
      projectRootFile = "flake.nix";

      programs = {
        nixfmt.enable = true;
        deadnix = {
          enable = true;
          no-lambda-pattern-names = true;
        };
        statix.enable = true;
        fish_indent.enable = true;
        kdlfmt.enable = true;
      };

      settings = {
        formatter = {
          deadnix.priority = 1;
          nixfmt.priority = 3;
          statix.priority = 2;
        };
        global.excludes = [
          ".envrc"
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
