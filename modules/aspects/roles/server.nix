{den, ...}: {
  den.aspects.roles.server = {
    includes = with den.aspects; [
      roles.default

      hardware.performance

      applications.security.gpg
      applications.security.password-store
      applications.security.utils

      applications.dev.shell.tmux

      virtualization.containers
      virtualization.docker
      virtualization.podman
    ];

    nixos = {
      services.openssh.openFirewall = true;
      services.logind.settings.Login.HandlePowerKey = "lock";
    };
  };
}
