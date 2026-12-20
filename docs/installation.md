# Installation

These notes cover installing the workstation from scratch. The repo ships one
host: `workstation` (the main PC). A new machine follows the same steps with
its own hardware module.

## Hosts

Hosts live under `modules/hosts/`. `import-tree` imports every file under
`modules/`, and each host file declares its own `flake.nixosConfigurations.<name>`,
so there is no separate host registry. There is one host today; to add a new
machine:

- Create `modules/hosts/<name>.nix` by mirroring `workstation.nix`; set
  `networking.hostName` to the machine name.
- Create `modules/hosts/<name>/hardware.nix` by mirroring the workstation file.
  For a real PC, generate the base with `nixos-generate-config --root /mnt`
  and adapt the bootloader and file systems.
- No Justfile change needed: it defaults to `workstation` and can be overridden
  with `NIXOS_HOST=<name> just rebuild`; the Fish aliases pick up `$hostname`
  automatically.
- Generate a PQ age key (`age-keygen -pq -o machine-pq.key`), add the
  `age1pq1...` public key to `.sops.yaml`, and re-encrypt with the recovery key:
  `SOPS_AGE_KEY_FILE=/path/to/recovery-pq.key sops updatekeys secrets/secrets.yaml`.

## Fresh Install

Boot the NixOS installer, partition the disk, and format it. The workstation
uses systemd-boot UEFI with a FAT32 ESP, an ext4 root, and a swap partition. The
exact steps are in the README Fresh Install section.

Clone the repo into the mounted target and install:

```sh
sudo nixos-install --flake /mnt/path/to/Documents/nixos-workstation#workstation
```

If the disk was reformatted, update the root UUID in
`modules/hosts/workstation/hardware.nix` using `blkid`.

## Bootstrap From A Stock Install

If you installed stock NixOS instead of `nixos-install --flake`, enable
`nix-command`/`flakes` and install `git` before the first flake rebuild (niri
fetches its `smithay` dependency with `git`):

```nix
nix.settings.experimental-features = [ "nix-command" "flakes" ];
environment.systemPackages = with pkgs; [ git ];
```

```sh
sudo nixos-rebuild switch
sudo nixos-rebuild switch --flake path:$HOME/Documents/nixos-workstation#workstation
```

Restore the host SSH key and the sops PQ key first (see Post Install).

## Post Install

Clone the repo to the hardcoded location and restore the backed up state:

```sh
git clone https://github.com/7mochi/nixos-workstation.git ~/Documents/nixos-workstation

sudo cp -a <backup-dir>/ssh_host_ed25519_key* /etc/ssh/
sudo install -d -m 1700 -o root -g root /var/lib/sops-nix
sudo install -m 600 -o root -g root <backup-dir>/age_key /var/lib/sops-nix/age_key
sudo systemd-tmpfiles --create
```

Rebuild and verify:

```sh
cd ~/Documents/nixos-workstation
git pull origin main
just check
just rebuild

cat /run/secrets/opencode-api-key
```

For a brand new machine with no backup, generate a PQ age key, add the public
key to `.sops.yaml`, and re-encrypt with the recovery key.

## Notes

- Login works out of the box. `nanamochi` has a `hashedPassword` in
  `modules/nixos/base/users.nix` and `users.mutableUsers = false`.
- If `/var/lib/sops-nix/age_key` is lost, generate a new PQ key, add the public
  key to `.sops.yaml`, and re-encrypt with the recovery key. See the Secrets
  section of `docs/system.md`.
- Wallpapers: re-clone `https://github.com/dharmx/walls` to
  `~/Pictures/Wallpapers`.
- Zen Browser sessions are not part of this repo. Re-import the profile files
  if you need them.
