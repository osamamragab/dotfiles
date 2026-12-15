{
  den.aspects.applications.wayland.fuzzel = {
    homeManager = {
      lib,
      config,
      ...
    }: let
      inherit (config.stylix) fonts;
    in {
      programs.fuzzel = {
        enable = true;
        settings = {
          main = {
            font = lib.mkForce "${fonts.monospace.name}:size=${lib.toString fonts.sizes.terminal}";
            layer = "overlay";
            fields = "name,filename,generic,keywords,categories,comment,exec";
            dpi-aware = "no";
            use-bold = true;
            show-actions = true;
            width = 60;
            lines = 10;
            line-height = 35;
            inner-pad = 15;
            vertical-pad = 20;
            horizontal-pad = 20;
          };
          key-bindings = {
            clipboard-paste = "Control+Shift+p";
            custom-1 = "Mod1+1";
          };
          border = {
            width = 2;
            radius = 24;
          };
        };
      };
    };
  };
}
