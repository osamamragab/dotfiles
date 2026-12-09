{den, ...}: {
  den.hosts.xlab = {
    class = "nixos";
    system = "x86_64-linux";
    users.osama.identity = {
      name = "Osama Ragab";
      email = "theosamaragab@gmail.com";
      gpgKey = "4F5D73863FBDBED9";
      sshKey = "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAILIgsbWIOfq9autOqHLrP8PCoTrAOG50BPDSbWjoCQzC";
    };
    settings = {
      desktop.keyboard.layout = "us,ara";
      disk.btrfs-luks = {
        device = "/dev/disk/by-id/nvme-KXG50ZNV512G_TOSHIBA_Z8DF717FF6GS";
        swapSize = "18G";
      };
    };
  };

  den.aspects.xlab = {
    includes = with den.aspects; [
      roles.dev
      roles.laptop
      roles.desktop
      roles.workstation
      hardware.zswap
      hardware.cpu.intel
      hardware.gpu.intel
      hardware.gpu.amd
      disk.btrfs-luks
    ];

    nixos = {
      pkgs,
      lib,
      config,
      ...
    }: {
      boot = {
        kernelPackages = pkgs.linuxPackages_zen;
        initrd.availableKernelModules = [
          "xhci_pci"
          "nvme"
          "usb_storage"
          "usbhid"
          "sd_mod"
        ];
      };

      sops.secrets."luks_root".key = "luks/root";
    };
  };
}
