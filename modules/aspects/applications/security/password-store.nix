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

      home.file."${cfg.settings.PASSWORD_STORE_EXTENSIONS_DIR}/menu.bash" = {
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
            state_file="''${XDG_STATE_HOME:-$HOME/.local/state}/pass-menu/usage"

            recent_list() {
              all="$(mktemp)"
              used="$(mktemp)"
              find "$PASSWORD_STORE_DIR" -type f -name "*.gpg" -printf "%P\n" |
                sed 's/\.gpg$//' |
                LC_ALL=C sort >"$all"
              [ -f "$state_file" ] && grep -Fx -f "$all" "$state_file" >"$used" || true
              cat "$used"
              LC_ALL=C sort -o "$used" "$used"
              LC_ALL=C comm -23 "$all" "$used"
              rm -f "$all" "$used"
            }

            recent_refresh() {
              mkdir -p "''${state_file%/*}"
              rest="$(mktemp)"
              [ -f "$state_file" ] && grep -Fx -v -- "$1" "$state_file" >"$rest" || true
              out="$(mktemp)"
              printf '%s\n' "$1" >"$out"
              cat "$rest" >>"$out"
              mv "$out" "$state_file"
              rm -f "$rest"
            }

            case "''${1:-}" in
            -l | -list | --list)
              recent_list
              exit 0
              ;;
            esac

            app="$(basename "$0")"
            sel="''${1:-$(recent_list | menu -p "Passwords")}" || exit 1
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

            recent_refresh "$sel"

            case "$field" in
            password) value="$(echo "$content" | sed 1q)" ;;
            otp) value="$(pass otp "$sel")" || exit $? ;;
            *) value="$(echo "$content" | sed -n "s/^$field\s\+\?:\s\+\?\(.*\)/\1/p")" ;;
            esac

            printf "%s" "$value" | wl-copy --sensitive --type text/plain --foreground --trim-newline
            notify-send -a "$app" "$sel" "$field copied to clipboard"
          '';
        });
      };
    };
  };
}
