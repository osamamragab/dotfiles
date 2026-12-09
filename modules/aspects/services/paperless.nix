{
  den.aspects.services.paperless = {
    nixos = {config, ...}: {
      sops.secrets.services_paperless_admin_password = {
        key = "services/paperless/admin_password";
        mode = "0400";
        owner = config.users.users.paperless.name;
        group = config.users.users.paperless.group;
      };

      services.paperless = {
        enable = true;
        passwordFile = config.sops.secrets.services_paperless_admin_password.path;
        dataDir = "/srv/paperless";
        mediaDir = "/srv/paperless/media";
        consumptionDir = "/srv/paperless/consume";
        address = "0.0.0.0";
        port = 28981;
        settings = {
          PAPERLESS_OCR_LANGUAGE = "eng";
          # PAPERLESS_URL = "http://paperless.tailnet-name.ts.net";
        };
      };

      systemd.tmpfiles.rules = [
        "d /srv/paperless 0755 paperless paperless -"
        "d /srv/paperless/media 0755 paperless paperless -"
        "d /srv/paperless/consume 0755 paperless paperless -"
      ];
    };
  };
}
