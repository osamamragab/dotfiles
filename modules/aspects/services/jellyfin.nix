{den, ...}: {
  den.aspects.services.jellyfin = {
    nixos = {
      pkgs,
      lib,
      config,
      host,
      ...
    }: let
      cfg = config.services.jellyfin;
      user = config.users.users.${cfg.user};
      hasGraphics = host.hasAspect den.aspects.hardware.gpu.graphics;
    in {
      sops.secrets = let
        options = {
          sopsFile = ../../../secrets/services/jellyfin.yaml;
          mode = "0400";
          owner = user.name;
          group = user.group;
        };
        mkSecret = key: options // {inherit key;};
      in {
        jellyfin_base_url = {
          inherit (options) sopsFile mode;
          key = "base_url";
        };
        jellyfin_admin_name = mkSecret "admin/name";
        jellyfin_admin_password = mkSecret "admin/password";
      };

      services.jellyfin = {
        enable = true;
        openFirewall = false;
        dataDir = "/srv/jellyfin";
        cacheDir = "/srv/jellyfin/cache";
        forceEncodingConfig = true;
        hardwareAcceleration = lib.mkIf hasGraphics {
          enable = true;
          device = "/dev/dri/renderD128";
          type = "vaapi";
        };
      };

      users.users.${cfg.user}.extraGroups =
        ["video" "render"]
        ++ lib.optional (config.users.groups ? "media") "media";

      systemd = {
        tmpfiles.settings = {
          "05-jellyfin-data" = {
            ${cfg.dataDir}.d = {
              mode = "0755";
              user = user.name;
              group = user.group;
            };
            ${cfg.cacheDir}.d = {
              mode = "0750";
              user = user.name;
              group = user.group;
            };
          };
        };
        services.jellyfin-bootstrap-admin = {
          description = "Complete the Jellyfin startup wizard";
          wantedBy = [config.systemd.targets.multi-user.name];
          requires = [config.systemd.services.jellyfin.name];
          after = [config.systemd.services.jellyfin.name];
          path = [
            pkgs.coreutils
            pkgs.curl
            pkgs.jq
          ];
          serviceConfig = {
            Type = "oneshot";
            RemainAfterExit = true;
            LoadCredential = [
              "admin_name:${config.sops.secrets.jellyfin_admin_name.path}"
              "admin_password:${config.sops.secrets.jellyfin_admin_password.path}"
            ];
            ExecStart = pkgs.writeShellScript "jellyfin-bootstrap-admin" ''
              set -euo pipefail

              base="http://127.0.0.1:8096"
              for _ in $(seq 1 60); do
                if curl -fsS -o /dev/null "$base/System/Info/Public"; then break; fi
                sleep 2
              done
              if curl -fsS "$base/System/Info/Public" | jq -e '.StartupWizardCompleted == true' > /dev/null; then
                echo "jellyfin: the startup wizard is already complete"
                exit 0
              fi

              body="$(
                jq -n \
                  --arg name "$(cat "''${CREDENTIALS_DIRECTORY}/admin_name")" \
                  --arg password "$(cat "''${CREDENTIALS_DIRECTORY}/admin_password")" \
                  '{Name: $name, Password: $password}'
              )"
              code="$(curl -sS -o /dev/null -w '%{http_code}' -H 'Content-Type: application/json' -d "$body" "$base/Startup/User")"
              case "$code" in
                204) ;;
                403) echo "jellyfin: the startup user already has a password" ;;
                *) echo "jellyfin: Startup/User returned $code" >&2; exit 1 ;;
              esac

              curl -fsS -o /dev/null -X POST "$base/Startup/Complete"
              echo "jellyfin: admin account provisioned"
            '';
          };
        };
      };
    };
  };
}
