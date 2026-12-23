{den, ...}: {
  den.hosts.boraiy = {
    class = "nixos";
    system = "x86_64-linux";
    users.x = {};
    settings = {
      disk.btrfs = {
        firmware = "efi";
        disks.root = {
          boot = true;
          device = "/dev/disk/by-id/ata-WDC_WD5000LPLX-08ZNTT0_WD-WX61A79EKRZR";
          swapSize = "8G";
        };
      };
      desktop = {
        keyboard.layout = "us,ara";
        monitors = {
          outputs."LVDS-1".mode = "1366x768";
          profiles.default."LVDS-1" = "enable";
        };
      };
    };
  };

  den.aspects.boraiy = {
    includes = with den.aspects; [
      roles.desktop

      network.wireless

      hardware.bluetooth
      hardware.power
      hardware.zram
      hardware.cpu.intel
      hardware.gpu.intel

      disk.btrfs
    ];

    nixos = {
      services.openssh.openFirewall = true;
      boot = {
        kernelParams = ["mitigations=off"];
        initrd.availableKernelModules = [
          "xhci_pci"
          "ehci_pci"
          "ahci"
          "usb_storage"
          "sd_mod"
          "rtsx_usb_sdmmc"
        ];
      };
    };
  };
}
