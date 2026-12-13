{inputs, ...}: {
  flake-file.inputs.copyparty = {
    url = "github:9001/copyparty";
    inputs.nixpkgs.follows = "nixpkgs";
  };

  den.aspects.services.copyparty = {
    nixos = {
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
        copyparty_admin_password = mkSecret "admin_password";
      };

      services.copyparty = {
        enable = true;
        settings = {
          i = "127.0.0.1";
          p = 3923;
          hist = "/var/cache/copyparty";
          no-reload = true;
          e2dsa = true;
        };
        accounts.admin.passwordFile = config.sops.secrets.copyparty_admin_password.path;
        volumes = {
          "/" = {
            path = "/srv/copyparty/data";
            access.rwmd = ["admin"];
          };
          "/media" = {
            path = "/media";
            access.rwmd = ["admin"];
          };
        };
      };

      users.users.${cfg.user}.extraGroups = lib.optional (config.users.groups ? "media") "media";

      systemd = {
        services.copyparty.serviceConfig.UMask = lib.mkForce "0007";
        tmpfiles.rules = [
          "d /srv/copyparty 0755 ${user.name} ${user.group} -"
        ];
      };
    };
  };
}
