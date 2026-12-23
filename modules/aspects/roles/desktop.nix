{den, ...}: {
  den.aspects.roles.desktop = {
    includes = with den.aspects; [
      roles.default

      core.boot.plymouth

      hardware.audio

      network.syncthing.tray

      desktop.mango
      desktop.theme
      desktop.appimage
      desktop.udiskie

      applications.wayland.utils
      applications.wayland.fuzzel
      applications.wayland.kanshi

      applications.terminals.foot
      # applications.terminals.ghostty

      applications.dev.editors.emacs

      applications.media.utils
      applications.media.imv
      applications.media.mpv
      applications.media.satty
      applications.media.aria2
      applications.media.yt-dlp
      applications.media.zathura
      applications.media.archives
      applications.media.printing
      applications.media.graphics
      applications.media.libreoffice
      applications.media.jellyfin-client
      applications.media.metrolist

      applications.browsers.firefox
      applications.browsers.chromium

      applications.email.mbsync
      applications.email.mu4e
      # applications.email.aerc

      applications.messaging.discord
      applications.messaging.telegram

      applications.connectivity.rustdesk
      applications.connectivity.kdeconnect
    ];
  };
}
