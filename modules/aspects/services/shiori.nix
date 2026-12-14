{
  den.aspects.services.shiori = {
    nixos = {config, ...}: {
      sops = let
        options = {
          sopsFile = ../../../secrets/services/shiori.yaml;
          mode = "0400";
        };
        mkSecret = key: options // {inherit key;};
      in {
        secrets = {
          shiori_base_url = mkSecret "base_url";
          shiori_http_secret_key = mkSecret "http_secret_key";
        };
        templates.shiori_env = {
          inherit (options) mode;
          restartUnits = [config.systemd.services.shiori.name];
          content = ''
            SHIORI_HTTP_SECRET_KEY=${config.sops.placeholder.shiori_http_secret_key}
          '';
        };
      };

      services.shiori = {
        enable = true;
        address = "127.0.0.1";
        port = 8081;
        environmentFile = config.sops.templates.shiori_env.path;
      };
    };
  };
}
