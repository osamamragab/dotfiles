{
  den.aspects.services.paperless = {
    nixos = {
      lib,
      config,
      ...
    }: let
      cfg = config.services.paperless;
      user = config.users.users.${cfg.user};
      sopsAccessRules = {
        mode = "0400";
        owner = user.name;
        group = user.group;
      };
      mkPaperlessSecret = key:
        sopsAccessRules
        // {
          inherit key;
          sopsFile = ../../../secrets/services/paperless.yaml;
        };
    in {
      sops.secrets = {
        paperless_base_url = mkPaperlessSecret "base_url";
        paperless_admin_user = mkPaperlessSecret "admin_user";
        paperless_admin_mail = mkPaperlessSecret "admin_mail";
        paperless_admin_password = mkPaperlessSecret "admin_password";
      };

      sops.templates.paperless_env =
        sopsAccessRules
        // {
          content = ''
            PAPERLESS_URL=${config.sops.placeholder.paperless_base_url}
            PAPERLESS_ADMIN_USER=${config.sops.placeholder.paperless_admin_user}
            PAPERLESS_ADMIN_MAIL=${config.sops.placeholder.paperless_admin_mail}
          '';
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

      users.users.${cfg.user}.extraGroups = lib.optional (config.users.groups ? "media") "media";

      systemd.tmpfiles.rules =
        [
          cfg.dataDir
          cfg.mediaDir
          cfg.consumptionDir
        ]
        |> lib.map (dir: "d ${dir} 0755 ${user.name} ${user.group} -");
    };
  };
}
