{
  den.aspects.applications.dev.lang.c = {
    homeManager = {
      pkgs,
      config,
      ...
    }: {
      home.packages = [
        pkgs.gcc
        #pkgs.clang
        pkgs.clang-tools
        pkgs.gdb
        pkgs.lldb
        pkgs.pkgconf
        pkgs.gnumake
        pkgs.cmake
        pkgs.meson
        pkgs.ninja
        pkgs.valgrind
      ];

      xdg.configFile."gdb/gdbinit".text = ''
        set breakpoint pending on
        set disassembly-flavor intel
      '';
    };
  };
}
