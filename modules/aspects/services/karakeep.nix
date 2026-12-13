{
  den.aspects.services.karakeep = {
    nixos = {
      pkgs,
      lib,
      ...
    }: {
      sops.secrets.karakeep_base_url = {
        sopsFile = ../../../secrets/services/karakeep.yaml;
        key = "base_url";
        mode = "0400";
      };

      services.karakeep = {
        enable = true;
        meilisearch.enable = true;
        browser = {
          enable = true;
          port = 9222;
          exe = lib.getExe pkgs.ungoogled-chromium;
        };
      };
    };
  };
}
