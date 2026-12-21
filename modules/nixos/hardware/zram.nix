_:

{
  flake.modules.nixos.zram = {
    boot.kernel.sysctl = {
      "vm.page-cluster" = 0;
      "vm.swappiness" = 180;
    };

    zramSwap = {
      algorithm = "zstd";
      enable = true;
      memoryPercent = 50;
    };
  };
}
