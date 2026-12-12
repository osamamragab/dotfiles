{
  den.aspects.services.immich = {
    nixos = {
      pkgs,
      lib,
      config,
      ...
    }: let
      mkImmichSecret = key: {
        inherit key;
        sopsFile = ../../../secrets/services/immich.yaml;
        mode = "0400";
        owner = config.users.users.immich.name;
        group = config.users.users.immich.group;
      };
    in {
      sops.secrets = {
        immich_admin_name = mkImmichSecret "admin_name";
        immich_admin_email = mkImmichSecret "admin_email";
        immich_admin_password = mkImmichSecret "admin_password";
      };

      services.immich = {
        enable = true;
        host = "127.0.0.1";
        port = 2283;
        openFirewall = false;
        mediaLocation = "/srv/immich";
        database.enable = true;
        redis.enable = true;
        machine-learning.enable = true;
      };

      systemd.services.immich-bootstrap-admin = {
        description = "Create the first Immich admin account";
        wantedBy = ["multi-user.target"];
        requires = ["immich-server.service"];
        after = ["immich-server.service"];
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

            base="http://127.0.0.1:${lib.toString config.services.immich.port}/api"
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
