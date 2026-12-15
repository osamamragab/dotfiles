{
  inputs,
  den,
  ...
}: {
  flake-file.inputs.copyparty = {
    url = "github:9001/copyparty";
    inputs.nixpkgs.follows = "nixpkgs";
  };

  den.aspects.services.copyparty = {
    nixos = {
      pkgs,
      lib,
      config,
      ...
    }: let
      cfg = config.services.copyparty;
      user = config.users.users.${cfg.user};
    in {
      imports = [inputs.copyparty.nixosModules.default];

      sops.secrets = let
        options = {
          sopsFile = ../../../secrets/services/copyparty.yaml;
          mode = "0400";
          owner = user.name;
          group = user.group;
        };
        mkSecret = key: options // {inherit key;};
      in {
        copyparty_base_url = {
          inherit (options) sopsFile mode;
          key = "base_url";
        };
        copyparty_admin_password = mkSecret "admin/password";
        copyparty_webdav_password = mkSecret "webdav/password";
      };

      services.copyparty = {
        enable = true;
        package = pkgs.copyparty.override {
          extraPythonPackages = p: [
            p.paramiko # required by sftp module
          ];
        };
        settings = {
          i = "127.0.0.1";
          p = 3923;
          hist = "/var/cache/copyparty";
          no-reload = true;
          e2dsa = true;
          sftp = 3922;
          sftp-i = "127.0.0.1";
          sftp-hostk = "/var/lib/copyparty/ssh";
        };
        globalExtraConfig =
          den.hosts
          |> lib.attrValues
          |> lib.concatMap lib.attrValues
          |> lib.concatMap (h: lib.attrValues (h.users or {}))
          |> lib.map (u: u.identity.sshKey or null)
          |> lib.filter (k: k != null && k != "")
          |> lib.unique
          |> lib.concatMapStrings (k: "sftp-key: shared ${k}\n");
        accounts = {
          admin.passwordFile = config.sops.secrets.copyparty_admin_password.path;
          webdav.passwordFile = config.sops.secrets.copyparty_webdav_password.path;
          shared.passwordFile = lib.toString (pkgs.writeText "copyparty-shared-no-password" "");
        };
        volumes = {
          "/" = {
            path = "/media/copyparty";
            access.rwmd = ["admin"];
          };
          "/shared" = {
            path = "/media/shared";
            access.rwmd = ["shared" "admin" "webdav"];
            # without daw, a PUT to an existing name lands as a new file
            flags.daw = true;
          };
        };
      };

      users.users.${cfg.user}.extraGroups = lib.optional (config.users.groups ? "media") "media";

      systemd = {
        services.copyparty.serviceConfig.UMask = lib.mkForce "0007";
        services.copyparty.unitConfig.RequiresMountsFor = cfg.volumes |> lib.mapAttrsToList (_: v: v.path);
        tmpfiles.settings = {
          "05-copyparty-media" = {
            ${cfg.volumes."/".path}.d = {
              user = user.name;
              group = user.group;
              mode = "0750";
            };
          };
          "05-copyparty-sftp" = {
            ${cfg.settings.sftp-hostk}.d = {
              user = user.name;
              group = user.group;
              mode = "0700";
            };
            ${cfg.volumes."/shared".path}.d = {
              group =
                if config.users.groups ? "media"
                then "media"
                else user.group;
              mode = "2770";
            };
          };
        };
      };
    };
  };
}
