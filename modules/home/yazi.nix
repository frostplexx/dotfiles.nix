_: {
  flake.homeManagerModules.yazi = {
    pkgs,
    lib,
    inputs,
    ...
  }: let
    inherit (inputs) yazi-flavors;
  in {
    # Terminal file manager
    programs.yazi = {
      enable = true;
      enableFishIntegration = true;
      shellWrapperName = "y";
      package = pkgs.yazi.override {
        _7zz = pkgs._7zz.override {
          useUasm = pkgs.stdenv.hostPlatform.isLinux;
        };
      };
      initLua =
        pkgs.writeText "init.lua"
        /*
        lua
        */
        ''
          require("git"):setup {
          	-- Order of status signs showing in the linemode
          	order = 1500,
          }

          require("starship"):setup()
        '';
      settings = {
        plugin.prepend_fetchers = [
          {
            id = "git";
            url = "*";
            run = "git";
            group = "git";
          }
          {
            id = "git";
            url = "*/";
            run = "git";
            group = "git";
          }
        ];

        mgr = {
          sort_by = "natural";
          sort_sensitive = false;
          sort_reverse = false;
          sort_dir_first = true;
          linemode = "mtime";
          show_hidden = true;
          show_symlink = true;
          layout = [
            1
            4
            3
          ];
        };
        preview = {
          image_filter = "lanczos3";
          image_quality = 90;
          tab_size = 1;
          max_width = 600;
          max_height = 900;
          cache_dir = "";
          ueberzug_scale = 1;
          ueberzug_offset = [
            0
            0
            0
            0
          ];
        };
        flavor = {
          dark = "catppuccin-mocha";
        };

        tasks = {
          micro_workers = 5;
          macro_workers = 10;
          bizarre_retry = 5;
        };
      };

      plugins = {
        inherit
          (pkgs.yaziPlugins)
          git
          starship
          jump-to-char
          toggle-pane
          chmod
          smart-filter
          ;
      };
      flavors = {
        catppuccin-mocha = "${yazi-flavors}/catppuccin-mocha.yazi";
      };

      keymap = {
        mgr.prepend_keymap =
          [
            {
              on = "f";
              run = "plugin jump-to-char";
              desc = "Jump to char";
            }
            {
              on = "T";
              run = "plugin toggle-pane max-preview";
              desc = "Maximize or restore the preview pane";
            }
            {
              on = [
                "c"
                "h"
              ];
              run = "plugin chmod";
              desc = "Chmod on selected files";
            }
            {
              on = [
                "g"
                "D"
              ];
              run = "cd '~/Projects'";
              desc = "Go to Projects";
            }
            {
              on = "F";
              run = "plugin smart-filter";
              desc = "Toggle smart filter";
            }
          ]
          # macOS only: iCloud Drive and Quick Look
          ++ lib.optionals pkgs.stdenv.hostPlatform.isDarwin [
            {
              on = [
                "g"
                "i"
              ];
              run = "cd '~/Library/Mobile Documents/com~apple~CloudDocs'";
              desc = "Go to iCloud";
            }
            {
              on = "<C-p>";
              run = ''
                shell 'qlmanage -p "$@"' --confirm
              '';
              desc = "Quick Look";
            }
          ];
      };
    };
  };
}
