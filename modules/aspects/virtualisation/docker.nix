{
  den.aspects.virtualisation = {
    nixos = {
      lib,
      config,
      ...
    }: {
      virtualisation.docker = {
        enable = true;
        storageDriver = "overlay2";
        rootless = {
          enable = true;
          setSocketVariable = true;
          daemon.settings = {
            storage-driver = config.virtualisation.docker.storageDriver;
          };
        };
      };

      networking.firewall.trustedInterfaces = lib.optional config.virtualisation.docker.enable "docker0";
    };
  };
}
