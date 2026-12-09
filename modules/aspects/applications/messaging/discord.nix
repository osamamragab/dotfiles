{
  den.aspects.applications.messaging.discord = {
    homeManager = {pkgs, ...}: {
      home.packages = with pkgs; [
        discord
      ];
    };
  };
}
