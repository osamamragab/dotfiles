{inputs, ...}: {
  flake-file = {
    inputs = {
      noctalia = {
        url = "github:noctalia-dev/noctalia/cachix";
        inputs.nixpkgs.autoFollow = false;
      };
      noctalia-greeter = {
        url = "github:noctalia-dev/noctalia-greeter/cachix";
        inputs.nixpkgs.autoFollow = false;
      };
      noctalia-plugins = {
        url = "github:noctalia-dev/official-plugins";
        flake = false;
      };
    };
    nixConfig = {
      extra-substituters = ["https://noctalia.cachix.org"];
      extra-trusted-public-keys = ["noctalia.cachix.org-1:pCOR47nnMEo5thcxNDtzWpOxNFQsBRglJzxWPp3dkU4="];
    };
  };

  den.aspects.applications.wayland.noctalia = let
    getHomeManagerConfig = {
      lib,
      config,
    }:
      config.home-manager.users
      |> lib.filterAttrs (_: u: u.programs.noctalia.enable or false)
      |> lib.attrNames
      |> lib.head
      |> (name: config.home-manager.users.${name});
  in {
    greeter = {
      nixos = {
        lib,
        config,
        host,
        ...
      }: let
        hm = getHomeManagerConfig {inherit lib config;};
        cfg = hm.programs.noctalia;
      in {
        imports = [inputs.noctalia-greeter.nixosModules.default];

        services.displayManager.noctalia-greeter = {
          enable = true;
          greeter-args = "";
          settings = {
            cursor = lib.mkIf (hm.stylix.cursor != null) {
              path = lib.toString hm.stylix.cursor.package;
              size = hm.stylix.cursor.size;
              theme = hm.stylix.cursor.name;
            };
            keyboard =
              host.settings.desktop.keyboard
              |> lib.filterAttrs (_: v: v != "");
            idle.timeout = cfg.settings.idle.behavior.lock.timeout;
            appearance.hide_logo = true;
          };
        };
      };

      homeManager = {
        lib,
        config,
        ...
      }: {
        programs.noctalia.settings.shell.greeter_sync = lib.mkIf config.programs.noctalia.enable {
          auto_sync = true;
          privilege_command = "pkexec";
        };
      };
    };

    nixos = {
      lib,
      config,
      ...
    }: let
      hm = getHomeManagerConfig {inherit lib config;};
      cfg = hm.programs.noctalia;
    in {
      programs.gpu-screen-recorder.enable = cfg.settings.plugins.enabled |> lib.elem "noctalia/screen_recorder";
    };

    homeManager = {
      pkgs,
      lib,
      host,
      config,
      osConfig ? null,
      ...
    }: let
      cfg = config.programs.noctalia;
      plugins = cfg.settings.plugins.enabled;
    in {
      imports = [inputs.noctalia.homeModules.default];

      programs.noctalia = {
        enable = true;
        extraPackages =
          lib.optional cfg.settings.brightness.enable_ddcutil pkgs.ddcutil
          ++ lib.optional (lib.elem "noctalia/bongocat" plugins) pkgs.evtest
          ++ lib.optional (lib.elem "noctalia/screen_recorder" plugins) pkgs.gpu-screen-recorder;
        settings = {
          desktop_widgets.enabled = false;
          nightlight.enabled = true;
          location = {
            auto_locate = false;
            address = host.settings.core.locale.location;
          };
          theme = {
            mode = "dark";
            wallpaper_scheme = "soft";
          };
          audio = {
            enable_sounds = true;
            enable_overdrive = true;
            sound_volume = 1.0;
          };
          dock = {
            enabled = false;
            reserve_space = false;
            show_dots = true;
            smart_auto_hide = true;
            launcher_position = "end";
          };
          shell = {
            clipboard_auto_paste = "ctrl_shift_v";
            date_format = "%A, %F";
            polkit_agent = true;
            shadow.alpha = 0.15;
            panel = {
              open_near_click_control_center = true;
              open_near_click_session = true;
              transparency_mode = "solid";
            };
            session = {
              grid = false;
              actions = [
                {
                  action = "lock";
                  shortcut = "l";
                }
                {
                  action = "logout";
                  shortcut = "q";
                }
                {
                  action = "lock_and_suspend";
                  shortcut = "s";
                }
                {
                  action = "reboot";
                  shortcut = "r";
                  variant = "destructive";
                }
                {
                  action = "shutdown";
                  shortcut = "d";
                  variant = "destructive";
                }
              ];
            };
            screenshot = {
              confirm_region = true;
              directory = "${config.xdg.userDirs.pictures}/screenshots";
              filename_pattern = "screenshot_%Y%m%d-%H%M%S";
            };
            launcher = {
              auto_paste = "ctrl_shift_v";
              sort_by_usage = true;
              provider_prefix = "/";
              fetch_exchange_rates = false;
              providers.calculator.prefix = "=";
              dmenu.entry = {
                passmenu = lib.mkIf config.programs.password-store.enable {
                  label = "Passwords";
                  glyph = "lock";
                  prefix = "pass";
                  global = false;
                  freeform = false;
                  command = " pass menu -l";
                  exec = "pass menu {selection}";
                };
                power-profiles = let
                  ppcBin = lib.getExe' pkgs.power-profiles-daemon "powerprofilesctl";
                in
                  lib.mkIf (osConfig.services.power-profiles-daemon.enable or false) {
                    label = "Power Profiles";
                    glyph = "bolt";
                    prefix = "power";
                    global = false;
                    freeform = false;
                    command = "${ppcBin} list | sed -n 's/^\\(\\s\\|\\*\\)\\s\\(.*\\):$/\\2/p'";
                    exec = "${ppcBin} set '{selection}'";
                  };
                display-profiles = let
                  kanshiBin = lib.getExe' config.services.kanshi.package "kanshictl";
                  profiles =
                    host.settings.desktop.monitors.profiles
                    |> lib.attrNames
                    |> lib.concatStringsSep "\\n";
                in
                  lib.mkIf config.services.kanshi.enable {
                    label = "Display Profiles";
                    glyph = "device-desktop";
                    prefix = "disp";
                    global = false;
                    freeform = false;

                    command = "printf '${profiles}'";
                    exec = "${kanshiBin} switch '{selection}'";
                  };
              };
            };
          };
          osd.position_vertical = "top_right";
          wallpaper = {
            enabled = true;
            fill_mode = "stretch";
            fill_color = "surface";
            directory = "${config.xdg.userDirs.pictures}/wallpapers";
          };
          keybinds = {
            cancel = ["Escape" "Ctrl+c"];
            down = ["Down" "Ctrl+j"];
            left = ["Left" "Ctrl+h"];
            right = ["Right" "Ctrl+l"];
            tab_next = ["Tab" "Ctrl+n"];
            tab_previous = ["Shift+ISO_Left_Tab" "Ctrl+p"];
            up = ["Up" "Ctrl+k"];
          };
          idle = {
            pre_action_fade_seconds = 10;
            behavior = {
              lock = {
                enabled = lib.mkDefault true;
                action = "lock";
                timeout = 10 * 60;
              };
              screen-off = {
                enabled = lib.mkDefault true;
                action = "screen_off";
                timeout = 15 * 60;
              };
              suspend = {
                enabled = lib.mkDefault true;
                action = "suspend";
                timeout = 20 * 60;
                lock_before_suspend = true;
              };
            };
          };
          battery.warning_threshold = 20;
          brightness = {
            enable_ddcutil = true;
            sync_all_monitors = true;
          };
          widget = {
            volume.show_label = false;
            network.show_label = false;
            bluetooth.show_label = false;
            launcher.glyph = "ankh";
            cat = {
              type = "noctalia/bongocat:cat";
              tappy_mode = true;
              audio_spectrum = true;
              use_mpris_filter = true;
              executable_path = lib.getExe pkgs.evtest;
            };
            clock = {
              anchor = true;
              format = "{:%a %H:%M}";
              tooltip_format = "{:%d %b (W%U)}";
              capsule_radius = 4;
              capsule_padding = 10;
            };
            battery = {
              device = "auto";
              warning_color = "error";
            };
            media = {
              scale = 0.8;
              hide_when_no_media = true;
              title_scroll = "on_hover";
            };
            privacy = {
              hide_inactive = true;
              active_color = "error";
            };
            tray.drawer = true;
            recorder.type = "noctalia/screen_recorder:recorder";
            workspaces = {
              capsule_radius = 4;
              capsule_padding = 6;
              empty_color = "on_surface";
              focused_color = "hover";
              hide_when_empty = true;
              labels_only_when_occupied = true;
              occupied_color = "on_surface";
              style = "minimal";
            };
          };
          plugins = {
            auto_update = "none";
            source = [
              {
                enabled = true;
                name = "official";
                kind = "path";
                location = inputs.noctalia-plugins;
              }
            ];
            enabled = [
              "noctalia/bongocat"
              "noctalia/screen_recorder"
            ];
          };
          plugin_settings = {
            "noctalia/screen_recorder" = {
              directory = "${config.xdg.userDirs.videos}/recordings";
              filename_pattern = "recording_%Y%m%d_%H%M%S";
              hide_inactive = false;
            };
          };
          bar.default = {
            capsule = true;
            concave_edge_corners = false;
            font_weight = 700;
            margin_ends = 0;
            radius = 0;
            capsule_padding = 6;
            start = [
              "launcher"
              "workspaces"
            ];
            center = [
              "clock"
              "privacy"
            ];
            end = [
              "group:g4"
              "group:g3"
              "group:g2"
              "group:g1"
            ];
            capsule_group = [
              {
                id = "g1";
                members = [
                  "clipboard"
                  "screenshot"
                  "recorder"
                  "control-center"
                ];
              }
              {
                id = "g2";
                members = [
                  "network"
                  "bluetooth"
                  "volume"
                  "battery"
                ];
              }
              {
                id = "g3";
                members = [
                  "notifications"
                  "tray"
                ];
              }
              {
                id = "g4";
                members = [
                  "media"
                  "cat"
                ];
              }
            ];
          };
          lockscreen = {
            blur_intensity = 0.0;
            tint_intensity = 0.3;
          };
          lockscreen_widgets = {
            enabled = true;
            grid = {
              cell_size = 8;
              major_interval = 4;
              visible = true;
            };
            widget = let
              topMargin = 72.0;
              bottomMargin = 80.0;
              stack = [
                {
                  name = "clock-date";
                  place = "top";
                  gap = 0.0;
                  type = "clock";
                  box_width = 300.0;
                  box_height = 40.0;
                  settings = {
                    format = "{:%A, %B %e}";
                    shadow = true;
                    background = false;
                  };
                }
                {
                  name = "clock-time";
                  place = "top";
                  gap = 6.0;
                  type = "clock";
                  box_width = 520.0;
                  box_height = 120.0;
                  settings = {
                    format = "{:%H:%M}";
                    shadow = true;
                    background = false;
                  };
                }
                {
                  name = "login-box";
                  place = "bottom";
                  gap = 0.0;
                  type = "login_box";
                  box_width = 400.0;
                  box_height = 70.0;
                  settings = {
                    layout = "compact";
                    shadow = true;
                    show_caps_lock = true;
                    show_login_button = true;
                    show_keyboard_layout = true;
                    center_password_text = false;
                  };
                }
              ];
              mkWidgetsForOutput = output: let
                dims = lib.splitString "x" output.mode;
                physWidth = lib.toInt (lib.elemAt dims 0);
                physHeight = lib.toInt (lib.elemAt dims 1);
                scale = output.scale or 1.0;
                logicalWidth = physWidth / scale;
                logicalHeight = physHeight / scale;
                group = place: stack |> lib.filter (w: w.place == place);
                mk = w: cy:
                  lib.nameValuePair "${w.name}@${output.criteria}" (
                    lib.removeAttrs w ["name" "place" "gap"]
                    // {
                      output = output.criteria;
                      cx = logicalWidth / 2.0;
                      inherit cy;
                    }
                  );
                top =
                  (group "top")
                  |> lib.foldl'
                  (acc: w: {
                    y = acc.y + w.gap + w.box_height;
                    items = acc.items ++ [(mk w (acc.y + w.gap + w.box_height / 2.0))];
                  })
                  {
                    y = topMargin;
                    items = [];
                  };
                bottom =
                  group "bottom"
                  |> lib.reverseList
                  |> lib.foldl'
                  (acc: w: {
                    y = acc.y - w.box_height - w.gap;
                    items = acc.items ++ [(mk w (acc.y - w.box_height / 2.0))];
                  })
                  {
                    y = logicalHeight - bottomMargin;
                    items = [];
                  };
                center =
                  group "center"
                  |> lib.map (w: mk w (logicalHeight / 2.0));
              in
                lib.listToAttrs (top.items ++ bottom.items ++ center);
            in
              host.settings.desktop.monitors.outputs
              |> lib.mapAttrsToList (criteria: spec: {
                inherit criteria;
                inherit (spec) mode scale;
              })
              |> lib.foldl' (acc: output: acc // (mkWidgetsForOutput output)) {};
          };
        };
      };
    };
  };
}
