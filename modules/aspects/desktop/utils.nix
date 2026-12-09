{
  den.aspects.desktop.utils = {
    homeManager = {pkgs, ...}: {
      home.packages = with pkgs; [
        wl-clipboard
        wl-mirror
        wlr-randr
        wdisplays
        wayvnc
        waypipe
        wev
        lswt
        libnotify
        hyprpicker
        dragon-drop
      ];
    };
  };
}
