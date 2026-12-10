{den, ...}: {
  den.aspects.roles.desktop = {
    includes = with den.aspects; [
      roles.default

      core.boot.plymouth

      hardware.audio

      network.syncthing.tray

      desktop.xdg
      desktop.foot
      desktop.mango
      desktop.noctalia
      desktop.appimage
      desktop.email
      desktop.fuzzel
      desktop.kanshi
      desktop.theme
      desktop.udiskie
      desktop.utils

      applications.media.imv
      applications.media.mpv
      applications.media.satty
      applications.media.aria2
      applications.media.yt-dlp
      applications.media.utils
      applications.media.zathura
      applications.media.archives
      applications.media.graphics
      applications.media.libreoffice
      applications.media.jellyfin-client

      applications.browsers.firefox
      applications.browsers.chromium

      applications.messaging.discord
      applications.messaging.telegram

      applications.connectivity.kdeconnect
    ];
  };
}
