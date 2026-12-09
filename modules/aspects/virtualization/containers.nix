{den, ...}: {
  den.aspects.virtualization.containers = {
    nixos = {
      pkgs,
      lib,
      host,
      ...
    }: {
      environment.systemPackages = [
        pkgs.dive
        pkgs.skopeo
        pkgs.buildah
      ];

      virtualisation = {
        oci-containers.backend = "podman";
        containers = {
          enable = true;
          storage.settings.storage =
            if (host.hasAspect den.aspects.disk.btrfs) || (host.hasAspect den.aspects.disk.btrfs-luks)
            then {driver = "btrfs";}
            else {
              driver = "overlay";
              options.overlay.mountopt = "nodev,metacopy=on";
              options.mount_program = lib.getExe pkgs.fuse-overlayfs;
            };
        };
      };
    };
  };
}
