{
  den.aspects.applications.dev.shell.direnv = {
    homeManager = {config, ...}: {
      programs.direnv = {
        enable = true;
        silent = false;
        nix-direnv.enable = true;
        mise.enable = config.programs.mise.enable;
        enableGitIntegration = config.programs.git.enable;
      };
    };
  };
}
