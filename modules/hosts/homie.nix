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
          postMountHook = "chown root:media /media && chmod 2770 /media";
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
      services.immich
      services.jellyfin
      services.karakeep
      services.copyparty
      services.paperless
    ];

    nixos = {
      lib,
      config,
      host,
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

      systemd.tmpfiles.rules = ["d /media 2770 root media -"];
      users.groups.media.members =
        (host.users |> lib.mapAttrsToList (_: u: u.userName))
        ++ lib.optional (host.hasAspect den.aspects.services.copyparty) config.users.users.copyparty.name;
    };
  };
}
