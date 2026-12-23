{den, ...}: {
  den.aspects.roles.live = {
    includes = with den.aspects; [
      roles.default

      network.wireless

      hardware.bluetooth
      hardware.power
      hardware.zram

      applications.dev.git
      applications.dev.shell.tmux
      applications.dev.shell.direnv
      applications.dev.editors.emacs
      applications.dev.editors.vis
      applications.dev.networking.utils
      applications.dev.networking.wireshark
    ];

    excludes = with den.aspects; [
      core.sops
      core.users.password
      network.tailscale
      services.miniflux.fever-authinfo
    ];

    nixos = {
      pkgs,
      lib,
      ...
    }: {
      users.mutableUsers = lib.mkForce true;
      hardware.enableAllHardware = lib.mkForce true;
      networking.firewall.enable = lib.mkForce false;

      environment.systemPackages = [
        pkgs.nixos-install-tools
        pkgs.disko

        pkgs.stress-ng
        pkgs.efibootmgr
        pkgs.efivar
        pkgs.grub2
        pkgs.sbctl
        pkgs.os-prober

        pkgs.btrfs-progs
        pkgs.xfsprogs
        pkgs.e2fsprogs
        pkgs.dosfstools
        pkgs.exfatprogs
        pkgs.ntfs3g
        pkgs.f2fs-tools
        pkgs.gptfdisk
        pkgs.nvme-cli
        pkgs.lvm2
        pkgs.mdadm
        pkgs.hdparm
        pkgs.cryptsetup
      ];
    };
  };
}
