_: {
  flake.homeManagerModules.niri = {
    pkgs,
    lib,
    ...
  }: let
    # Named workspaces in the same order as the AeroSpace spaces. Niri keeps
    # them alive even when they have no windows.
    workspaceNames = [
      "webui"
      "shell"
      "games"
      "comms"
      "music"
      "tasks"
      "email"
      "build"
    ];

    # Send installed apps to their workspace on open.
    appRules = [
      {
        match = "^(zen|zen-beta|zen-browser|app\\.zen_browser\\.zen)$";
        workspace = "webui";
      }
      {
        match = "^com\\.mitchellh\\.ghostty$";
        workspace = "shell";
      }
      {
        match = "^(vesktop|dev\\.vencord\\.vesktop)$";
        workspace = "comms";
      }
      {
        match = "^(steam|Steam)$";
        workspace = "games";
      }
      {
        match = "^(sonora|dev\\.nolight\\.sonora)$";
        workspace = "music";
      }
    ];

    # AeroSpace parity: hyper is Caps Lock, remapped to Ctrl+Alt+Super by keyd.
    # See modules/hosts/tiramisu/configuration.nix.
    workspaceBinds = lib.listToAttrs (lib.concatLists (lib.imap0 (i: name: [
        {
          name = "Ctrl+Alt+Mod+${toString (i + 1)}";
          value.focus-workspace = [name];
        }
        {
          name = "Ctrl+Alt+Mod+Shift+${toString (i + 1)}";
          value.move-column-to-workspace = {
            _args = [name];
            _props.focus = true;
          };
        }
      ])
      workspaceNames));
  in
    lib.mkIf pkgs.stdenv.hostPlatform.isLinux {
      home.packages = with pkgs; [
        kdePackages.breeze
        ddcutil
        nautilus
        playerctl
      ];

      # Papirus for GTK, Qt, and Noctalia (it reads the GTK icon theme).
      gtk = {
        enable = true;
        iconTheme = {
          name = "Papirus-Dark";
          package = pkgs.papirus-icon-theme;
        };
      };
      dconf.settings."org/gnome/desktop/interface".icon-theme = "Papirus-Dark";
      qt = {
        enable = true;
        platformTheme.name = "gtk3";
      };

      # Catppuccin Mocha, so the terminal matches the shell and niri.
      programs.ghostty = {
        enable = true;
        themes.catppuccin-mocha = {
          background = "1e1e2e";
          foreground = "cdd6f4";
          cursor-color = "f5e0dc";
          selection-background = "585b70";
          font-size = 10;
          selection-foreground = "cdd6f4";
          palette = [
            "0=#45475a"
            "1=#f38ba8"
            "2=#a6e3a1"
            "3=#f9e2af"
            "4=#89b4fa"
            "5=#f5c2e7"
            "6=#94e2d5"
            "7=#bac2de"
            "8=#585b70"
            "9=#f38ba8"
            "10=#a6e3a1"
            "11=#f9e2af"
            "12=#89b4fa"
            "13=#f5c2e7"
            "14=#94e2d5"
            "15=#a6adc8"
          ];
        };
        settings = {
          theme = "catppuccin-mocha";
          "font-family" = "Maple Mono NF";
          "font-size" = 10;
          "window-padding-x" = 10;
          "window-padding-y" = 8;
          "background-opacity" = 0.92;
          "cursor-style" = "block";
          "mouse-hide-while-typing" = "true";
          "copy-on-select" = "clipboard";
          "confirm-close-surface" = "false";
        };
      };

      wayland.windowManager.niri = {
        enable = true;
        settings = {
          input = {
            keyboard = {
              xkb.layout = "us";
              numlock = {};
            };
            touchpad = {
              tap = {};
              natural-scroll = {};
            };
            mouse.accel-profile = "flat";
          };

          cursor = {
            xcursor-theme = "breeze_cursors";
            xcursor-size = 24;
          };

          layout = {
            gaps = 6;
            center-focused-column = "never";
            preset-column-widths._children = [
              {proportion = 0.33333;}
              {proportion = 0.5;}
              {proportion = 0.66667;}
            ];
            # New columns fill the whole width, as AeroSpace's h_tiles do.
            default-column-width.proportion = 1.0;

            # AeroSpace has no window borders.
            focus-ring.off = {};
            border.off = {};
            shadow = {
              on = {};
              softness = 20;
              spread = 2;
              offset._props = {
                x = 0;
                y = 4;
              };
              color = "#00000066";
            };
          };

          # 144 Hz on the ultrawide (LG ULTRAWIDE on DP-1), same mode as the
          # old Hyprland config. The refresh rate must match `niri msg outputs`.
          _children =
            [
              {
                output = {
                  _args = ["DP-1"];
                  mode = "2560x1080@144.001";
                };
              }
            ]
            ++ map (name: {workspace._args = [name];}) workspaceNames
            ++ map (rule: {
              window-rule = {
                match._props.app-id = rule.match;
                open-on-workspace = rule.workspace;
              };
            })
            appRules
            ++ [
              # Settings and pop-up dialogs stay floating, as in AeroSpace.
              {
                window-rule = {
                  match._props.title = "(?i)(settings|preferences|little zen)";
                  open-floating = true;
                };
              }
              # The launcher is an overlay, not a tiled window.
              {
                window-rule = {
                  match._props.app-id = "^vicinae$";
                  open-floating = true;
                };
              }
              # Both start in the background: 1Password stays in the tray,
              # Vesktop opens minimized.
              {spawn-at-startup._args = ["1password" "--silent"];}
              {spawn-at-startup._args = ["vesktop" "--start-minimized"];}
              {spawn-at-startup._args = ["steam" "-silent"];}
            ];

          # Resolve noctalia from PATH so the extraPackages wrapper, with
          # gpu-screen-recorder and slurp, is the one that runs.
          spawn-at-startup._args = ["noctalia"];

          screenshot-path = "~/Pictures/Screenshots/Screenshot from %Y-%m-%d %H-%M-%S.png";

          hotkey-overlay.skip-at-startup = {};

          binds =
            {
              # Terminal, launcher, hotkey help. These use plain Mod.
              "Mod+Return".spawn = ["ghostty"];
              "Mod+E".spawn = ["nautilus"];
              "Mod+Space".spawn-sh = ["vicinae vicinae://toggle"];
              "Mod+Shift+Slash".show-hotkey-overlay = {};

              # Bare Meta opens the control center. This fires on the Mod press
              # itself, so it also runs before every other Mod chord.
              "Super_L".spawn-sh = ["noctalia msg panel-toggle control-center home"];
              "Super_R".spawn-sh = ["noctalia msg panel-toggle control-center home"];

              # Focus movement (i3-style hjkl, as in AeroSpace).
              "Ctrl+Alt+Mod+H".focus-column-left = {};
              "Ctrl+Alt+Mod+J".focus-window-down = {};
              "Ctrl+Alt+Mod+K".focus-window-up = {};
              "Ctrl+Alt+Mod+L".focus-column-right = {};

              # Move the focused column or window.
              "Ctrl+Alt+Mod+Shift+H".move-column-left = {};
              "Ctrl+Alt+Mod+Shift+J".move-window-down = {};
              "Ctrl+Alt+Mod+Shift+K".move-window-up = {};
              "Ctrl+Alt+Mod+Shift+L".move-column-right = {};

              # Monitors.
              "Ctrl+Alt+Mod+Comma".focus-monitor-left = {};
              "Ctrl+Alt+Mod+Period".focus-monitor-right = {};
              "Ctrl+Alt+Mod+Shift+Comma".move-column-to-monitor-left = {};
              "Ctrl+Alt+Mod+Shift+Period".move-column-to-monitor-right = {};

              # Layout control.
              "Ctrl+Alt+Mod+Space".fullscreen-window = {};
              "Ctrl+Alt+Mod+F".toggle-window-floating = {};
              "Ctrl+Alt+Mod+B".switch-preset-column-width = {};
              "Ctrl+Alt+Mod+V".maximize-column = {};
              "Ctrl+Alt+Mod+E".expand-column-to-available-width = {};
              "Ctrl+Alt+Mod+G".consume-window-into-column = {};
              "Ctrl+Alt+Mod+Shift+G".expel-window-from-column = {};
              "Ctrl+Alt+Mod+Minus".set-column-width = ["-10%"];
              "Ctrl+Alt+Mod+Equal".set-column-width = ["+10%"];
              "Ctrl+Alt+Mod+Shift+Minus".set-window-height = ["-10%"];
              "Ctrl+Alt+Mod+Shift+Equal".set-window-height = ["+10%"];

              # niri-only navigation, on plain Mod.
              "Mod+Left".focus-column-left = {};
              "Mod+Down".focus-window-down = {};
              "Mod+Up".focus-window-up = {};
              "Mod+Right".focus-column-right = {};
              "Mod+Tab".focus-workspace-previous = {};
              "Mod+U".focus-workspace-down = {};
              "Mod+I".focus-workspace-up = {};
              "Mod+Page_Down".focus-workspace-down = {};
              "Mod+Page_Up".focus-workspace-up = {};

              # Windows.
              "Mod+Q".close-window = {};
              "Mod+W".close-window = {};
              "Alt+F4".close-window = {};
              "Mod+O".toggle-overview = {};

              # Media and brightness keys.
              "XF86AudioRaiseVolume" = {
                _props.allow-when-locked = true;
                spawn-sh = ["wpctl set-volume @DEFAULT_AUDIO_SINK@ 0.05+ -l 1.0"];
              };
              "XF86AudioLowerVolume" = {
                _props.allow-when-locked = true;
                spawn-sh = ["wpctl set-volume @DEFAULT_AUDIO_SINK@ 0.05-"];
              };
              "XF86AudioMute" = {
                _props.allow-when-locked = true;
                spawn-sh = ["wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle"];
              };
              "XF86AudioMicMute" = {
                _props.allow-when-locked = true;
                spawn-sh = ["wpctl set-mute @DEFAULT_AUDIO_SOURCE@ toggle"];
              };
              "XF86AudioPlay" = {
                _props.allow-when-locked = true;
                spawn-sh = ["playerctl play-pause"];
              };
              "XF86AudioStop" = {
                _props.allow-when-locked = true;
                spawn-sh = ["playerctl stop"];
              };
              "XF86AudioPrev" = {
                _props.allow-when-locked = true;
                spawn-sh = ["playerctl previous"];
              };
              "XF86AudioNext" = {
                _props.allow-when-locked = true;
                spawn-sh = ["playerctl next"];
              };
              "XF86MonBrightnessUp" = {
                _props.allow-when-locked = true;
                spawn = ["ddcutil" "setvcp" "10" "+" "10"];
              };
              "XF86MonBrightnessDown" = {
                _props.allow-when-locked = true;
                spawn = ["ddcutil" "setvcp" "10" "-" "10"];
              };

              # Screenshots.
              "Mod+Shift+S".screenshot = {};
              "Print".screenshot = {};
              "Ctrl+Print".screenshot-screen = {};
              "Alt+Print".screenshot-window = {};

              # Recording. The recorder bar widget does the same, without keys.
              "Mod+Shift+R".spawn-sh = ["noctalia msg plugin noctalia/screen_recorder:service all toggle"];
              "Mod+Ctrl+R".spawn-sh = ["noctalia msg plugin noctalia/screen_recorder:service all replay-toggle"];

              # Noctalia panels. Hyper+N opens the notification center.
              "Ctrl+Alt+Mod+N".spawn-sh = ["noctalia msg panel-toggle control-center notifications"];

              # Leave the session.
              "Mod+Shift+E".quit = {};
              "Mod+Escape" = {
                _props.allow-inhibiting = false;
                toggle-keyboard-shortcuts-inhibit = {};
              };
              "Mod+Shift+P".power-off-monitors = {};
            }
            // workspaceBinds;
        };
      };
    };
}
