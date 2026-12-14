_: {
  flake.homeManagerModules.shell = {
    pkgs,
    lib,
    inputs,
    ...
  }: {
    home.file = {
      ".hushlogin".text = "";
    };

    home.activation.configureTide =
      lib.hm.dag.entryAfter ["writeBoundary" "linkGeneration"]
      /*
      bash
      */
      ''
        if [[ -v DRY_RUN ]]; then
          echo "Would run tide configure --auto"
        else
          # tide exits 0 even for an invalid option, so check its output as well
          tide_status=0
          tide_output=$(SKIP_FF=1 ${pkgs.fish}/bin/fish -c "tide configure --auto --style=Lean \
          --prompt_colors='16 colors' --show_time=No --lean_prompt_height='Two lines' \
          --prompt_connection=Disconnected --prompt_spacing=Compact --icons='Many icons' --transient=Yes" </dev/null 2>&1) || tide_status=$?
          if [ "$tide_status" -ne 0 ] || printf '%s' "$tide_output" | grep -q 'Invalid'; then
            echo "There was an issue with Tide configuration:"
            printf '%s\n' "$tide_output"
            exit 1
          fi
          echo "Tide configuration complete."
        fi
      '';


    # Download the btop catppuccin theme
    xdg.configFile = {
      #Btop theme
      "btop/themes/catppuccin-mocha.theme" = {
        source = "${inputs.catppuccin-btop}/themes/catppuccin_mocha.theme";
      };
    };


    programs = {
      man.package = pkgs.man;

      # Fish shell
      fish = {
        enable = true;
        binds = {
          "alt-h" = {
            command = ''
              commandline -f beginning-of-line; set -l cmd (commandline -t); commandline ""; man $cmd; commandline -f repaint
            '';
            mode = "insert";
          };
          "alt-shift-b" = {
            command = "fish_commandline_append bat";
            mode = "insert";
          };
          # "What will this do?" — gloss the command line you are about to run.
          "alt-/" = {
            command = ''
              set -l cmd (commandline | string collect); if test -n "$cmd"; echo; set_color brblack; printf %s "$cmd" | pq "One line: what does this shell command do? Name any deletion, overwrite, or network side effect explicitly."; set_color normal; commandline -f repaint; end
            '';
            mode = "insert";
          };
        };

        plugins = with pkgs.fishPlugins;
          (lib.optionals pkgs.stdenv.hostPlatform.isDarwin [
            {
              name = "macos";
              inherit (macos) src;
            }
          ])
          ++ [
            {
              name = "tide";
              inherit (tide) src;
            }
          ];

        shellAliases = {
          v = "nvim";
          c = "clear";
          q = "exit";
          p = "project_selector";
          cat = "bat";
          tree = "eza --icons --git --header --tree";
          vimdiff = "nvim -d";
          cd = "z";
          s = "cdh";
          nurl = "nix run nixpkgs#nurl --";
          compress = "tar -cf";
          untar = "tar -xf";
          ".." = "echo 'cd ..'; cd ..";
          wattage = "system_profiler SPPowerDataType | grep Wattage";
          audio = "pulsr -full -theme catppuccin-mocha -mode octant -fps 60";
        };

        shellAbbrs = {
          ns = "jinx search";
          j = "jinx";
          chex = "chmod +x";
          nixs = "nix shell nixpkgs#";
          ghi = "gh issue";
          ghp = "gh pr";
          ghb = "gh browse";
        };

        interactiveShellInit = builtins.readFile ./shellInit.fish;
        shellInitLast =
          /*
          fish
          */
          ''
            fish_config theme choose "Catppuccin Mocha"
          '';
      };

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

    # Fish theme
    xdg.configFile = {
      "fish/themes/Catppuccin Mocha.theme" = {
        source = "${inputs.catppuccin-fish}/themes/catppuccin-mocha.theme";
      };
    };

    # Fish scripts: one function per file, autoloaded on first call instead
    # of being sourced on every shell start.
    xdg.configFile."fish/functions" = {
      recursive = true;
      source =
        if pkgs.stdenv.hostPlatform.isDarwin
        then ./scripts
        # tiramisu is gaming-only: skip functions that need Mac-only or dev
        # tools (tmutil, ollama, sshfs, Tailscale app, UpSnap).
        else
          lib.fileset.toSource {
            root = ./scripts;
            fileset = lib.fileset.difference ./scripts (
              lib.fileset.unions [
                ./scripts/tm_exclude_node_modules.fish
                ./scripts/compress_to_webp.fish
                ./scripts/connect_ollama.fish
              ]
            );
          };
    };
  };
}
