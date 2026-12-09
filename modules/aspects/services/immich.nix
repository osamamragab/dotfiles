{
  den.aspects.services.immich = {
    nixos = {
      services.immich = {
        enable = true;
        port = 2283;
        host = "0.0.0.0";
        openFirewall = false;
        mediaLocation = "/srv/immich";
        database.enable = true;
        redis.enable = true;
        machine-learning.enable = true;
      };

      systemd.tmpfiles.rules = [
        "d /srv/immich 0755 immich immich -"
      ];

      users.users.immich.extraGroups = [
        "video"
        "render"
      ];
    };
  };
}
