{
  flake.homeManagerModules.shell-tools = {
    pkgs,
    inputs,
    ...
  }: {
    programs = {
      man.package = pkgs.man;

      # Better cd
      zoxide = {
        enable = true;
        enableFishIntegration = true;
      };

      btop = {
        enable = true;
        settings = {
          color_theme = "catppuccin-mocha";
          theme_background = false;
          # This causes problems or something
          vim_keys = false;
          update_ms = 700;
        };
      };

      # Better ls
      eza = {
        enable = true;
        enableFishIntegration = true;
        git = true;
        icons = "auto";
        colors = "auto";
        extraOptions = [
          "--group-directories-first"
          "--header"
        ];
      };

      # Better cat
      bat = {
        enable = true;
        config = {
          theme = "catppuccin-mocha";
        };
        themes = {
          catppuccin-mocha = {
            src = inputs.catppuccin-bat;
            file = "themes/Catppuccin Mocha.tmTheme";
          };
        };
      };

      # Better find
      fd.enable = true;

      # Better grep
      ripgrep.enable = true;

      # Direnv
      direnv = {
        enable = true;
        nix-direnv.enable = true;
        silent = true;
      };

      fastfetch.enable = true;

      # Fuzzy finder
      fzf = {
        enable = true;
        enableFishIntegration = true;
        defaultCommand = "fd --type f";
        defaultOptions = [
          "--height 40%"
          "--layout=reverse"
          "--color=bg+:#313244,bg:#1e1e2e,spinner:#f5e0dc,hl:#f38ba8"
          "--color=fg:#cdd6f4,header:#f38ba8,info:#cba6f7,pointer:#f5e0dc"
          "--color=marker:#b4befe,fg+:#cdd6f4,prompt:#cba6f7,hl+:#f38ba8"
          "--color=selected-bg:#45475a"
          "--color=border:#313244,label:#cdd6f4"
        ];
      };
    };

    xdg.configFile = {
      #Btop theme
      "btop/themes/catppuccin-mocha.theme" = {
        source = "${inputs.catppuccin-btop}/themes/catppuccin_mocha.theme";
      };
    };
  };
}
