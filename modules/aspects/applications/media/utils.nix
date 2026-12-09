{
  den.aspects.applications.media.utils = {
    nixos = {pkgs, ...}: {
      environment.systemPackages = [
        pkgs.typst
        pkgs.pandoc
        pkgs.ffmpeg
        pkgs.imagemagick
        pkgs.exiftool
        pkgs.qrencode
        pkgs.zbar
        pkgs.buku
      ];
    };

    homeManager = {
      home.shellAliases = {
        drag = "dragon-drop -a -x";
        ffmpeg = "ffmpeg -hide_banner";
      };

      programs.pandoc.enable = true;
    };
  };
}
