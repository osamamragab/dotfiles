{den, ...}: {
  den.aspects.hardware.performance = {
    nixos = {
      lib,
      host,
      ...
    }: {
      powerManagement = {
        enable = true;
        cpuFreqGovernor = lib.mkDefault "powersave";
      };

      services.irqbalance.enable = true;

      services.udev = {
        enable = true;
        extraRules = ''
          ACTION=="add|change", KERNEL=="sd[a-z]*", ENV{DEVTYPE}=="disk", ATTR{queue/rotational}=="1", ATTR{queue/scheduler}="bfq"
          ACTION=="add|change", KERNEL=="sd[a-z]*|mmcblk[0-9]*", ENV{DEVTYPE}=="disk", ATTR{queue/rotational}=="0", ATTR{queue/scheduler}="mq-deadline"
          ACTION=="add|change", KERNEL=="nvme[0-9]*", ENV{DEVTYPE}=="disk", ATTR{queue/scheduler}="none"
        '';
      };

      boot = {
        kernelParams = [
          #"mitigations=off"
        ];
        kernelModules = [
          "bfq"
          "tcp_bbr"
        ];
        kernel.sysctl = let
          fastSwap = (host.hasAspect den.aspects.hardware.zram) || (host.hasAspect den.aspects.hardware.zswap);
          swappiness =
            if fastSwap
            then 100
            else 60;
          pageCluster =
            if fastSwap
            then 0
            else 3;
        in {
          #"kernel.unprivileged_userns_clone" = 1;

          "fs.file-max" = 2000000;
          "fs.inotify.max_user_watches" = 1048576;
          "fs.inotify.max_user_instances" = 1024;
          "fs.inotify.max_queued_events" = 32768;

          "vm.swappiness" = swappiness;
          "vm.page-cluster" = pageCluster;
          "vm.max_map_count" = 1048576; # 2147483642
          "vm.vfs_cache_pressure" = 50;
          "vm.dirty_ratio" = 10;
          "vm.dirty_background_ratio" = 5;
          "vm.dirty_writeback_centisecs" = 1500;
          "net.ipv4.tcp_ecn" = 1;
          "net.ipv4.tcp_mtu_probing" = 1;
          "net.core.default_qdisc" = "fq";
          "net.ipv4.tcp_congestion_control" = "bbr";
          "net.ipv4.tcp_slow_start_after_idle" = 0;
          "net.core.netdev_max_backlog" = 4000;
        };
      };
    };
  };
}
