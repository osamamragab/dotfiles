{den, ...}: {
  den.aspects.applications.dev.documentation.info = {
    includes = [den.aspects.applications.dev.documentation.base];

    nixos = {
      documentation.info.enable = true;
    };

    homeManager = {
      programs.info.enable = true;
      home.shellAliases.info = "info --vi-keys";
    };
  };
}
