{den, ...}: {
  den.aspects.roles.default = {
    includes = with den.aspects; [
      core.nix
      core.boot
      core.sops
      core.keyd
      core.users
      core.utils
      core.locale
      core.security
      core.accounts

      hardware.firmware
      hardware.performance

      disk.utils

      network.networking
      network.manager
      network.ssh
      network.avahi
      network.tailscale
      network.syncthing
      network.utils

      applications.shell.aliases
      applications.shell.bash
      applications.shell.zsh
      applications.shell.bin
      applications.shell.bat
      applications.shell.top
      applications.shell.btop
      applications.shell.less
      applications.shell.readline
      applications.shell.parallel
      applications.shell.fastfetch
      applications.shell.search
      applications.shell.utils

      applications.security.gpg
      applications.security.password-store
      applications.security.utils

      applications.dev.git
      applications.dev.editors.vis

      applications.dev.documentation.man
      applications.dev.documentation.info
    ];
  };
}
