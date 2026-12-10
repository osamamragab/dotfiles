{
  den.aspects.applications.media.mpd = {
    homeManager = {
      lib,
      config,
      ...
    }: let
      cfg = config.services.mpd;
    in {
      services.mpd = {
        enable = true;
        enableSessionVariables = true;
        musicDirectory = config.xdg.userDirs.music;
        dataDir = "${config.xdg.dataHome}/mpd";
        playlistDirectory = "${config.xdg.dataHome}/mpd/playlists";
        dbFile = "${config.xdg.cacheHome}/mpd/mpd.db";
        network = {
          startWhenNeeded = true;
          listenAddress = "127.0.0.1";
          port = 6600;
        };
        extraConfig = ''
          auto_update "yes"
          restore_paused "yes"
          audio_output {
            type "pipewire"
            name "PipeWire Sound Server"
          }
          audio_output {
            type "fifo"
            name "Visualizer feed"
            path "/tmp/mpd.fifo"
            format "48000:16:2"
          }
        '';
      };

      services.mpdris2-rs = {
        enable = true;
        host = "${cfg.network.listenAddress}:${lib.toString cfg.network.port}";
        notifications.enable = false;
      };

      programs.ncmpcpp = {
        enable = true;
        settings = {
          ncmpcpp_directory = "${config.xdg.dataHome}/ncmpcpp";
          lyrics_directory = "${config.xdg.dataHome}/lyrics";
          external_editor = lib.toString config.home.sessionVariables.EDITOR;
          use_console_editor = "yes";
          current_item_prefix = "$(cyan)$r$b";
          current_item_suffix = "$/r$(end)$/b";
          main_window_color = "white";
          empty_tag_color = "magenta";
          progressbar_look = "->";
          progressbar_elapsed_color = "blue:b";
          media_library_albums_split_by_date = "no";
          ignore_leading_the = "yes";
        };
        bindings = let
          bind = key: cmd: {
            key = key;
            command = cmd;
          };
        in [
          (bind "j" "scroll_down")
          (bind "k" "scroll_up")
          (bind "J" "move_selected_items_down")
          (bind "K" "move_selected_items_up")
          (bind "h" "previous_column")
          (bind "l" "next_column")
          (bind "n" "next_found_item")
          (bind "N" "previous_found_item")
          (bind "G" "move_end")
          (bind "g" "move_home")
          (bind "t" "jump_to_position_in_song")
          (bind "b" "jump_to_browser")
          (bind "." "seek_forward")
          (bind "," "seek_backward")
          (bind "=" "volume_up")
          (bind "+" "show_clock")
          (bind "-" "volume_down")
          (bind "_" "show_lyrics")
          (bind "l" "enter_directory")
          (bind "l" "run_action")
          (bind "l" "play_item")
          (bind "L" "show_lyrics")
          (bind "H" "toggle_lyrics_fetcher")
          (bind "U" "update_database")
          (bind "P" "show_playlist")
          (bind "s" "toggle_single")
          (bind "f" "seek_forward")
          (bind "d" "seek_backward")
        ];
      };
    };
  };
}
