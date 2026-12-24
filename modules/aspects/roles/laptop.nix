{den, ...}: {
  den.aspects.roles.laptop = {
    includes = with den.aspects; [
      roles.default
      roles.desktop

      network.wireless

      hardware.bluetooth
      hardware.power
    ];
  };
}
