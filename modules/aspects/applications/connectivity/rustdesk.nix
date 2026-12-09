{
  den.aspects.applications.connectivity.rustdesk = {
    homeManager = {pkgs, ...}: {
      home.packages = [
        pkgs.rustdesk-flutter
      ];
    };
  };
}
