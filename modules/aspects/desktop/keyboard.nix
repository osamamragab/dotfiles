{lib, ...}: {
  den.aspects.desktop.settings.keyboard = lib.mkOption {
    type = lib.types.submodule {
      options = {
        layout = lib.mkOption {
          type = lib.types.str;
          default = "us";
          description = "XKB layout";
        };
        variant = lib.mkOption {
          type = lib.types.str;
          default = "";
          description = "XKB variant";
        };
        options = lib.mkOption {
          type = lib.types.str;
          default = "grp:alt_space_toggle,grp_led:caps";
          description = "XKB options";
        };
      };
    };
    default = {};
    description = "Keyboard layout configuration";
  };
}
