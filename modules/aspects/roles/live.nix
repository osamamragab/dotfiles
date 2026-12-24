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
    ];

    nixos = {
      pkgs,
      lib,
      ...
    }: {
      hardware = {
        enableAllHardware = lib.mkForce true;
        enableAllFirmware = lib.mkForce true;
        enableRedistributableFirmware = lib.mkForce true;
      };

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
