{den, ...}: {
  den.aspects.roles.laptop = {
    includes = with den.aspects; [
      network.wireless
      hardware.laptop
      hardware.bluetooth
    ];
  };
}
