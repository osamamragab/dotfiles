{
  den.aspects.desktop = {
    homeManager = {
      pkgs,
      lib,
      config,
      ...
    }: {
      programs.chromium = {
        enable = true;
        package = pkgs.ungoogled-chromium;
      };

      home.sessionVariables.CHROME_EXECUTABLE = lib.getExe config.programs.chromium.package;
    };
  };
}
