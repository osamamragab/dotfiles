{den, ...}: {
  den.aspects.roles.virtualization = {
    includes = with den.aspects; [
      virtualization.podman
      virtualization.docker
      virtualization.distrobox
      virtualization.containers
    ];
  };
}
