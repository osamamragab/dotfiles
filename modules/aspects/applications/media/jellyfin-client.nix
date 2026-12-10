{den, ...}: {
  den.aspects.applications.media.jellyfin-client = {
    homeManager = {
      pkgs,
      lib,
      config,
      host,
      ...
    }: {
      home.packages =
        [
          pkgs.jftui
        ]
        ++ lib.optional config.programs.mpv.enable pkgs.jellyfin-mpv-shim
        ++ lib.optional (host.hasAspect den.aspects.roles.desktop) pkgs.jellyfin-desktop;
    };
  };
}
