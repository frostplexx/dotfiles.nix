_: {
  flake.homeManagerModules.noctalia = {
    pkgs,
    inputs,
    ...
  }: let
    # Storm at sea with a foreground wave and a distant ship.
    wallpaperSrc = pkgs.fetchurl {
      url = "https://media.githubusercontent.com/media/frostplexx/dotfiles-assets.nix/refs/heads/main/wallpapers/the-star-catppuccin-mocha.png";
      hash = "sha256-Ul6hz07CkQIJDVmyb9z2+3YrOr/VYCQauW1j2i0uMZg=";
    };

    # The picker needs a folder, not a single file.
    wallpaperDir = pkgs.runCommandLocal "noctalia-wallpapers" {} ''
      mkdir -p $out
      ln -s ${wallpaperSrc} $out/the-star-catppuccin-mocha.png
    '';

    # GitHub profile picture, used as the shell avatar.
    avatar = pkgs.fetchurl {
      url = "https://github.com/frostplexx.png?size=460";
      hash = "sha256-lZkB/iOQb6Gkoc1dXQHKINrL8FkL+QrL5VZ5EGKZSXY=";
    };
  in {
    programs.noctalia = {
      extraPackages = [
        pkgs.gpu-screen-recorder
        pkgs.slurp
      ];
      enable = true;
      systemd.enable = true;
      settings = {
        plugins = {
          enabled = [
            "noctalia/screen_recorder"
          ];
          # An explicit source list replaces the defaults, so both plugin
          # repositories are pinned here.
          source = [
            {
              name = "official";
              kind = "path";
              location = "${inputs.noctalia-plugins}";
              enabled = true;
            }
            {
              name = "community";
              kind = "path";
              location = "${inputs.noctalia-community-plugins}";
              enabled = true;
            }
          ];
        };

        plugin_settings."noctalia/screen_recorder".hide_inactive = true;

        audio.colorize_icons = true;

        battery.device."/org/freedesktop/UPower/devices/battery_hidpp_battery_0".warning_threshold = 25;

        # The LG ULTRAWIDE has no kernel backlight device, so brightness goes
        # through DDC/CI on /dev/i2c-3 (DP-1).
        brightness = {
          enable_ddcutil = true;
          monitor."DP-1".backend = "ddcutil";
        };

        bar.default = {
          background_opacity = 1.0;
          capsule = true;
          capsule_border_width = 0;
          # Two capsule groups. g1 holds the system widgets, g2 the
          # control-center button and the clock.
          capsule_group = [
            {
              accordion = true;
              accordion_direction = "end";
              border_width = 0;
              enabled = true;
              fill = "surface_container";
              id = "g1";
              members = [
                "cpu"
                "ram"
                "temp"
              ];
              opacity = 1.0;
              padding = 7;
            }
            {
              accordion = false;
              accordion_direction = "end";
              border_width = 0;
              enabled = true;
              fill = "surface_container";
              id = "g2";
              members = [
                "control-center"
                "clock"
              ];
              opacity = 1.0;
              padding = 3;
              widget_spacing = 3;
            }
          ];
          capsule_padding = 7;
          capsule_thickness = 0.7;
          center = ["audio_visualizer"];
          compositor_blur = false;
          concave_edge_corners = true;
          end = [
            "recorder"
            "group:g1"
            "tray"
          ];
          font_family = "Maple Mono NF";
          margin_edge = 0;
          margin_ends = "0%";
          padding = 7;
          position = "left";
          radius = 0;
          radius_bottom_right = 10;
          radius_top_right = 10;
          shadow = false;
          start = [
            "group:g2"
            "workspaces"
          ];
          thickness = 35;
          widget_spacing = 10;
        };

        control_center = {
          hidden_tabs = [
            "weather"
            "calendar"
          ];
          show_avatar_border = false;
          show_session_button = false;
          calendar.show_events_card = false;
          media.show_visualizer = false;
        };

        location.auto_locate = true;

        lockscreen = {
          blurred_desktop = true;
          transition = ["pixel"];
        };

        notification.position = "top_center";

        shell = {
          avatar_path = "${avatar}";
          animation.speed = 2.0;
          button_borders = false;
          card_borders = false;
          corner_radius_scale = 1.5;
          font_family = "Maple Mono NF";
          greeter_sync.auto_sync = true;
          input_borders = false;
          panel = {
            border_width = 0;
            launcher_position = "auto";
            # Polkit prompts float at screen center instead of hanging off the bar.
            polkit_placement = "floating";
            polkit_position = "center";
            transparency_mode = "glass";
          };
          polkit_agent = true;
          polkit_colorize_icons = true;
          popup_borders = false;
          settings_show_advanced = true;
          # niri's screenshot-path moved here: Umbriel has no capture of its
          # own, so the region/screen/window binds drive Noctalia.
          screenshot = {
            directory = "~/Pictures/Screenshots";
            filename_pattern = "Screenshot from %Y-%m-%d %H-%M-%S";
            append_mode_suffix = false;
            format = "png";
          };
        };

        theme = {
          mode = "dark";
          source = "builtin";
          builtin = "Catppuccin";
          templates.builtin_ids = [
            "btop"
            "cava"
            "gtk3"
            "gtk4"
            "ghostty"
            "luciole"
          ];
        };

        wallpaper = {
          enabled = true;
          fill_mode = "crop";
          directory = "${wallpaperDir}";
          default.path = "${wallpaperDir}/the-star-catppuccin-mocha.png";
        };

        widget = {
          audio_visualizer = {
            capsule = false;
            width = 100;
            actions.left = "panel-toggle control-center media";
          };
          clock.actions.left = "panel-toggle control-center notifications";
          "control-center" = {
            custom_label = "󱄅";
            scale = 1.5;
            show_glyph = false;
          };
          cpu = {
            font_family = "Maple Mono NF";
            font_scale = 0.95;
          };
          ram = {
            font_family = "Maple Mono NF";
            font_scale = 0.97;
            label_show_units = false;
          };
          temp.label_show_units = false;
          workspaces = {
            style = "focus_hint";
            label_source = "name";
            max_label_chars = 2;
            show_labels = false;
          };
          recorder.type = "noctalia/screen_recorder:recorder";
        };
      };
    };
  };
}
