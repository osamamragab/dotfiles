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
        kanshi = {
          outputs."LVDS-1".mode = "1366x768";
          profiles.default."LVDS-1" = "enable";
        };
      };
    };
  };

  den.aspects.boraiy = {
    includes = with den.aspects; [
      roles.laptop
      roles.desktop
      disk.btrfs
      hardware.zram
      hardware.cpu.intel
      hardware.gpu.intel
    ];

    nixos = {
      pkgs,
      config,
      ...
    }: {
      services.openssh.openFirewall = true;
      boot.initrd.availableKernelModules = [
        "xhci_pci"
        "ehci_pci"
        "ahci"
        "usb_storage"
        "sd_mod"
        "rtsx_usb_sdmmc"
      ];
    };

    homeManager = {
      programs.noctalia.settings.idle.behavior.suspend.enabled = false;
    };
  };
}
