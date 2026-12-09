{
  den.aspects.services.jellyfin = {
    nixos = {
      services.jellyfin = {
        enable = true;
        openFirewall = false;
        dataDir = "/srv/jellyfin";
        cacheDir = "/srv/jellyfin/cache";
        forceEncodingConfig = true;
        hardwareAcceleration = {
          enable = true;
          device = "/dev/dri/renderD128";
          type = "vaapi";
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
