{
  den.aspects.applications.dev.utils = {
    homeManager = {
      pkgs,
      config,
      ...
    }: {
      home = {
        packages = [
          # TODO: split
          pkgs.patch
          pkgs.patchelf
          pkgs.zig
          pkgs.luajit
          pkgs.stylua
          pkgs.just
          pkgs.nasm
          pkgs.socat
          pkgs.strace
          pkgs.ltrace
          pkgs.grex
          pkgs.sqlmap
          pkgs.tokei
          pkgs.xxd
          pkgs.radare2
          pkgs.iaito
          pkgs.janet
          pkgs.hyperfine
          pkgs.hurl
          pkgs.upx
          pkgs.usql
          pkgs.shellcheck
        ];
        sessionVariables = {
          DO_NOT_TRACK = "true";
        };
      };
    };
  };
}
