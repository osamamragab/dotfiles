{lib, ...}: {
  den.aspects.desktop.kanshi = {
    settings = {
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

    homeManager = {
      config,
      host,
      lib,
      ...
    }: let
      cfg = host.settings.desktop.kanshi;

      positionOf = criteria: let
        output = cfg.outputs.${criteria};
        left = output.position;
      in
        if left == null
        then "0,0"
        else if lib.hasInfix "," left
        then left
        else let
          base = positionOf left |> lib.splitString ",";
          baseX = lib.elemAt base 0 |> lib.toInt;
          baseWidth = lib.elemAt (lib.splitString "x" cfg.outputs.${left}.mode) 0 |> lib.toInt;
          x = baseX + lib.floor (baseWidth / cfg.outputs.${left}.scale);
        in "${lib.toString x},${lib.last base}";

      outputs =
        cfg.outputs
        |> lib.mapAttrsToList (criteria: spec: {
          output = {
            inherit criteria;
            inherit (spec) mode scale;
            position = positionOf criteria;
          };
        });

      profiles =
        cfg.profiles
        |> lib.mapAttrsToList (name: members: {
          profile = {
            inherit name;
            outputs = members |> lib.mapAttrsToList (criteria: status: {inherit criteria status;});
          };
        });
    in {
      services.kanshi = {
        enable = cfg.outputs != {};
        systemdTarget = config.wayland.systemd.target;
        settings = outputs ++ profiles;
      };
    };
  };
}
