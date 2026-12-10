{
  lib,
  den,
  ...
}: {
  den.aspects.disk.btrfs = {
    includes = [den.aspects.disk.disko];

    settings = {
      firmware = lib.mkOption {
        type = lib.types.enum ["efi" "bios"];
        default = "efi";
      };
      disks = lib.mkOption {
        type = lib.types.attrsOf (lib.types.submodule {
          options = {
            device = lib.mkOption {
              type = lib.types.str;
            };
            boot = lib.mkOption {
              type = lib.types.bool;
              default = false;
            };
            luks = lib.mkOption {
              type = lib.types.bool;
              default = false;
            };
            swapSize = lib.mkOption {
              type = lib.types.nullOr lib.types.str;
              default = null;
            };
            mountpoint = lib.mkOption {
              type = lib.types.nullOr lib.types.str;
              default = null;
            };
            mountOptions = lib.mkOption {
              type = lib.types.listOf lib.types.str;
              default = ["noatime" "discard=async" "compress=zstd"];
            };
            postMountHook = lib.mkOption {
              type = lib.types.nullOr lib.types.str;
              default = null;
            };
          };
        });
        default = {};
      };
    };

    nixos = {
      config,
      host,
      lib,
      ...
    }: let
      cfg = host.settings.disk.btrfs;
      disks = cfg.disks |> lib.mapAttrsToList (name: disk: disk // {inherit name;});
      bootDisk = disks |> lib.findFirst (disk: disk.boot) null;
      dataDisks = disks |> lib.filter (disk: !disk.boot);
      scrubMounts =
        (dataDisks |> lib.map (disk: disk.mountpoint))
        ++ lib.optional (bootDisk != null) "/";

      encrypted = disk: content:
        if disk.luks
        then {
          inherit content;
          type = "luks";
          name = "crypt${disk.name}";
          passwordFile = config.sops.secrets."luks_${disk.name}".path;
          settings = {
            allowDiscards = true;
            bypassWorkqueues = true;
            crypttabExtraOpts = ["keyfile-timeout=10"];
          };
        }
        else content;

      dataDisk = disk: {
        type = "disk";
        device = disk.device;
        content = {
          type = "gpt";
          partitions.${disk.name} = {
            label = disk.name;
            size = "100%";
            content = encrypted disk ({
                type = "btrfs";
                extraArgs = ["-f"];
                mountpoint = disk.mountpoint;
                mountOptions = disk.mountOptions;
              }
              // lib.optionalAttrs (disk.postMountHook != null) {
                postMountHook = disk.postMountHook;
              });
          };
        };
      };

      bootPartitions =
        if cfg.firmware == "efi"
        then {
          ESP = {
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
        }
        else {
          bios = {
            label = "bios";
            size = "1M";
            type = "EF02";
          };
          boot = {
            label = "boot";
            size = "1G";
            content = {
              type = "filesystem";
              format = "ext4";
              mountpoint = "/boot";
            };
          };
        };

      bootDiskConfig = disk: {
        type = "disk";
        device = disk.device;
        content = {
          type = "gpt";
          partitions =
            bootPartitions
            // {
              root = {
                label = "root";
                size = "100%";
                content = encrypted disk {
                  type = "btrfs";
                  extraArgs = ["-f"];
                  subvolumes =
                    {
                      "/root" = {
                        inherit (disk) mountOptions;
                        mountpoint = "/";
                      };
                      "/home" = {
                        inherit (disk) mountOptions;
                        mountpoint = "/home";
                      };
                      "/nix" = {
                        inherit (disk) mountOptions;
                        mountpoint = "/nix";
                      };
                      "/log" = {
                        inherit (disk) mountOptions;
                        mountpoint = "/var/log";
                      };
                    }
                    // lib.optionalAttrs (disk.swapSize != null) {
                      "/swap" = {
                        mountpoint = "/var/swap";
                        mountOptions = ["noatime" "nodatacow" "compress=no"];
                        swap.swapfile.size = disk.swapSize;
                      };
                    };
                };
              };
            };
        };
      };
    in {
      assertions = [
        {
          assertion = lib.count (disk: disk.boot) disks == 1;
          message = "disk.btrfs: exactly one disk sets boot = true";
        }
        {
          assertion = lib.all (disk: disk.boot || disk.mountpoint != null) disks;
          message = "disk.btrfs: a disk that is not the boot disk needs a mountpoint";
        }
        {
          assertion = lib.all (disk: !disk.boot || disk.mountpoint == null) disks;
          message = "disk.btrfs: the boot disk mounts its own subvolumes and takes no mountpoint";
        }
        {
          assertion = lib.all (disk: disk.boot || disk.swapSize == null) disks;
          message = "disk.btrfs: swapSize only applies to the boot disk";
        }
      ];

      boot = {
        supportedFilesystems.btrfs = true;

        # systemd-boot cannot boot bios, so my boi grub jumps in.
        loader = lib.mkIf (cfg.firmware == "bios" && bootDisk != null) {
          systemd-boot.enable = lib.mkForce false;
          grub = {
            enable = true;
            efiSupport = false;
            device = bootDisk.device;
          };
        };
      };

      sops.secrets =
        cfg.disks
        |> lib.filterAttrs (_: disk: disk.luks)
        |> lib.mapAttrs' (
          name: _:
            lib.nameValuePair "luks_${name}" {
              key = "luks/${name}";
            }
        );

      disko.devices.disk =
        (dataDisks
          |> lib.map (disk: lib.nameValuePair disk.name (dataDisk disk))
          |> lib.listToAttrs)
        // lib.optionalAttrs (bootDisk != null) {
          ${bootDisk.name} = bootDiskConfig bootDisk;
        };

      fileSystems = lib.mkIf (bootDisk != null) (
        {"/var/log".neededForBoot = true;}
        // lib.optionalAttrs (bootDisk.swapSize != null) {
          "/var/swap".neededForBoot = true;
        }
      );

      services.btrfs.autoScrub = {
        enable = true;
        interval = "weekly";
        fileSystems = scrubMounts;
      };
    };
  };
}
