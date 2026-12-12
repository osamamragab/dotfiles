{
  den.aspects.services.paperless = {
    nixos = {config, ...}: let
      mkPaperlessSecret = key: {
        inherit key;
        sopsFile = ../../../secrets/services/paperless.yaml;
        mode = "0400";
        owner = config.users.users.paperless.name;
        group = config.users.users.paperless.group;
      };
    in {
      sops.secrets = {
        paperless_base_url = mkPaperlessSecret "base_url";
        paperless_admin_user = mkPaperlessSecret "admin_user";
        paperless_admin_mail = mkPaperlessSecret "admin_mail";
        paperless_admin_password = mkPaperlessSecret "admin_password";
      };

      sops.templates.paperless_env = {
        content = ''
          PAPERLESS_URL=${config.sops.placeholder.paperless_base_url}
          PAPERLESS_ADMIN_USER=${config.sops.placeholder.paperless_admin_user}
          PAPERLESS_ADMIN_MAIL=${config.sops.placeholder.paperless_admin_mail}
        '';
        owner = config.users.users.paperless.name;
        group = config.users.users.paperless.group;
        mode = "0400";
      };

      services.paperless = {
        enable = true;
        address = "127.0.0.1";
        port = 28981;
        passwordFile = config.sops.secrets.paperless_admin_password.path;
        environmentFile = config.sops.templates.paperless_env.path;
        dataDir = "/srv/paperless";
        mediaDir = "/srv/paperless/media";
        consumptionDir = "/srv/paperless/consume";
        settings = {
          PAPERLESS_OCR_LANGUAGE = "eng";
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
