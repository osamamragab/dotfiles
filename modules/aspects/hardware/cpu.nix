{
  den.aspects.hardware.cpu.intel = {
    nixos = {
      boot.kernelModules = ["kvm-intel"];
      hardware.cpu.intel.updateMicrocode = true;
      services.thermald.enable = true;
    };
  };
}
