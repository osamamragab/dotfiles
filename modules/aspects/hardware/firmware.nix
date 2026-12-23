{
  den.aspects.hardware.firmware = {
    nixos = {modulesPath, ...}: {
      imports = [
        (modulesPath + "/installer/scan/not-detected.nix")
      ];

      hardware = {
        enableAllFirmware = true;
        enableRedistributableFirmware = true;
      };

      services.fwupd.enable = true;
    };
  };
}
