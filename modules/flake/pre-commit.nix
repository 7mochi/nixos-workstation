{ inputs, ... }:

{
  imports = [ inputs.git-hooks.flakeModule ];

  perSystem =
    {
      lib,
      pkgs,
      system,
      ...
    }:
    {
      pre-commit.settings.hooks = {
        treefmt.enable = true;
        markdownlint = {
          enable = true;
          settings.configuration.MD013 = false;
        };
        check-added-large-files = {
          enable = true;
          excludes = [
            "\\.png"
            "\\.jpg"
          ];
        };
        check-case-conflicts.enable = true;
        check-executables-have-shebangs.enable = true;
        check-json.enable = true;
        check-merge-conflicts.enable = true;
        check-shebang-scripts-are-executable.enable = true;
        check-symlinks.enable = true;
        check-toml.enable = true;
        check-yaml.enable = true;
        commitizen.enable = true;
        detect-private-keys.enable = true;
        end-of-file-fixer = {
          enable = true;
          excludes = [
            "^secrets/"
            "flake\\.lock$"
          ];
        };
        eval-hosts = {
          enable = true;
          entry = lib.getExe (
            pkgs.writeShellApplication {
              name = "hook-eval-hosts";
              text = ''
                command -v nix >/dev/null || exit 0
                nix eval --json .#nixosConfigurations \
                  --apply 'builtins.mapAttrs (_: c: c.config.system.build.toplevel.drvPath)' >/dev/null
              '';
            }
          );
          files = "\\.(nix|lock)$";
          name = "eval-hosts";
          pass_filenames = false;
          stages = [ "pre-push" ];
        };
        flake-file = {
          enable = true;
          entry = lib.getExe (
            pkgs.writeShellApplication {
              name = "hook-check-flake-file";
              text = ''
                command -v nix >/dev/null || exit 0
                if ! nix build --no-link --quiet ".#checks.${system}.check-flake-file"; then
                  echo "flake.nix is out of date; run: nix run .#write-flake" >&2
                  exit 1
                fi
              '';
            }
          );
          files = "\\.nix$";
          name = "flake-file";
          pass_filenames = false;
        };
        forbid-new-submodules.enable = true;
        nixf-diagnose.enable = true;
        pre-commit-hook-ensure-sops = {
          enable = true;
          files = "^secrets/.*\\.yaml$";
        };
        ripsecrets = {
          enable = true;
          excludes = [
            "\\.pub$"
            "^secrets/.*"
          ];
        };
        trim-trailing-whitespace = {
          enable = true;
          excludes = [
            "^secrets/"
            "flake\\.lock$"
          ];
        };
      };
    };
}
