_: {
  flake.homeManagerModules.fish = {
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

    programs.fish = {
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
        oc = "opencode";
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

    # Fish theme
    xdg.configFile = {
      "fish/themes/Catppuccin Mocha.theme" = {
        source = "${inputs.catppuccin-fish}/themes/catppuccin-mocha.theme";
      };
      # Fish scripts: one function per file, autoloaded on first call instead
      # of being sourced on every shell start.
      "fish/functions" = {
        recursive = true;
        source =
          if pkgs.stdenv.hostPlatform.isDarwin
          then ./scripts
          # tiramisu is gaming-only: skip functions that need macOS (tmutil,
          # eduVPN) or are not worth exposing there (webp compression).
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
  };
}
