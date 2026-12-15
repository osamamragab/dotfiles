{
  den.aspects.applications.terminals.ghostty = {
    homeManager = {
      lib,
      config,
      ...
    }: let
      cfg = config.programs.ghostty;
    in {
      programs.ghostty = {
        enable = true;
        systemd.enable = true;
        settings = {
          gtk-single-instance = true;
          window-inherit-font-size = true;
          cursor-style = "block";
          cursor-style-blink = false;
          shell-integration-features = "no-cursor";
          keybind = [
            "ctrl+shift+enter=new_window"
            "ctrl+shift+y=copy_to_clipboard"
            "ctrl+shift+p=paste_from_clipboard"
            "ctrl+shift+k=scroll_page_lines:-1"
            "ctrl+shift+j=scroll_page_lines:1"
            "ctrl+shift+u=scroll_page_fractional:-0.5"
            "ctrl+shift+d=scroll_page_fractional:0.5"
            "ctrl+shift+i=copy_url_to_clipboard"
            "ctrl+shift+c=write_scrollback_file:copy"
            "ctrl+n=navigate_search:next"
            "ctrl+p=navigate_search:previous"
            "global:ctrl+grave_accent=toggle_quick_terminal"
          ];
        };
      };

      home = {
        shellAliases = {
          ssh = "ghostty +ssh --";
        };
        sessionVariables = {
          TERMINAL = lib.getExe cfg.package;
        };
      };

      xdg.terminal-exec.settings.default = ["com.mitchellh.ghostty.desktop"];
    };
  };
}
