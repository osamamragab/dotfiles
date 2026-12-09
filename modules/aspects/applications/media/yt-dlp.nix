{
  den.aspects.applications.media.yt-dlp = {
    homeManager = {
      pkgs,
      lib,
      config,
      ...
    }: let
      cfg = config.programs.yt-dlp;
    in {
      programs.yt-dlp = {
        enable = true;
        settings = {
          continue = true;
          downloader = "aria2c";
          downloader-args = "aria2c:'-c -x8 -s8 -k5MiB'";
          sub-langs = "all";
          embed-subs = true;
          embed-metadata = true;
          embed-thumbnail = true;
          bidi-workaround = true;
          sponsorblock-mark = "all";
        };
      };

      home.packages = lib.mkIf cfg.enable [
        (pkgs.writeShellApplication {
          name = "dl";
          runtimeInputs = [
            cfg.package
            pkgs.coreutils
          ];
          text = ''
            for arg; do
              case "$arg" in
              -a) format="bestaudio[ext=m4a]/bestaudio[ext=mp3]/bestaudio" ;;
              -v) format="bestvideo[ext=mp4]/bestvideo" ;;
              -pl) output="%(playlist_title)s/%(title)s.%(ext)s" ;;
              -pls) output="%(playlist_title)s/%(playlist_index)s. %(title)s.%(ext)s" ;;
              --) shift; break ;;
              -*) echo "$(basename "$0"): unknown option: $arg" >&2; exit 1 ;;
              *) continue ;;
              esac
              shift
            done

            exec yt-dlp -f "''${format:-22/best[ext=mp4]/best}" -o "''${output:-%(title)s.%(ext)s}" -- "$@"
          '';
        })
      ];
    };
  };
}
