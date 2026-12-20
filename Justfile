set shell := ["bash", "-eu", "-o", "pipefail", "-c"]

flake := "path:$HOME/Documents/nixos-workstation"
host := env_var_or_default("NIXOS_HOST", "workstation")

default:
    @just --list

fmt:
    nix fmt

pre:
    nix run .#write-flake
    git add flake.nix flake.lock
    # new files are invisible to the flake until git tracks them
    git add -N modules pkgs

check:
    nix flake check --no-build {{ flake }}

hooks:
    nix develop -c pre-commit run --all-files

dry-build:
    nix build {{ flake }}#nixosConfigurations.{{ host }}.config.system.build.toplevel --dry-run

test:
    nh os test {{ flake }}#{{ host }}

rebuild: pre
    nh os switch {{ flake }}#{{ host }}

boot: pre
    nh os boot {{ flake }}#{{ host }}

update: pre
    nix flake update --flake {{ flake }}
    nh os switch {{ flake }}#{{ host }}

update-pkgs:
    nix run {{ flake }}#update-pkgs

diff:
    nix build {{ flake }}#nixosConfigurations.{{ host }}.config.system.build.toplevel
    nvd diff /run/current-system result

doctor: check dry-build
    nix eval --raw {{ flake }}#nixosConfigurations.{{ host }}.config.home-manager.users.nanamochi.programs.fish.enable

outputs:
    niri msg outputs

windows:
    niri msg windows

clean:
    nh clean all

sops-edit file:
    sops secrets/{{ file }}

sops-rekey:
    find secrets -name '*.yaml' -exec sops updatekeys {} \;
