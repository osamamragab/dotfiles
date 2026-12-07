{den, ...}: {
  den.hosts.homie = {
    class = "nixos";
    system = "x86_64-linux";
    users.x = {};
  };

  den.aspects.homie = {
    includes = with den.aspects; [
      shell
      tools
      virtualisation
    ];

    nixos = {
      pkgs,
      lib,
      config,
      ...
    }: {
      services.openssh.openFirewall = true;
      services.tailscale.useRoutingFeatures = "server";
      services.logind.settings.Login.HandlePowerKey = "lock";

      boot = {
        kernelModules = ["kvm-intel"];
        initrd.availableKernelModules = [
          "ehci_pci"
          "ahci"
          "usbhid"
          "usb_storage"
          "sd_mod"
        ];
      };

      hardware.cpu.intel.updateMicrocode = config.hardware.enableRedistributableFirmware;

      sops.secrets.services_tor_bridges = {
        key = "services/tor/bridges";
        mode = "0400";
        owner = config.users.users.tor.name;
        group = config.users.users.tor.group;
        restartUnits = [config.systemd.services.tor.name];
      };
      services.tor = {
        enable = true;
        enableGeoIP = false;
        openFirewall = false;
        torsocks.enable = true;
        client = {
          enable = true;
          socksListenAddress = {
            IsolateDestAddr = true;
            addr = "0.0.0.0";
            port = 9050;
          };
        };
        settings = {
          ClientTransportPlugin = "obfs4 exec ${lib.getExe' pkgs.obfs4 "lyrebird"}";
          "%include" = [config.sops.secrets.services_tor_bridges.path];
        };
      };
      systemd.services.tor.serviceConfig.BindReadOnlyPaths = config.services.tor.settings."%include";

      services.immich = {
        enable = true;
        port = 2283;
        host = "0.0.0.0";
        openFirewall = false;
        mediaLocation = "/srv/immich";
        database.enable = true;
        redis.enable = true;
        machine-learning.enable = true;
      };

      services.jellyfin = {
        enable = true;
        openFirewall = false;
        dataDir = "/srv/jellyfin";
        cacheDir = "/srv/jellyfin/cache";
        hardwareAcceleration = {
          enable = true;
          device = "/dev/dri/renderD128";
        };
      };

      sops.secrets.services_paperless_admin_password = {
        key = "services/paperless/admin_password";
        mode = "0400";
        owner = config.users.users.paperless.name;
        group = config.users.users.paperless.group;
      };
      services.paperless = {
        enable = true;
        passwordFile = config.sops.secrets.services_paperless_admin_password.path;
        dataDir = "/srv/paperless";
        mediaDir = "/srv/paperless/media";
        consumptionDir = "/srv/paperless/consume";
        address = "0.0.0.0";
        port = 28981;
        settings = {
          PAPERLESS_OCR_LANGUAGE = "eng";
          # PAPERLESS_URL = "http://paperless.tailnet-name.ts.net";
        };
      };

      systemd.tmpfiles.rules = [
        "d /srv/immich 0755 immich immich -"
        "d /srv/jellyfin 0755 jellyfin jellyfin -"
        "d /srv/paperless 0755 paperless paperless -"
        "d /srv/paperless/media 0755 paperless paperless -"
        "d /srv/paperless/consume 0755 paperless paperless -"
      ];

      users.users.immich.extraGroups = ["video" "render"];
      users.users.jellyfin.extraGroups = ["video" "render"];

      disko.devices.disk = {
        main = {
          type = "disk";
          device = "/dev/disk/by-id/ata-WDC_WD3200AAJS-22L7A0_WD-WMAV2W663499";
          content = {
            type = "gpt";
            partitions = {
              ESP = {
                label = "boot";
                name = "ESP";
                size = "1G";
                type = "EF00";
                content = {
                  type = "filesystem";
                  format = "vfat";
                  mountpoint = "/boot";
                  mountOptions = ["defaults" "umask=0077"];
                };
              };
              root = {
                label = "root";
                size = "100%";
                content = {
                  type = "btrfs";
                  extraArgs = ["-f"];
                  subvolumes = {
                    "/root" = {
                      mountpoint = "/";
                      mountOptions = ["noatime" "compress=zstd"];
                    };
                    "/home" = {
                      mountpoint = "/home";
                      mountOptions = ["noatime" "compress=zstd"];
                    };
                    "/nix" = {
                      mountpoint = "/nix";
                      mountOptions = ["noatime" "compress=zstd"];
                    };
                    "/log" = {
                      mountpoint = "/var/log";
                      mountOptions = ["noatime" "compress=zstd"];
                    };
                    "/swap" = {
                      mountpoint = "/var/swap";
                      mountOptions = ["noatime" "nodatacow" "compress=no"];
                      swap.swapfile.size = "8G";
                    };
                  };
                };
              };
            };
          };
        };
        media = {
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

      fileSystems = {
        "/var/log".neededForBoot = true;
        "/var/swap".neededForBoot = true;
      };

      zramSwap = {
        enable = true;
        algorithm = "zstd";
        priority = 5;
        memoryPercent = 30;
      };

      services.btrfs.autoScrub = {
        enable = true;
        interval = "weekly";
        fileSystems = ["/"];
      };
    };
  };
}
