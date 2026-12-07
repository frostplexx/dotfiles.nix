_: {
  flake.homeManagerModules.noctalia = {pkgs, ...}: {
    programs.noctalia = {
      extraPackages = [pkgs.gpu-screen-recorder pkgs.slurp];
      enable = true;
      systemd.enable = true;
      settings = {
        audio.colorize_icons = true;

        bar.default = {
          background_opacity = 0.8;
          capsule = false;
          capsule_border_width = 0;
          capsule_padding = 7;
          capsule_thickness = 0.7;
          center = ["workspaces"];
          concave_edge_corners = false;
          end = [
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

        widget = {
          workspaces = {
            style = "focus_hint";
            label_source = "name";
            max_label_chars = 2;
          };
        };
      };
    };
  };
}
