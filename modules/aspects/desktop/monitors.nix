{lib, ...}: {
  den.aspects.desktop.monitors.settings = {
    outputs = lib.mkOption {
      type = lib.types.attrsOf (lib.types.submodule {
        options = {
          mode = lib.mkOption {
            type = lib.types.str;
            description = "Output resolution, e.g. 1920x1080";
          };
          scale = lib.mkOption {
            type = lib.types.float;
            default = 1.0;
            description = "Output scale factor";
          };
          position = lib.mkOption {
            type = lib.types.nullOr lib.types.str;
            default = null;
            description = "`X,Y`, or the criteria of the output this one sits to the right of";
          };
        };
      });
      default = {};
      description = "Kanshi outputs, keyed by connector criteria";
    };
    profiles = lib.mkOption {
      type = lib.types.attrsOf (lib.types.attrsOf (lib.types.enum ["enable" "disable"]));
      default = {};
      description = "Kanshi profiles: name -> criteria -> enable or disable";
    };
  };
}
