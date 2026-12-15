{
  den.aspects.services.paperless = {
    nixos = {
      lib,
      config,
      ...
    }: let
      cfg = config.services.paperless;
      user = config.users.users.${cfg.user};
    in {
      sops = let
        options = {
          sopsFile = ../../../secrets/services/paperless.yaml;
          mode = "0400";
          owner = user.name;
          group = user.group;
        };
        mkSecret = key: options // {inherit key;};
      in {
        secrets = {
          paperless_base_url = {
            inherit (options) sopsFile mode;
            key = "base_url";
          };
          paperless_admin_user = mkSecret "admin/user";
          paperless_admin_email = mkSecret "admin/email";
          paperless_admin_password = mkSecret "admin/password";
        };
        templates.paperless_env = {
          inherit (options) mode owner group;
          content = ''
            PAPERLESS_URL=${config.sops.placeholder.paperless_base_url}
            PAPERLESS_ADMIN_USER=${config.sops.placeholder.paperless_admin_user}
            PAPERLESS_ADMIN_MAIL=${config.sops.placeholder.paperless_admin_email}
          '';
        };
      };

      services.paperless = {
        enable = true;
        address = "127.0.0.1";
        port = 28981;
        passwordFile = config.sops.secrets.paperless_admin_password.path;
        environmentFile = config.sops.templates.paperless_env.path;
        dataDir = "/srv/paperless";
        mediaDir = "/media/paperless/media";
        consumptionDir = "/media/paperless/consume";
        settings = {
          PAPERLESS_OCR_LANGUAGE = "eng";
        };
      };

      users.users.${cfg.user}.extraGroups = lib.optional (config.users.groups ? "media") "media";

      systemd.tmpfiles.rules = let
        rule = mode: dir: "d ${dir} ${mode} ${user.name} ${user.group} -";
      in [
        (rule "0750" "/media/paperless")
        (rule "0755" cfg.dataDir)
        (rule "0750" cfg.mediaDir)
        (rule "0750" cfg.consumptionDir)
      ];
    };
  };
}
