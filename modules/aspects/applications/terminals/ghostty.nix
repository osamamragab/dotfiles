{
  den.aspects.applications.terminals.ghostty = {
    homeManager = {
      lib,
      config,
      ...
    }: {
      programs.ghostty = {
        enable = true;
        systemd.enable = true;
        settings = {
          cursor-style = "block";
          cursor-style-blink = false;
          shell-integration-features = "no-cursor,ssh-env,ssh-terminfo";
          keybind = [
            "ctrl+shift+y=copy_to_clipboard"
            "ctrl+shift+p=paste_from_clipboard"
            "ctrl+shift+i=copy_url_to_clipboard"
            "ctrl+shift+c=write_scrollback_file:copy"

            "ctrl+shift+k=scroll_page_lines:-1"
            "ctrl+shift+j=scroll_page_lines:1"
            "ctrl+shift+u=scroll_page_fractional:-0.5"
            "ctrl+shift+d=scroll_page_fractional:0.5"

            "ctrl+n=navigate_search:next"
            "ctrl+p=navigate_search:previous"

            "ctrl+shift+enter=new_window"
            "ctrl+grave_accent=toggle_quick_terminal"

            "ctrl+t>t=new_tab"
            "ctrl+t>w=close_tab:this"
            "ctrl+t>n=next_tab"
            "ctrl+t>p=previous_tab"
            "ctrl+t>k=move_tab:-1"
            "ctrl+t>j=move_tab:1"
            "ctrl+t>1=goto_tab:1"
            "ctrl+t>2=goto_tab:2"
            "ctrl+t>3=goto_tab:3"
            "ctrl+t>4=goto_tab:4"
            "ctrl+t>5=goto_tab:5"
            "ctrl+t>6=goto_tab:6"
            "ctrl+t>7=goto_tab:7"
            "ctrl+t>8=goto_tab:8"
            "ctrl+t>9=last_tab"
            "ctrl+t>ctrl+t=text:\\x14"
            "ctrl+t>catch_all=ignore"

            "ctrl+s>o=new_split:right"
            "ctrl+s>e=new_split:down"
            "ctrl+s>w=close_surface"
            "ctrl+s>n=goto_split:next"
            "ctrl+s>p=goto_split:previous"
            "ctrl+s>h=goto_split:left"
            "ctrl+s>j=goto_split:down"
            "ctrl+s>k=goto_split:up"
            "ctrl+s>l=goto_split:right"
            "ctrl+s>shift+h=resize_split:left,10"
            "ctrl+s>shift+j=resize_split:down,10"
            "ctrl+s>shift+k=resize_split:up,10"
            "ctrl+s>shift+l=resize_split:right,10"
            "ctrl+s>f=toggle_split_zoom"
            "ctrl+s>==equalize_splits"
            "ctrl+s>ctrl+s=text:\\x13"
            "ctrl+s>catch_all=ignore"
          ];
        };
      };

      home.sessionVariables.TERMINAL = lib.getExe config.programs.ghostty.package;

      xdg.terminal-exec.settings.default = ["com.mitchellh.ghostty.desktop"];
    };
  };
}
