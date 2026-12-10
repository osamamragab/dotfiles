{
  den.aspects.applications.dev.git.delta = {
    homeManager = {
      config,
      lib,
      ...
    }: {
      programs = {
        git.settings.core.pager = lib.getExe config.programs.delta.package;
        delta = {
          enable = true;
          enableGitIntegration = config.programs.git.enable;
          enableJujutsuIntegration = config.programs.jujutsu.enable;
          options = {
            tabs = 4;
            side-by-side = false;
            line-numbers = true;
            syntax-theme = "Nord";
            file-modified-label = "modified:";
          };
        };
      };
    };
  };
}
