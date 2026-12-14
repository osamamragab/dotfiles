{
  den.aspects.services.linkwarden = {
    nixos = {config, ...}: let
      cfg = config.services.linkwarden;
      user = config.users.users.${cfg.user};
    in {
      sops = let
        options = {
          sopsFile = ../../../secrets/services/linkwarden.yaml;
          mode = "0400";
          owner = user.name;
          group = user.group;
        };
        mkSecret = key: options // {inherit key;};
      in {
        secrets = {
          linkwarden_base_url = {
            inherit (options) sopsFile mode;
            key = "base_url";
          };
          linkwarden_nextauth_secret = mkSecret "nextauth_secret";
        };
        templates.linkwarden_env = {
          inherit (options) mode owner group;
          restartUnits = [
            config.systemd.services.linkwarden.name
            config.systemd.services.linkwarden-worker.name
          ];
          content = ''
            NEXTAUTH_URL=${config.sops.placeholder.linkwarden_base_url}/api/v1/auth
            NEXTAUTH_SECRET=${config.sops.placeholder.linkwarden_nextauth_secret}
          '';
        };
      };

      services.linkwarden = {
        enable = true;
        host = "127.0.0.1";
        port = 3000;
        openFirewall = false;
        enableRegistration = true;
        storageLocation = "/srv/linkwarden";
        environmentFile = config.sops.templates.linkwarden_env.path;
      };

      systemd.tmpfiles.rules = [
        "d ${cfg.storageLocation} 0755 ${user.name} ${user.group} -"
      ];
    };
  };
}
