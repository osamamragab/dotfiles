{
  den.aspects.services.karakeep = {
    nixos = {
      pkgs,
      lib,
      ...
    }: {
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
