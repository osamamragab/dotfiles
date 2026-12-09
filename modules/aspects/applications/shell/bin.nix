{
  den.aspects.applications.shell.bin = {
    homeManager = {config, ...}: {
      home.file.${config.xdg.binHome} = {
        source = ./bin;
        recursive = true;
      };
    };
  };
}
