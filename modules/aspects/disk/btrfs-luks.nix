{lib, den, ...}: {
  den.aspects.disk.btrfs-luks = {
    includes = [den.aspects.disk.disko];

    settings = {
      device = lib.mkOption {
        type = lib.types.str;
        description = "Disk device path for the main encrypted btrfs disk";
      };
      swapSize = lib.mkOption {
        type = lib.types.str;
        default = "8G";
        description = "Swapfile size";
      };
    };

    nixos = {
      host,
      config,
      ...
    }: let
      cfg = host.settings.disk.btrfs-luks;
    in {
      boot.supportedFilesystems.btrfs = true;

      disko.devices.disk.main = {
        type = "disk";
        device = cfg.device;
        content = {
          type = "gpt";
          partitions = {
            boot = {
              label = "boot";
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
                type = "luks";
                name = "cryptroot";
                passwordFile = config.sops.secrets."luks_root".path;
                settings = {
                  allowDiscards = true;
                  bypassWorkqueues = true;
                  crypttabExtraOpts = ["keyfile-timeout=10"];
                };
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
                      swap.swapfile.size = cfg.swapSize;
                    };
                  };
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

      services.btrfs.autoScrub = {
        enable = true;
        interval = "weekly";
        fileSystems = ["/"];
      };
    };
  };
}
