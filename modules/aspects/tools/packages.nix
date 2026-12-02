{
  den.aspects.tools = {
    homeManager = {
      pkgs,
      lib,
      osConfig ? null,
      ...
    }: {
      home = {
        packages = with pkgs;
          [
            bc
            jq
            buku
            atool
            unzip
            fribidi
            hyprpicker
            dragon-drop
            ffmpeg
            imagemagick
            exiftool
            firejail
            bubblewrap
            rsync
            croc
            qrencode
            zbar
            minisign
            openssl
            signify
            hashcat
            duf
            entr
          ]
          ++ lib.optionals (osConfig.hardware.graphics.enable or false) [
            mesa-demos
            nvtopPackages.full
          ];
        shellAliases = {
          bc = "bc -ql";
          drag = "dragon-drop -a -x";
          rsync = "rsync -vrPlu";
          ffmpeg = "ffmpeg -hide_banner";
        };
      };

      programs.pandoc.enable = true;
    };
  };
}
