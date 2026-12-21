_: {
  flake.homeManagerModules.umbriel = {
    pkgs,
    lib,
    ...
  }: let
    # Named workspaces, ordered like AeroSpace's spaces except `games` replaces
    # the macOS-only `notes` slot. Umbriel keeps them alive even when empty.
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
          value = "workspace-switch ${name}";
        }
        {
          name = "Ctrl+Alt+Mod+Shift+${toString (i + 1)}";
          value = "column-move-to-workspace ${name}";
        }
      ])
      workspaceNames));
  in
    lib.mkIf pkgs.stdenv.hostPlatform.isLinux {
      home.packages = with pkgs; [
        kdePackages.breeze
        ddcutil
        playerctl
      ];

      # Luciole is the file manager: Mod+E opens it, and it handles
      # inode/directory.
      xdg.mimeApps.defaultApplications."inode/directory" = ["dev.noctalia.luciole.desktop"];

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

      # Catppuccin Mocha, so the terminal matches the shell and Umbriel.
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

      programs.umbriel = {
        enable = true;

        # Unlike niri, Umbriel replaces the built-in binds when this table is
        # set, so every bind that should survive is listed here.
        settings = {
          general = {
            autostart = [
              "noctalia"
              "1password --silent"
              "vesktop --start-minimized"
              "steam -silent"
            ];
            # niri only showed its hotkey overlay on demand.
            show_cheatsheet = false;
          };

          input = {
            keyboard = {
              layout = "us";
              numlock_toggle = true;
            };
            touchpad = {
              tap = true;
              natural_scroll = true;
            };
            mouse.accel_profile = "flat";
            cursor = {
              theme = "breeze_cursors";
              size = 24;
            };
          };

          layout = {
            gap = 6;
            extent_presets = [0.33333 0.5 0.66667];
            scrolling = {
              # New columns fill the whole width, as AeroSpace's h_tiles do.
              default_extent_fraction = 1.0;
              center_focused = "never";
            };
          };

          appearance = {
            # AeroSpace and niri draw no borders; keep the toolkit's own
            # decorations for dialogs.
            prefer_no_csd = false;
            border_width = 0;
            corner_radius = 0;
            shadow = {
              enabled = true;
              softness = 20;
              offset_x = 0;
              offset_y = 4;
            };
          };

          colors.shadow = "#00000066";

          # 144 Hz on the ultrawide (LG ULTRAWIDE on DP-1), same mode as the
          # old Hyprland config. The refresh rate must match `umbriel outputs`.
          output."DP-1" = {
            mode = "2560x1080@144";
            workspaces = workspaceNames;
          };

          window_rule =
            map (rule: {
              match.app_id = rule.match;
              default_workspace = rule.workspace;
            })
            appRules
            ++ [
              # Settings and pop-up dialogs stay floating, as in AeroSpace.
              {
                match.title = "[Ss]ettings|[Pp]references|[Ll]ittle [Zz]en";
                default_floating = true;
              }
              # The launcher is an overlay, not a tiled window.
              {
                match.app_id = "^vicinae$";
                default_floating = true;
              }
            ];

          keybinds =
            {
              # Terminal, launcher, hotkey help. These use plain Mod.
              "Mod+Return" = {
                action = "spawn ghostty";
                repeat = false;
              };
              "Mod+E" = {
                action = "spawn luciole";
                repeat = false;
              };
              "Mod+Space" = {
                action = "spawn vicinae vicinae://toggle";
                repeat = false;
              };
              "Mod+Shift+Slash" = {
                action = "cheatsheet-toggle";
                repeat = false;
              };

              # Focus movement (i3-style hjkl, as in AeroSpace).
              "Ctrl+Alt+Mod+H" = "window-focus-left";
              "Ctrl+Alt+Mod+J" = "window-focus-down";
              "Ctrl+Alt+Mod+K" = "window-focus-up";
              "Ctrl+Alt+Mod+L" = "window-focus-right";

              # Move the focused column or window.
              "Ctrl+Alt+Mod+Shift+H" = "column-move-left";
              "Ctrl+Alt+Mod+Shift+J" = "window-move-down";
              "Ctrl+Alt+Mod+Shift+K" = "window-move-up";
              "Ctrl+Alt+Mod+Shift+L" = "column-move-right";

              # Monitors.
              "Ctrl+Alt+Mod+Comma" = "output-focus-left";
              "Ctrl+Alt+Mod+Period" = "output-focus-right";
              "Ctrl+Alt+Mod+Shift+Comma" = "column-move-to-output-left";
              "Ctrl+Alt+Mod+Shift+Period" = "column-move-to-output-right";

              # Layout control.
              "Ctrl+Alt+Mod+Space" = {
                action = "window-toggle-fullscreen";
                repeat = false;
              };
              "Ctrl+Alt+Mod+F" = {
                action = "window-toggle-floating";
                repeat = false;
              };
              "Ctrl+Alt+Mod+B" = "window-cycle-primary-extent";
              "Ctrl+Alt+Mod+V" = {
                action = "window-toggle-maximize";
                repeat = false;
              };
              "Ctrl+Alt+Mod+E" = "window-set-primary-extent 1.0";
              "Ctrl+Alt+Mod+G" = "window-consume-from-right";
              "Ctrl+Alt+Mod+Shift+G" = "window-consume-or-expel-right";
              "Ctrl+Alt+Mod+Minus" = "window-modify-primary-extent -0.1";
              "Ctrl+Alt+Mod+Equal" = "window-modify-primary-extent 0.1";
              "Ctrl+Alt+Mod+Shift+Minus" = "window-modify-secondary-extent -0.1";
              "Ctrl+Alt+Mod+Shift+Equal" = "window-modify-secondary-extent 0.1";

              # Umbriel-only navigation, on plain Mod.
              "Mod+Left" = "window-focus-left";
              "Mod+Down" = "window-focus-down";
              "Mod+Up" = "window-focus-up";
              "Mod+Right" = "window-focus-right";
              "Mod+Tab" = "workspace-focus-last";
              "Mod+U" = "workspace-next";
              "Mod+I" = "workspace-previous";
              "Mod+Page_Down" = "workspace-next";
              "Mod+Page_Up" = "workspace-previous";

              # Windows.
              "Mod+Q" = {
                action = "window-close";
                repeat = false;
              };
              "Mod+W" = {
                action = "window-close";
                repeat = false;
              };
              "Alt+F4" = {
                action = "window-close";
                repeat = false;
              };
              "Mod+O" = {
                action = "overview-toggle";
                repeat = false;
              };

              # Media and brightness keys, routed through Noctalia so its OSDs
              # show. Brightness goes through DDC/CI for DP-1, configured in
              # modules/home/desktop/noctalia.nix.
              "XF86AudioRaiseVolume" = {
                action = "spawn noctalia msg volume-up";
                allow_when_locked = true;
              };
              "XF86AudioLowerVolume" = {
                action = "spawn noctalia msg volume-down";
                allow_when_locked = true;
              };
              "XF86AudioMute" = {
                action = "spawn noctalia msg volume-mute";
                allow_when_locked = true;
                repeat = false;
              };
              "XF86AudioMicMute" = {
                action = "spawn wpctl set-mute @DEFAULT_AUDIO_SOURCE@ toggle";
                allow_when_locked = true;
              };
              "XF86AudioPlay" = {
                action = "spawn noctalia msg media toggle";
                allow_when_locked = true;
                repeat = false;
              };
              "XF86AudioStop" = {
                action = "spawn noctalia msg media stop";
                allow_when_locked = true;
              };
              "XF86AudioPrev" = {
                action = "spawn noctalia msg media previous";
                allow_when_locked = true;
              };
              "XF86AudioNext" = {
                action = "spawn noctalia msg media next";
                allow_when_locked = true;
              };
              "XF86MonBrightnessUp" = {
                action = "spawn noctalia msg brightness-up";
                allow_when_locked = true;
              };
              "XF86MonBrightnessDown" = {
                action = "spawn noctalia msg brightness-down";
                allow_when_locked = true;
              };

              # Screenshots. Umbriel has no capture of its own, so these go
              # through Noctalia, which writes to the path set in
              # modules/home/desktop/noctalia.nix.
              "Mod+Shift+S" = {
                action = "spawn noctalia msg screenshot-region";
                repeat = false;
              };
              "Print" = {
                action = "spawn noctalia msg screenshot-region";
                repeat = false;
              };
              "Ctrl+Print" = {
                action = "spawn noctalia msg screenshot-fullscreen";
                repeat = false;
              };
              "Alt+Print" = {
                action = "spawn noctalia msg screenshot-window";
                repeat = false;
              };

              # Recording. The recorder bar widget does the same, without keys.
              "Mod+Shift+R" = {
                action = "spawn noctalia msg plugin noctalia/screen_recorder:service all toggle";
                repeat = false;
              };
              "Mod+Ctrl+R" = {
                action = "spawn noctalia msg plugin noctalia/screen_recorder:service all replay-toggle";
                repeat = false;
              };

              # Noctalia panels. Hyper+N opens the notification center; keyd
              # maps that to Ctrl+Alt+Mod+N.
              "Ctrl+Alt+Mod+N" = {
                action = "spawn noctalia msg panel-toggle control-center notifications";
                repeat = false;
              };

              # Leave the session.
              "Mod+Shift+E" = "session-quit skip-confirmation";
              "Mod+Escape" = {
                action = "shortcuts-inhibit-toggle";
                allow_when_inhibited = true;
                repeat = false;
              };
              "Mod+Shift+P" = "dpms-off";
            }
            // workspaceBinds;
        };
      };
    };
}
