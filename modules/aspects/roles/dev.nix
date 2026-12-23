{den, ...}: {
  den.aspects.roles.dev = {
    includes = with den.aspects; [
      roles.default

      hardware.i2c

      virtualization.podman
      virtualization.docker
      virtualization.distrobox
      virtualization.containers

      applications.dev.adb
      applications.dev.utils

      applications.dev.editors.emacs
      applications.dev.editors.neovim

      applications.dev.shell.tmux
      applications.dev.shell.direnv

      applications.dev.git
      applications.dev.git.delta
      applications.dev.git.github
      applications.dev.git.jujutsu

      applications.dev.networking.utils
      applications.dev.networking.wireshark

      applications.dev.lang.c
      applications.dev.lang.go
      applications.dev.lang.rust
      applications.dev.lang.python
      applications.dev.lang.javascript

      applications.dev.documentation.man
      applications.dev.documentation.info
      applications.dev.documentation.tldr
      applications.dev.documentation.nixos
    ];
  };
}
