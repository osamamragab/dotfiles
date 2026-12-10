{
  den.aspects.applications.shell.parallel = {
    homeManager = {config, ...}: {
      programs.parallel = {
        enable = true;
        will-cite = false; # disabled because it creates ~/.parallel by default
      };
      home.sessionVariables.PARALLEL_HOME = "${config.xdg.dataHome}/parallel";
      home.file."${config.home.sessionVariables.PARALLEL_HOME}/will-cite" = {
        text = "";
      };
    };
  };
}
