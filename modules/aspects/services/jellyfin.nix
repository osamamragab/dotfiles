{
  den.aspects.services.jellyfin = {
    nixos = {
      services.jellyfin = {
        enable = true;
        openFirewall = false;
        dataDir = "/srv/jellyfin";
        cacheDir = "/srv/jellyfin/cache";
        hardwareAcceleration = {
          enable = true;
          device = "/dev/dri/renderD128";
        };
      };

      systemd.tmpfiles.rules = [
        "d /srv/jellyfin 0755 jellyfin jellyfin -"
      ];

      users.users.jellyfin.extraGroups = [
        "video"
        "render"
      ];
    };
  };
}
