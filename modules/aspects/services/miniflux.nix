{
  den.aspects.services.miniflux = {
    nixos = {config, ...}: {
      sops = let
        options = {
          sopsFile = ../../../secrets/services/miniflux.yaml;
          mode = "0400";
        };
        mkSecret = key: options // {inherit key;};
      in {
        secrets = {
          miniflux_base_url = mkSecret "base_url";
          miniflux_api_token = mkSecret "api_token";
          miniflux_admin_username = mkSecret "admin_username";
          miniflux_admin_password = mkSecret "admin_password";
        };
        templates.miniflux_env = {
          inherit (options) mode;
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
