_:

{
  flake.modules.nixos.vm = {
    virtualisation.vmVariant = {
      virtualisation = {
        cores = 4;
        diskSize = 40960;
        graphics = true;
        memorySize = 8192;
      };
    };
  };
}
