{den, ...}: {
  den.aspects.roles.workstation = {
    includes = with den.aspects; [
      roles.default
      roles.desktop

      hardware.performance

      applications.security.gpg
      applications.security.utils
      applications.security.password-store

      applications.media.cad
      applications.media.lmms
      applications.media.printing
      applications.media.obs-studio

      applications.connectivity.rustdesk

      virtualization.podman
      virtualization.docker
      virtualization.distrobox
      virtualization.containers
    ];
  };
}
