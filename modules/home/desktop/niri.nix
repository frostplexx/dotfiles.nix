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
      "notes"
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
        match = "^(sonora|dev\\.nolight\\.sonora)$";
        workspace = "music";
      }
    ];

    workspaceBinds = lib.concatStringsSep "\n" (lib.imap0 (i: name: ''
        Mod+${toString (i + 1)} { focus-workspace "${name}"; }
        Mod+Shift+${toString (i + 1)} { move-column-to-workspace "${name}" focus=true; }
      '')
      workspaceNames);

    workspaceRules = lib.concatStringsSep "\n" (map (rule: ''
        window-rule {
            match app-id=r#"${rule.match}"#
            open-on-workspace "${rule.workspace}"
        }
      '')
      appRules);
  in
    lib.mkIf pkgs.stdenv.hostPlatform.isLinux {
      home.packages = with pkgs; [
        brightnessctl
        nautilus
        playerctl
        xwayland-satellite
      ];

      # Catppuccin Mocha, so the terminal matches the shell and niri.
      programs.ghostty = {
        enable = true;
        themes.catppuccin-mocha = {
          background = "1e1e2e";
          foreground = "cdd6f4";
          cursor-color = "f5e0dc";
          selection-background = "585b70";
          font-size = 12;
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
          "font-size" = 12;
          "window-padding-x" = 10;
          "window-padding-y" = 8;
          "background-opacity" = 0.92;
          "cursor-style" = "block";
          "mouse-hide-while-typing" = "true";
          "copy-on-select" = "clipboard";
          "confirm-close-surface" = "false";
        };
      };

      xdg.configFile."niri/config.kdl".text = ''
        input {
            keyboard {
                xkb {
                    layout "us"
                }
                numlock
            }
            touchpad {
                tap
                natural-scroll
            }
            mouse {
                accel-profile "flat"
            }
        }

        // 144 Hz on the ultrawide, same mode as the old Hyprland config.
        output "DP-2" {
            mode "2560x1080@144.001"
        }

        layout {
            gaps 6
            center-focused-column "never"

            preset-column-widths {
                proportion 0.33333
                proportion 0.5
                proportion 0.66667
            }
            default-column-width { proportion 0.5; }

            focus-ring {
                width 2
                active-color "#89b4fa"
                inactive-color "#45475a"
            }
            border {
                off
            }
            shadow {
                on
                softness 20
                spread 2
                offset x=0 y=4
                color "#00000066"
            }
        }

        ${lib.concatStringsSep "\n" (map (name: ''workspace "${name}"'') workspaceNames)}

        spawn-at-startup "${pkgs.noctalia}/bin/noctalia"

        screenshot-path "~/Pictures/Screenshots/Screenshot from %Y-%m-%d %H-%M-%S.png"

        ${workspaceRules}

        // Settings and pop-up dialogs stay floating, as in the AeroSpace config.
        window-rule {
            match title=r#"(?i)(settings|preferences|little zen)"#
            open-floating true
        }

        // The launcher is an overlay, not a tiled window.
        window-rule {
            match app-id=r#"^vicinae$"#
            open-floating true
        }

        hotkey-overlay {
            skip-at-startup
        }

        binds {
            // Terminal, launcher, hotkey help.
            Mod+Return { spawn "ghostty"; }
            Mod+D { spawn-sh "vicinae vicinae://toggle"; }
            Mod+Space { spawn-sh "vicinae vicinae://toggle"; }
            Mod+Shift+Slash { show-hotkey-overlay; }

            // Focus movement (i3-style hjkl, as in AeroSpace).
            Mod+H { focus-column-left; }
            Mod+J { focus-window-down; }
            Mod+K { focus-window-up; }
            Mod+L { focus-column-right; }
            Mod+Left { focus-column-left; }
            Mod+Down { focus-window-down; }
            Mod+Up { focus-window-up; }
            Mod+Right { focus-column-right; }

            // Move the focused column or window.
            Mod+Shift+H { move-column-left; }
            Mod+Shift+J { move-window-down; }
            Mod+Shift+K { move-window-up; }
            Mod+Shift+L { move-column-right; }

            // Monitors.
            Mod+Comma { focus-monitor-left; }
            Mod+Period { focus-monitor-right; }
            Mod+Shift+Comma { move-column-to-monitor-left; }
            Mod+Shift+Period { move-column-to-monitor-right; }

            // Layout control.
            Mod+F { toggle-window-floating; }
            Mod+B { switch-preset-column-width; }
            Mod+V { maximize-column; }
            Mod+E { expand-column-to-available-width; }
            Mod+G { consume-window-into-column; }
            Mod+Shift+G { expel-window-from-column; }
            Mod+Minus { set-column-width "-10%"; }
            Mod+Equal { set-column-width "+10%"; }

            // Workspaces: Mod+1..8 focus, Mod+Shift+1..8 move and follow.
            ${workspaceBinds}
            Mod+Tab { focus-workspace-previous; }
            Mod+U { focus-workspace-down; }
            Mod+I { focus-workspace-up; }
            Mod+Page_Down { focus-workspace-down; }
            Mod+Page_Up { focus-workspace-up; }

            // Windows.
            Mod+Q { close-window; }
            Mod+W { close-window; }
            Alt+F4 { close-window; }
            Mod+O { toggle-overview; }

            // Media and brightness keys.
            XF86AudioRaiseVolume allow-when-locked=true { spawn-sh "wpctl set-volume @DEFAULT_AUDIO_SINK@ 0.05+ -l 1.0"; }
            XF86AudioLowerVolume allow-when-locked=true { spawn-sh "wpctl set-volume @DEFAULT_AUDIO_SINK@ 0.05-"; }
            XF86AudioMute allow-when-locked=true { spawn-sh "wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle"; }
            XF86AudioMicMute allow-when-locked=true { spawn-sh "wpctl set-mute @DEFAULT_AUDIO_SOURCE@ toggle"; }
            XF86AudioPlay allow-when-locked=true { spawn-sh "playerctl play-pause"; }
            XF86AudioStop allow-when-locked=true { spawn-sh "playerctl stop"; }
            XF86AudioPrev allow-when-locked=true { spawn-sh "playerctl previous"; }
            XF86AudioNext allow-when-locked=true { spawn-sh "playerctl next"; }
            XF86MonBrightnessUp allow-when-locked=true { spawn "brightnessctl" "--class=backlight" "set" "+10%"; }
            XF86MonBrightnessDown allow-when-locked=true { spawn "brightnessctl" "--class=backlight" "set" "10%-"; }

            // Screenshots.
            Print { screenshot; }
            Ctrl+Print { screenshot-screen; }
            Alt+Print { screenshot-window; }

            // Leave the session.
            Mod+Shift+E { quit; }
            Mod+Escape allow-inhibiting=false { toggle-keyboard-shortcuts-inhibit; }
            Mod+Shift+P { power-off-monitors; }
        }
      '';
    };
}
