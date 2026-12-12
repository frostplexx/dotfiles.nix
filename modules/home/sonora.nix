_: {
  flake.homeManagerModules.sonora = {
    programs.sonora = {
      enable = true;
      settings = {
        general = {
          tray_icon = false;
        };
        window = {
          os_fullscreen = false;
        };
        playback = {
          player_bar_layout = "compact";
          normalisation = true;
        };
        visualizer = {
          enabled = true;
          style = "wave";
          screens = {
            cover = true;
            lyrics = true;
            queue = true;
          };
        };
        appearance = {
          theme = "dark";
          adaptive_theme = true;
          ambient = true;
          ambient_motion = true;
          rounding = "subtle";
          blur = true;
        };
        discord.presence = true;

        lyics = {
          blur = true;
          karaoke = true;
          sources = [
            "Local"
            "Subsonic"
            "Jellyfin"
            "Spotify"
            "YouTube Music"
            "Apple Music"
            "Musixmatch"
            "LrcLib"
          ];
          priority = [
            "Subsonic"
            "Jellyfin"
            "Local"
            "Apple Music"
            "Spotify"
            "YouTube Music"
            "Musixmatch"
            "LrcLib"
            "Kugou"
            "NetEase"
          ];
          romanized = true;
        };

        updates = {
          install = false;
          check = false;
        };
      };
    };
  };
}
