{
  den.aspects.applications.wayland.kanshi = {
    homeManager = {
      host,
      lib,
      ...
    }: let
      inherit (host.settings.desktop) monitors;
      positionOf = criteria: let
        output = monitors.outputs.${criteria};
        left = output.position;
      in
        if left == null
        then "0,0"
        else if lib.hasInfix "," left
        then left
        else let
          base = positionOf left |> lib.splitString ",";
          baseX = lib.elemAt base 0 |> lib.toInt;
          baseWidth =
            lib.elemAt (
              monitors.outputs.${left}.mode
              |> lib.splitString "x"
            )
            0
            |> lib.toInt;
          x = baseX + lib.floor (baseWidth / monitors.outputs.${left}.scale);
        in "${lib.toString x},${lib.last base}";
      outputs =
        monitors.outputs
        |> lib.mapAttrsToList (criteria: spec: {
          output = {
            inherit criteria;
            inherit (spec) mode scale;
            position = positionOf criteria;
          };
        });
      profiles =
        monitors.profiles
        |> lib.mapAttrsToList (name: members: {
          profile = {
            inherit name;
            outputs = members |> lib.mapAttrsToList (criteria: status: {inherit criteria status;});
          };
        });
    in {
      services.kanshi = {
        enable = monitors.outputs != {} || monitors.profiles != {};
        settings = outputs ++ profiles;
      };
    };
  };
}
