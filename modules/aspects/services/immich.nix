{
  den.aspects.services.immich = {
    nixos = {
      pkgs,
      lib,
      config,
      ...
    }: let
      cfg = config.services.immich;
      user = config.users.users.${cfg.user};
    in {
      sops.secrets = let
        options = {
          sopsFile = ../../../secrets/services/immich.yaml;
          mode = "0400";
          owner = user.name;
          group = user.group;
        };
        mkSecret = key: options // {inherit key;};
      in {
        immich_base_url = {
          inherit (options) sopsFile mode;
          key = "base_url";
        };
        immich_admin_name = mkSecret "admin/name";
        immich_admin_email = mkSecret "admin/email";
        immich_admin_password = mkSecret "admin/password";
      };

      services.immich = {
        enable = true;
        host = "127.0.0.1";
        port = 2283;
        openFirewall = false;
        mediaLocation = "/media/immich";
        database.enable = true;
        redis.enable = true;
        machine-learning.enable = true;
      };

      users.users.${cfg.user}.extraGroups =
        ["video" "render"]
        ++ lib.optional (config.users.groups ? "media") "media";

      systemd = {
        tmpfiles.settings = {
          "05-immich-media" = {
            ${cfg.mediaLocation}.d = {
              mode = "0750";
              user = user.name;
              group = user.group;
            };
          };
        };
        services.immich-server.unitConfig.RequiresMountsFor = [cfg.mediaLocation];
        services.immich-bootstrap-admin = {
          description = "Create the first Immich admin account";
          wantedBy = [config.systemd.targets.multi-user.name];
          requires = [config.systemd.services.immich-server.name];
          after = [config.systemd.services.immich-server.name];
          path = [
            pkgs.coreutils
            pkgs.curl
            pkgs.jq
          ];
          serviceConfig = {
            Type = "oneshot";
            RemainAfterExit = true;
            LoadCredential = [
              "admin_name:${config.sops.secrets.immich_admin_name.path}"
              "admin_email:${config.sops.secrets.immich_admin_email.path}"
              "admin_password:${config.sops.secrets.immich_admin_password.path}"
            ];
            ExecStart = pkgs.writeShellScript "immich-bootstrap-admin" ''
              set -euo pipefail

              base="http://127.0.0.1:${lib.toString cfg.port}/api"
              for _ in $(seq 1 60); do
                if curl -fsS -o /dev/null "$base/server/version"; then break; fi
                sleep 2
              done

              body=$(
                jq -n \
                  --arg name "$(cat "''${CREDENTIALS_DIRECTORY}/admin_name")" \
                  --arg email "$(cat "''${CREDENTIALS_DIRECTORY}/admin_email")" \
                  --arg password "$(cat "''${CREDENTIALS_DIRECTORY}/admin_password")" \
                  '{name: $name, email: $email, password: $password}'
              )
              code=$(
                curl -sS -o /dev/null -w '%{http_code}' \
                  -H 'Content-Type: application/json' \
                  -d "$body" \
                  "$base/auth/admin-sign-up"
              )
              case "$code" in
                2*) echo "immich: created the admin account" ;;
                *) echo "immich: admin-sign-up returned $code, assuming it is already provisioned" ;;
              esac
            '';
          };
        };
      };
    };
  };
}
