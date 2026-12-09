{
  den.aspects.virtualization.docker = {
    nixos = {
      pkgs,
      lib,
      config,
      ...
    }: {
      environment.systemPackages = [
        pkgs.docker-buildx
        pkgs.docker-compose
      ];

      virtualisation.docker = {
        enable = true;
        enableOnBoot = true;
        logDriver = "journald";
        storageDriver = "overlay2";
        listenOptions = ["/run/docker.sock"];
        daemon.settings = {
          features.buildkit = true;
        };
        autoPrune = {
          enable = true;
          flags = ["--all"];
          dates = "weekly";
        };
        rootless = {
          enable = true;
          setSocketVariable = true;
          daemon.settings.storage-driver = config.virtualisation.docker.storageDriver;
        };
      };

      networking.firewall.trustedInterfaces = ["docker0"];
    };
  };
}
