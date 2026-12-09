{
  den.aspects.applications.security.password-store = {
    homeManager = {
      pkgs,
      lib,
      config,
      ...
    }: let
      cfg = config.programs.password-store;
      passDir = "${config.xdg.dataHome}/password-store";
    in {
      programs.password-store = {
        enable = true;
        package = pkgs.pass.withExtensions (exts: [
          exts.pass-otp
        ]);
        settings = {
          PASSWORD_STORE_DIR = passDir;
          PASSWORD_STORE_GPG_OPTS = "--no-throw-keyids";
          PASSWORD_STORE_ENABLE_EXTENSIONS = "true";
          PASSWORD_STORE_EXTENSIONS_DIR = "${passDir}/.extensions";
        };
      };

      home.file."${cfg.settings.PASSWORD_STORE_EXTENSIONS_DIR}/menu.bash" = lib.mkIf cfg.enable {
        source = lib.getExe (pkgs.writeShellApplication {
          name = "pass-menu";
          runtimeInputs = [
            cfg.package
            pkgs.coreutils
            pkgs.findutils
            pkgs.gnused
            pkgs.wl-clipboard
            pkgs.libnotify
          ];
          runtimeEnv = {inherit (cfg.settings) PASSWORD_STORE_DIR;};
          text = ''
            pass_list() {
              find "$PASSWORD_STORE_DIR" \
                -type f \
                -name "*.gpg" \
                -printf "%P\n" |
                sed 's/\.gpg$//'
            }

            case "''${1:-}" in
            -l | -list | --list)
              pass_list
              exit 0
              ;;
            esac

            app="$(basename "$0")"
            sel="''${1:-$(pass_list | menu -p "Passwords")}" || exit 1
            content="$(pass "$sel")" || {
              ec=$?
              echo "$app: pass command failed" >&2
              notify-send -a "$app" -u critical error "pass command failed"
              exit $ec
            }
            field="$(
              echo "$content" |
              sed "1s/.*/password/;s/otpauth:\/\/.*/otp/;s/^\([^:]*\)\s*:\s*.*/\1/" |
              menu -p "Password Fields: $sel"
            )" || exit $?
            case "$field" in
            password) pass="$(echo "$content" | sed 1q)" ;;
            otp) pass="$(menu otp code "$sel")" ;;
            *) pass="$(echo "$content" | sed -n "s/^$field\s\+\?:\s\+\?\(.*\)/\1/p")" ;;
            esac

            printf "%s" "$pass" | wl-copy --sensitive --type text/plain --foreground --trim-newline
            notify-send -a "$app" "$sel" "$field copied to clipboard"
          '';
        });
      };
    };
  };
}
