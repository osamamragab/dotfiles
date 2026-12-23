{den, ...}: {
  den.aspects.roles.documentation = {
    includes = with den.aspects.applications.dev.documentation; [
      man
      info
      tldr
      nixos
    ];
  };
}
