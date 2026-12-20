{ lib, ... }:

{
  flake.modules.nixos.hardware =
    { modulesPath, config, ... }:

    {
      imports = [
        (modulesPath + "/installer/scan/not-detected.nix")
      ];

      boot = {
        initrd = {
          availableKernelModules = [
            "xhci_pci"
            "ahci"
            "nvme"
            "usb_storage"
            "usbhid"
            "sd_mod"
          ];
          kernelModules = [ ];
        };

        kernelModules = [
          "kvm-intel"
          "ntsync"
        ];
        # AMDGPU's default GTT size is half of RAM (8 GB on 16 GB). PengVIn
        # fails with "Not enough memory for command submission" below 14 GB.
        # mitigations=off disables CPU vulnerability mitigations to speed up
        # this CPU-bound game.
        kernelParams = [
          "amdgpu.gttsize=14336"
          "mitigations=off"
        ];
        extraModulePackages = [ ];

        loader = {
          systemd-boot.enable = true;
          efi.canTouchEfiVariables = true;
        };
      };

      fileSystems = {
        "/" = {
          device = "/dev/disk/by-uuid/bbc8abe1-1d3c-432f-99d4-34c03b505dfe";
          fsType = "ext4";
          options = [ "noatime" ];
        };

        "/boot" = {
          device = "/dev/disk/by-uuid/6861-C6F0";
          fsType = "vfat";
          options = [
            "fmask=0077"
            "dmask=0077"
          ];
        };

        "/media/ssd" = {
          device = "/dev/disk/by-uuid/e85bdfb5-4835-4a02-a2e6-cc58b2b123e8";
          fsType = "btrfs";
          options = [
            "compress=zstd"
            "noatime"
          ];
        };

        "/media/hdd" = {
          device = "/dev/disk/by-uuid/7ca58179-89f1-4d63-977d-cd5c2e8a9950";
          fsType = "btrfs";
          options = [
            "compress=zstd"
            "noatime"
          ];
        };
      };

      swapDevices = [
        {
          device = "/dev/disk/by-uuid/2072261e-d588-4fc6-8d89-8cf8cbfbf395";
        }
      ];

      hardware = {
        enableRedistributableFirmware = lib.mkDefault true;
        amdgpu.initrd.enable = true;
        cpu.intel.updateMicrocode = lib.mkDefault config.hardware.enableRedistributableFirmware;
        opentabletdriver.enable = true;
        wooting.enable = true;
      };
    };
}
