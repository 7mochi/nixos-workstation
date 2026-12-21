{ inputs, ... }:

{
  flake.modules.nixos.kernel =
    { pkgs, ... }:

    {
      boot = {
        kernelPackages = pkgs.cachyosKernels.linuxPackages-cachyos-bore;
      };
      nixpkgs.overlays = [
        inputs.nix-cachyos-kernel.overlays.pinned
      ];
    };
}
