{den, ...}: {
  den.hosts.xlab = {
    class = "nixos";
    system = "x86_64-linux";
    users.osama.identity = {
      name = "Osama Ragab";
      gpgKey = "4F5D73863FBDBED9";
      sshKey = "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAILIgsbWIOfq9autOqHLrP8PCoTrAOG50BPDSbWjoCQzC";
      accounts = {
        main = {
          primary = true;
          address = "theosamaragab@gmail.com";
          flavor = "gmail.com";
        };
        alt = {
          address = "iosamaify@gmail.com";
          flavor = "gmail.com";
        };
        disroot = {
          address = "osamaragab@disroot.org";
        };
        uni = {
          address = "osamamuhammad@std.mans.edu.eg";
          flavor = "gmail.com";
        };
      };
    };
    settings = {
      disk.btrfs = {
        firmware = "efi";
        disks.root = {
          boot = true;
          luks = true;
          device = "/dev/disk/by-id/nvme-KXG50ZNV512G_TOSHIBA_Z8DF717FF6GS";
          swapSize = "18G";
        };
      };
      desktop = {
        keyboard.layout = "us,ara";
        monitors = {
          outputs = {
            "eDP-1" = {
              mode = "1920x1080";
              scale = 1.25;
            };
            "HDMI-A-1" = {
              mode = "1920x1200";
              position = "eDP-1";
            };
            "DP-2" = {
              mode = "1680x1050";
              position = "HDMI-A-1";
            };
          };
          profiles = {
            laptop."eDP-1" = "enable";
            monitor = {
              "eDP-1" = "disable";
              "HDMI-A-1" = "enable";
            };
            monitor-laptop = {
              "eDP-1" = "enable";
              "HDMI-A-1" = "enable";
            };
            dock = {
              "eDP-1" = "disable";
              "HDMI-A-1" = "enable";
              "DP-2" = "enable";
            };
            dock-laptop = {
              "eDP-1" = "enable";
              "HDMI-A-1" = "enable";
              "DP-2" = "enable";
            };
          };
        };
      };
    };
  };

  den.aspects.xlab = {
    includes = with den.aspects; [
      roles.dev
      roles.desktop
      roles.workstation

      network.wireless

      hardware.bluetooth
      hardware.power
      hardware.zswap
      hardware.cpu.intel
      hardware.gpu.intel
      hardware.gpu.amd

      disk.btrfs
    ];

    nixos = {pkgs, ...}: {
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
    };
  };
}
