{den, ...}: {
  den.aspects.roles.server = {
    includes = with den.aspects; [
      roles.default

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
