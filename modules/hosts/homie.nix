{den, ...}: {
  den.hosts.homie = {
    class = "nixos";
    system = "x86_64-linux";
    users.x = {};
    settings.disk.btrfs = {
      device = "/dev/disk/by-id/ata-WDC_WD3200AAJS-22L7A0_WD-WMAV2W663499";
      swapSize = "8G";
    };
  };

  den.aspects.homie = {
    includes = with den.aspects; [
      roles.server
      hardware.cpu.intel
      hardware.gpu.intel
      hardware.bluetooth
      hardware.audio
      hardware.zram
      disk.btrfs
      services.tor
      services.immich
      services.jellyfin
      services.paperless
    ];

    nixos = {
      pkgs,
      lib,
      config,
      ...
    }: {
      services.tailscale.useRoutingFeatures = "server";

      boot.initrd.availableKernelModules = [
        "ehci_pci"
        "ahci"
        "usbhid"
        "usb_storage"
        "sd_mod"
      ];

      disko.devices.disk.media = {
        type = "disk";
        device = "/dev/disk/by-id/ata-ST500VM000-1SD101_ZC614KPF";
        content = {
          type = "gpt";
          partitions = {
            root = {
              label = "media";
              size = "100%";
              content = {
                type = "btrfs";
                extraArgs = ["-f"];
                mountpoint = "/media";
                mountOptions = ["noatime" "compress=zstd"];
                postMountHook = "chown root:wheel /media && chmod 0770 /media";
              };
            };
          };
        };
      };
    };
  };
}
