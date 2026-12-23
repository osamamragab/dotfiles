{den, ...}: {
  den.aspects.roles.workstation = {
    includes = with den.aspects; [
      roles.default
      roles.dev
      roles.desktop

      applications.media.cad
      applications.media.lmms
      applications.media.obs-studio
    ];
  };
}
