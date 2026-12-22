{den, ...}: {
  den.aspects.services.miniflux = let
    sopsOptions = {
      sopsFile = ../../../secrets/services/miniflux.yaml;
      mode = "0400";
    };
    mkSecret = key: sopsOptions // {inherit key;};
  in {
    fever-authinfo = {
      homeManager = {
        lib,
        config,
        host,
        ...
      }:
        lib.mkIf (host.hasAspect den.aspects.core.sops) {
          sops = {
            secrets = {
              miniflux_fever_url = mkSecret "fever/url";
              miniflux_fever_username = mkSecret "fever/username";
              miniflux_fever_password = mkSecret "fever/password";
            };
            templates."authinfo" = {
              path = "${config.home.homeDirectory}/.authinfo";
              mode = "0600";
              content = let
                p = config.sops.placeholder;
              in "machine miniflux-fever server ${p.miniflux_fever_url} login ${p.miniflux_fever_username} password ${p.miniflux_fever_password}";
            };
          };
        };
    };
    nixos = {config, ...}: {
      sops = {
        secrets = {
          miniflux_base_url = mkSecret "base_url";
          miniflux_api_token = mkSecret "api_token";
          miniflux_admin_username = mkSecret "admin/username";
          miniflux_admin_password = mkSecret "admin/password";
        };
        templates.miniflux_env = {
          inherit (sopsOptions) mode;
          restartUnits = [config.systemd.services.miniflux.name];
          content = ''
            BASE_URL=${config.sops.placeholder.miniflux_base_url}
            ADMIN_USERNAME=${config.sops.placeholder.miniflux_admin_username}
            ADMIN_PASSWORD=${config.sops.placeholder.miniflux_admin_password}
          '';
        };
      };

      services.miniflux = {
        enable = true;
        adminCredentialsFile = config.sops.templates.miniflux_env.path;
        createDatabaseLocally = true;
        config = {
          LISTEN_ADDR = "127.0.0.1:8180";
          HTTP_CLIENT_MAX_BODY_SIZE = 50 * 1024 * 1024;
        };
      };
    };
  };
}
