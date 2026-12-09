{
  den.aspects.virtualization.podman = {
    nixos = {
      pkgs,
      lib,
      config,
      host,
      ...
    }: let
      dockerEnabled = config.virtualisation.docker.enable;
    in {
      environment.systemPackages = [
        pkgs.passt
        pkgs.podman-compose
        pkgs.fuse-overlayfs
      ];

      virtualisation.podman = {
        enable = true;
        dockerCompat = !dockerEnabled;
        dockerSocket.enable = !dockerEnabled;
        defaultNetwork.settings.dns_enabled = true;
        autoPrune = {
          enable = true;
          flags = ["--all"];
          dates = "weekly";
        };
      };

      users.groups.podman.members = host.users |> lib.mapAttrsToList (_: u: u.userName);
    };

    homeManager = {
      pkgs,
      lib,
      ...
    }: {
      services.podman = {
        enable = true;
        settings = {
          registries.search = ["docker.io"];
          containers.engine.compose_providers = [
            (lib.getExe pkgs.podman-compose)
            (lib.getExe pkgs.docker-compose)
          ];
        };
      };
    };
  };
}
