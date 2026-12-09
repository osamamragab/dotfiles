{den, ...}: {
  den.aspects.applications.dev.documentation.nixos = {
    includes = [den.aspects.applications.dev.documentation.base];

    nixos = {
      documentation. nixos = {
        enable = true;
        checkRedirects = true;
        includeAllModules = true;
        options = {
          splitBuild = true;
          warningsAreErrors = false;
        };
      };
    };
  };
}
