{den, ...}: {
  den.hosts.homie = {
    class = "nixos";
    system = "x86_64-linux";
    users.x = {};
    settings.disk.btrfs = {
      firmware = "efi";
      disks = {
        root = {
          boot = true;
          device = "/dev/disk/by-id/ata-WDC_WD3200AAJS-22L7A0_WD-WMAV2W663499";
          swapSize = "8G";
        };
        media = {
          device = "/dev/disk/by-id/ata-ST500VM000-1SD101_ZC614KPF";
          mountpoint = "/media";
          postMountHook = "chown root:root /media && chmod 0755 /media";
        };
      };
    };
  };

  den.aspects.homie = {
    includes = with den.aspects; [
      roles.server
      disk.btrfs
      hardware.zram
      hardware.audio
      hardware.cpu.intel
      hardware.gpu.intel
      hardware.bluetooth
      services.tor
      services.glance
      services.shiori
      services.immich
      services.jellyfin
      services.miniflux
      services.copyparty
      services.paperless
    ];

    nixos = {
      lib,
      host,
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

      users.groups.media.members = host.users |> lib.mapAttrsToList (_: u: u.userName);

      systemd.tmpfiles.settings = {
        "05-media-drive" = {
          "/media".d = {
            mode = "0755";
            user = "root";
            group = config.users.groups.media.name;
          };
        };
      };
    };
  };
}
