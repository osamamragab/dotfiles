{
  den.aspects.applications.media.utils = {
    nixos = {pkgs, ...}: {
      environment.systemPackages = [
        pkgs.ffmpeg
        pkgs.imagemagick
        pkgs.pandoc
        pkgs.typst
        pkgs.qpdf
        pkgs.exiftool
        pkgs.qrencode
        pkgs.zbar
        pkgs.buku
        pkgs.rclone
        pkgs.freerdp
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
