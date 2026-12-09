{
  lib,
  den,
  ...
}: {
  den.aspects.disk.btrfs = {
    includes = [den.aspects.disk.disko];

    settings = {
      device = lib.mkOption {
        type = lib.types.str;
        description = "Disk device path for the main btrfs disk";
      };
      swapSize = lib.mkOption {
        type = lib.types.str;
        default = "8G";
        description = "Swapfile size";
      };
    };

    nixos = {host, ...}: let
      cfg = host.settings.disk.btrfs;
    in {
      boot.supportedFilesystems.btrfs = true;

      services.btrfs.autoScrub = {
        enable = true;
        interval = "weekly";
        fileSystems = ["/"];
      };

      fileSystems = {
        "/var/log".neededForBoot = true;
        "/var/swap".neededForBoot = true;
      };

      disko.devices.disk.main = {
        type = "disk";
        device = cfg.device;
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
                    swap.swapfile.size = cfg.swapSize;
                  };
                };
              };
            };
          };
        };
      };
    };
  };
}
