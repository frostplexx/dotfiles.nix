_: {
  flake.homeManagerModules.noctalia = {
    pkgs,
    inputs,
    ...
  }: let
    # Storm at sea with a foreground wave and a distant ship.
    wallpaperSrc = pkgs.fetchurl {
      url = "https://media.githubusercontent.com/media/frostplexx/dotfiles-assets.nix/refs/heads/main/wallpapers/wallpaper.jpg";
      hash = "sha256-bkT9b7BCrtyk9yXcGuqZilxlMy3ipSG34kWYaHrhCSc=";
    };

    # The picker needs a folder, not a single file.
    wallpaperDir = pkgs.runCommandLocal "noctalia-wallpapers" {} ''
      mkdir -p $out
      ln -s ${wallpaperSrc} $out/wallpaper.jpg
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

        # The LG ULTRAWIDE has no kernel backlight device, so brightness goes
        # through DDC/CI on /dev/i2c-3 (DP-1).
        brightness = {
          enable_ddcutil = true;
          monitor."DP-1".backend = "ddcutil";
        };

        bar.default = {
          background_opacity = 0.8;
          capsule = false;
          capsule_border_width = 0;
          capsule_padding = 7;
          capsule_thickness = 0.7;
          center = ["workspaces"];
          concave_edge_corners = false;
          end = [
            "recorder"
            "tray"
            "notifications"
            "control-center"
            "clock"
          ];
          font_family = "Maple Mono NF";
          margin_edge = 4;
          margin_ends = "30%";
          radius = 80;
          shadow = false;
          start = [
            "cpu"
            "ram"
            "temp"
          ];
          thickness = 30;
          widget_spacing = 15;
        };

        control_center = {
          hidden_tabs = [
            "weather"
            "calendar"
          ];
          show_avatar_border = false;
          show_session_button = false;
        };

        location.auto_locate = true;

        lockscreen.blurred_desktop = true;

        shell = {
          avatar_path = "${avatar}";
          animation.speed = 2;
          button_borders = false;
          card_borders = false;
          corner_radius_scale = 1.5;
          font_family = "Maple Mono NF";
          input_borders = false;
          panel = {
            border_width = 0;
            launcher_position = "auto";
            transparency_mode = "glass";
          };
          polkit_agent = true;
          polkit_colorize_icons = true;
          popup_borders = false;
          settings_show_advanced = true;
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
            "niri"
          ];
        };

        wallpaper = {
          enabled = true;
          fill_mode = "crop";
          directory = "${wallpaperDir}";
          default.path = "${wallpaperDir}/wallpaper.jpg";
        };

        widget = {
          workspaces = {
            style = "focus_hint";
            label_source = "name";
            max_label_chars = 2;
          };
          recorder.type = "noctalia/screen_recorder:recorder";
        };
      };
    };
  };
}
