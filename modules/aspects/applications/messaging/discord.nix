{
  den.aspects.applications.messaging.discord = {
    homeManager = {pkgs, ...}: {
      home.packages = [
        pkgs.discord
      ];
    };
  };
}
