{inputs, ...}: {
  flake-file.inputs.mangowm.url = "github:mangowm/mango";

  den.aspects.desktop = {
    nixos = {lib, ...}: {
      programs.mango.enable = true;
      programs.dconf.enable = true;
      services.gnome.gnome-keyring.enable = true;
      services.logind.settings.Login = {
        HandlePowerKey = lib.mkDefault "ignore";
        HandleLidSwitchDocked = lib.mkDefault "ignore";
      };
    };

    homeManager = {
      pkgs,
      lib,
      host,
      config,
      osConfig ? null,
      ...
    }: let
      cfg = config.wayland.windowManager.mango;
      hexColor = c: "0x${c}${lib.optionalString (lib.stringLength c == 6) "ff"}";
      noctaliaBin = lib.getExe config.programs.noctalia.package;
      terminalBin =
        if config.home.sessionVariables ? TERMINAL
        then config.home.sessionVariables.TERMINAL
        else if config.xdg.terminal-exec.enable
        then lib.getExe config.xdg.terminal-exec.package
        else throw "No terminal emulator found";
      zoomerScript = pkgs.writeShellScript "zoomer-script" ''
        set -eu
        mon="$(${lib.getExe' cfg.package "mmsg"} get last_open_surface | ${lib.getExe pkgs.jq} -r ".monitor")"
        ${lib.getExe pkgs.woomer} --monitor "$mon"
      '';
    in {
      imports = [inputs.mangowm.hmModules.mango];

      wayland.windowManager.mango = {
        enable = true;
        systemd = {
          enable = true;
          xdgAutostart = false;
          variables = [
            "DISPLAY"
            "WAYLAND_DISPLAY"
            "XDG_SESSION_TYPE"
            "XDG_CURRENT_DESKTOP"
            "XCURSOR_SIZE"
            "XCURSOR_THEME"
            "NIXOS_OZONE_WL"
          ];
          extraCommands = [
            "systemctl --user reset-failed"
            "systemctl --user restart mango-session.target"
          ];
        };
        topPrefixes = [
          "source"
        ];
        bottomPrefixes = [
          "exec"
          "exec_once"
        ];
        settings = {
          # Window effect
          blur = 1;
          blur_layer = 0;
          blur_optimized = 1;
          blur_params = {
            num_passes = 2;
            radius = 5;
            noise = 0.02;
            brightness = 0.9;
            contrast = 0.9;
            saturation = 1.0;
          };

          shadows = 1;
          layer_shadows = 0;
          shadow_only_floating = 1;
          shadows_size = 4;
          shadows_blur = 12;
          shadows_position = {
            x = 0;
            y = 0;
          };
          shadows_color = config.lib.stylix.colors.base00-hex;

          border_radius = 0;
          no_radius_when_single = 0;
          focused_opacity = 1.0;
          unfocused_opacity = 0.9;

          # Animation Configuration(support type:zoom,slide)
          # tag_animation_direction: 1-horizontal,0-vertical
          animations = 1;
          layer_animations = 0;
          animation_type = {
            open = "slide";
            close = "slide";
          };
          animation_fade_in = 1;
          animation_fade_out = 1;
          tag_animation_direction = 1;
          zoom_initial_ratio = 0.4;
          zoom_end_ratio = 0.8;
          fade_in_begin_opacity = 0.5;
          fade_out_begin_opacity = 0.8;
          animation_duration = {
            tag = 350;
            move = 350;
            open = 200;
            close = 200;
            focus = 0;
          };
          animation_curve = {
            open = "0.46,1.0,0.29,1";
            move = "0.46,1.0,0.29,1";
            tag = "0.46,1.0,0.29,1";
            close = "0.08,0.92,0,1";
            focus = "0.46,1.0,0.29,1";
            opacity = {
              fade_in = "0.46,1.0,0.29,1";
              fade_out = "0.5,0.5,0.5,0.5";
            };
          };

          # Scroller Layout Setting
          scroller = {
            structs = 20;
            default_proportion = 0.8;
            focus_center = 0;
            prefer_center = 0;
            default_proportion_single = 1.0;
            proportion_preset = "0.5,0.8,1.0";
          };
          edge_scroller_pointer_focus = 1;

          # Master-Stack Layout Setting
          new_is_master = 1;
          default_master_count = 1;
          default_master_factor = 0.55;
          smart_gaps = 1;

          # Dwindle Layout Setting
          dwindle = {
            smart_split = 0;
            drop_simple_split = 1;
            manual_split = 0;
            vertical_split = 1;
            horizontal_split = 1;
            preserve_split = 0;
          };

          # Overview Setting
          hotarea_size = 10;
          enable_hotarea = 0;
          overview_gap_inner = 5;
          overview_gap_outer = 30;

          # Misc
          no_border_when_single = 0;
          axis_bind_apply_timeout = 100;
          focus_on_activate = 0;
          idle_inhibit_ignore_visible = 1;
          sloppy_focus = 1;
          warp_cursor = 1;
          cursor_hide_timeout = 5;
          cursor_hide_on_keypress = 1;
          focus_cross_monitor = 0;
          focus_cross_tag = 0;
          enable_floating_snap = 0;
          snap_distance = 30;
          drag_tile_to_tile = 1;
          drag_tile_small = 1;
          scratchpad_cross_monitor = 1;
          single_scratchpad = 1;
          xwayland_persistence = 1;
          allow_shortcuts_inhibit = 1;

          # keyboard
          repeat = {
            rate = 50;
            delay = 200;
          };
          numlock_on = 0;
          xkb_rules =
            host.settings.desktop.keyboard
            |> lib.filterAttrs (_: v: v != "");

          # Trackpad
          # need relogin to make it apply
          disable_trackpad = 0;
          tap_to_click = 1;
          tap_and_drag = 1;
          drag_lock = 1;
          trackpad_natural_scrolling = 0;
          trackpad_disable_while_typing = 1;
          trackpad_left_handed = 0;
          mouse_left_handed = 0;
          mouse_middle_button_emulation = 0;
          trackpad_middle_button_emulation = 0;
          swipe_min_threshold = 1;

          # mouse
          # need relogin to make it apply
          mouse_natural_scrolling = 0;

          # Appearance
          gap_inner_horizontal = 5;
          gap_inner_vertical = 5;
          gap_outer_horizontal = 0;
          gap_outer_vertical = 0;
          scratchpad_width_ratio = 0.6;
          scratchpad_height_ratio = 0.7;
          border_px = 2;
          cursor_size = config.stylix.cursor.size;
          cursor_theme = config.stylix.cursor.name;
          root_color = hexColor config.lib.stylix.colors.base00-hex;
          border_color = hexColor config.lib.stylix.colors.base03-hex;
          drop_color = hexColor (config.lib.stylix.colors.base03-hex + "55");
          split_color = hexColor config.lib.stylix.colors.base15-hex;
          focus_color = hexColor config.lib.stylix.colors.base0F-hex;
          maximized_screen_color = hexColor config.lib.stylix.colors.base0B-hex;
          urgent_color = hexColor config.lib.stylix.colors.base08-hex;
          scratchpad_color = hexColor config.lib.stylix.colors.base0F-hex;
          global_color = hexColor config.lib.stylix.colors.base0C-hex;
          overlay_color = hexColor config.lib.stylix.colors.base0E-hex;

          # layout support:
          # tile,scroller,grid,deck,monocle,center_tile,vertical_tile,vertical_scroller
          tag_rule = [
            "id:1,layout_name:tile"
            "id:2,layout_name:tile"
            "id:3,layout_name:tile"
            "id:4,layout_name:tile"
            "id:5,layout_name:tile"
            "id:6,layout_name:tile"
            "id:7,layout_name:tile"
            "id:8,layout_name:tile"
            "id:9,layout_name:tile"
          ];

          bind =
            [
              "SUPER+SHIFT,R,reload_config"
              "SUPER+SHIFT,C,killclient"

              # switch window focus
              "SUPER,J,focusstack,next"
              "SUPER,K,focusstack,previous"
              "SUPER,Up,focusdir,up"
              "SUPER,Down,focusdir,down"
              "SUPER,Left,focusdir,left"
              "SUPER,Right,focusdir,right"
              "SUPER,Tab,view,-1"
              "SUPER,Space,zoom"

              # swap window
              "SUPER+SHIFT,K,exchange_client,up"
              "SUPER+SHIFT,J,exchange_client,down"
              "SUPER+SHIFT,H,exchange_client,left"
              "SUPER+SHIFT,L,exchange_client,right"

              # switch window status
              "SUPER,S,toggleglobal"
              "SUPER+ALT,Tab,toggleoverview"
              "SUPER+SHIFT,Tab,togglejump"
              "SUPER+SHIFT,Space,togglefloating"
              "SUPER,F,togglefullscreen"
              "SUPER+ALT,F,togglefakefullscreen"
              "SUPER+SHIFT,F,togglemaximizescreen"
              "SUPER+CTRL,F,toggleoverlay"
              "SUPER+CTRL,P,minimized"
              "SUPER+ALT,P,restore_minimized"
              "SUPER+SHIFT,P,toggle_scratchpad"
              "SUPER,P,toggle_named_scratchpad,terminal-scratchpad,none,${terminalBin} --app-id=terminal-scratchpad"

              # scroller layout
              "SUPER+SHIFT,S,set_proportion,1.0"
              "SUPER+ALT,S,switch_proportion_preset"
              "SUPER+CTRL+ALT,H,scroller_stack,left"
              "SUPER+CTRL+ALT,L,scroller_stack,right"
              "SUPER+CTRL+ALT,K,scroller_stack,up"
              "SUPER+CTRL+ALT,J,scroller_stack,down"

              # dwindle layout (manual split mode)
              "SUPER+SHIFT,D,dwindle_toggle_split_direction"

              # switch layout
              "SUPER,T,switch_layout"
              "SUPER+SHIFT,T,setlayout,tile"

              # tag switch
              "SUPER+SHIFT,Left,viewtoleft,0"
              "SUPER+ALT+SHIFT,Left,viewtoleft_have_client,0"
              "SUPER+SHIFT,Right,viewtoright,0"
              "SUPER+ALT+SHIFT,Right,viewtoright_have_client,0"
              "SUPER+ALT,Left,tagtoleft,0"
              "SUPER+ALT,Right,tagtoright,0"

              "SUPER,1,view,1,0"
              "SUPER,2,view,2,0"
              "SUPER,3,view,3,0"
              "SUPER,4,view,4,0"
              "SUPER,5,view,5,0"
              "SUPER,6,view,6,0"
              "SUPER,7,view,7,0"
              "SUPER,8,view,8,0"
              "SUPER,9,view,9,0"

              # tag: move client to the tag and focus it
              # tagsilent: move client to the tag and not focus it
              "SUPER+SHIFT,1,tag,1,0"
              "SUPER+SHIFT,2,tag,2,0"
              "SUPER+SHIFT,3,tag,3,0"
              "SUPER+SHIFT,4,tag,4,0"
              "SUPER+SHIFT,5,tag,5,0"
              "SUPER+SHIFT,6,tag,6,0"
              "SUPER+SHIFT,7,tag,7,0"
              "SUPER+SHIFT,8,tag,8,0"
              "SUPER+SHIFT,9,tag,9,0"

              # monitor switch
              "SUPER,Comma,focusmon,left"
              "SUPER,Period,focusmon,right"
              "SUPER+SHIFT,Comma,tagmon,left"
              "SUPER+SHIFT,Period,tagmon,right"

              # movewin
              "SUPER+CTRL+SHIFT,Up,movewin,+0,-50"
              "SUPER+CTRL+SHIFT,Down,movewin,+0,+50"
              "SUPER+CTRL+SHIFT,Left,movewin,-50,+0"
              "SUPER+CTRL+SHIFT,Right,movewin,+50,+0"

              # resizewin
              "SUPER+CTRL,K,resizewin,+0,-50"
              "SUPER+CTRL,J,resizewin,+0,+50"
              "SUPER,H,resizewin,-50,+0"
              "SUPER,L,resizewin,+50,+0"

              "SUPER,Return,spawn,${terminalBin}"
              "SUPER,Z,spawn,${zoomerScript}"
              "SUPER,Escape,spawn,${noctaliaBin} msg panel-open control-center"
              "NONE,Menu,spawn,${noctaliaBin} msg panel-open launcher"
              "SUPER,R,spawn,${noctaliaBin} msg panel-open launcher"
              "SUPER,Q,spawn,${noctaliaBin} msg panel-open session"
              "NONE,Print,spawn,${noctaliaBin} msg screenshot-fullscreen pick"
              "CTRL,Print,spawn,${noctaliaBin} msg screenshot-region"
              "ALT,Print,spawn,${noctaliaBin} msg plugin noctalia/screen_recorder:service all start"
              "CTRL+ALT,Print,spawn,${noctaliaBin} msg plugin noctalia/screen_recorder:service all stop"
              "SUPER,O,spawn,${noctaliaBin} msg panel-open clipboard"
              "SUPER,Backslash,spawn,${noctaliaBin} msg notification-clear-active"
              "SUPER+SHIFT,Backslash,spawn,${noctaliaBin} msg notification-dnd-toggle"
              "NONE,XF86PowerOff,spawn,${noctaliaBin} msg panel-open session"
            ]
            ++ lib.optional config.programs.emacs.enable (
              let
                pkg = config.programs.emacs.finalPackage;
                bin = lib.getExe pkg;
                cmd =
                  if config.services.emacs.enable
                  then "${lib.getExe' pkg "emacsclient"} -nca ${bin}"
                  else bin;
              in "SUPER,E,spawn,${cmd}"
            );

          bindl = [
            "NONE,XF86Eject,spawn,eject -T"
            "NONE,XF86AudioRaiseVolume,spawn,${noctaliaBin} msg volume-up 5"
            "NONE,XF86AudioLowerVolume,spawn,${noctaliaBin} msg volume-down 5"
            "NONE,XF86AudioMute,spawn,${noctaliaBin} msg volume-mute"
            "NONE,XF86AudioMicMute,spawn,${noctaliaBin} msg mic-mute"
            "SUPER,Equal,spawn,${noctaliaBin} msg volume-up 5"
            "SUPER,Minus,spawn,${noctaliaBin} msg volume-down 5"
            "SUPER,Backspace,spawn,${noctaliaBin} msg volume-mute"
            "SUPER+CTRL,Backspace,spawn,${noctaliaBin} msg mic-mute"
            "NONE,XF86AudioNext,spawn,${noctaliaBin} msg media next"
            "NONE,XF86AudioPrev,spawn,${noctaliaBin} msg media previous"
            "NONE,XF86AudioPlay,spawn,${noctaliaBin} msg media toggle"
            "NONE,XF86AudioMedia,spawn,${noctaliaBin} msg media toggle"
            "SUPER+SHIFT,Equal,spawn,${noctaliaBin} msg media next"
            "SUPER+SHIFT,Minus,spawn,${noctaliaBin} msg media previous"
            "SUPER+SHIFT,Backspace,spawn,${noctaliaBin} msg media toggle"
            "NONE,XF86MonBrightnessUp,spawn,${noctaliaBin} msg brightness-up all 5"
            "NONE,XF86MonBrightnessDown,spawn,${noctaliaBin} msg brightness-down all 5"
          ];

          window_rule =
            [
              "is_term:1,is_named_scratchpad:1,width:840,height:560,app_id:terminal-scratchpad"
              "is_term:1,is_floating:1,width:840,height:560,app_id:terminal-floating"
              "no_swallow:1,app_id:wev"
              "is_floating:1,app_id:udiskie"
            ]
            ++ lib.optionals config.xdg.terminal-exec.enable (
              config.xdg.terminal-exec.settings
              |> lib.attrValues
              |> lib.concatLists
              |> lib.unique
              |> lib.map (
                file: let
                  name = lib.removeSuffix ".desktop" file;
                in "is_term:1,app_id:${name}"
              )
            );

          # layer rule
          layer_rule = [
            "animation_type_open:slide,layer_name:launcher"
            "animation_type_close:slide,layer_name:launcher"
          ];

          # Mouse Button Bindings
          # btn_left and btn_right can't bind NONE mod key
          mousebind = [
            "SUPER,btn_left,moveresize,curmove"
            "SUPER,btn_middle,togglemaximizescreen,0"
            "SUPER,btn_right,moveresize,curresize"
          ];

          # Axis Bindings
          axisbind = [
            "SUPER,Up,viewtoleft_have_client"
            "SUPER,Down,viewtoright_have_client"
          ];

          env = [
            "SDL_VIDEODRIVER,wayland"
            "CLUTTER_BACKEND,wayland"
            "QT_QPA_PLATFORM,wayland;xcb"
            "ELM_DISPLAY,wl"
            "MOZ_ENABLE_WAYLAND,1"
            "NO_AT_BRIDGE,1"
            "_JAVA_AWT_WM_NONREPARENTING,1"
            "AWT_TOOLKIT,MToolkit wmname LG3D"
          ];

          exec_once =
            [
              # For some reason it does not start correctly when enabling the
              # systemd integration.
              "systemctl --user reset-failed"
              "systemctl --user restart mango-session.target"
            ]
            ++ lib.optional (osConfig.services.keyd.enable or false) (lib.getExe' pkgs.keyd "keyd-application-mapper")
            ++ lib.optional (config.programs.noctalia.enable or false) (lib.getExe config.programs.noctalia.package);
        };
      };

      xdg.portal = {
        enable = true;
        config = {
          common = {
            default = ["gtk"];
            "org.freedesktop.impl.portal.Secret" =
              if config.services.gnome-keyring.enable
              then "gnome-keyring"
              else "none";
            "org.freedesktop.impl.portal.Inhibit" = "none";
          };
          mango = lib.mkIf cfg.enable {
            "org.freedesktop.impl.portal.ScreenCast" = "wlr";
            "org.freedesktop.impl.portal.Screenshot" = "wlr";
          };
        };
        extraPortals = [
          pkgs.xdg-desktop-portal-gtk
          pkgs.xdg-desktop-portal-wlr
        ];
      };

      # TODO: select window
      xdg.configFile."xdg-desktop-portal-wlr/config" = let
        iniFormat = pkgs.formats.ini {};
      in
        lib.mkIf config.xdg.portal.enable {
          source = iniFormat.generate "xdg-desktop-portal-wlr-config.ini" {
            screencast = {
              max_fps = 60;
              chooser_type = "simple";
              chooser_cmd = "${lib.getExe pkgs.slurp} -or -f 'Monitor: %o'";
            };
          };
        };

      services.gpg-agent.pinentry = {
        package = pkgs.pinentry-gnome3;
        program = "pinentry-gnome3";
      };

      services.gnome-keyring = {
        enable = true;
        components = [];
      };
    };
  };
}
