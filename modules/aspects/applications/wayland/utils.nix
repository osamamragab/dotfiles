{
  den.aspects.applications.wayland.utils = {
    homeManager = {pkgs, ...}: {
      home.packages = [
        pkgs.wl-clipboard
        pkgs.wl-mirror
        pkgs.wlr-randr
        pkgs.wdisplays
        pkgs.wayvnc
        pkgs.waypipe
        pkgs.wev
        pkgs.lswt
        pkgs.libnotify
        pkgs.hyprpicker
        pkgs.dragon-drop
      ];
    };
  };
}
