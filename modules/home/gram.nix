_: {
  flake.homeManagerModules.gram = {pkgs, ...}: {
    programs.gram = {
      enable = true;
      extensionPackages = []; # TODO
      extraPackages = []; # TODO
      keymaps = [
        {
          context = "Workspace";
          bindings = {}; # "shift shift": "file_finder::Toggle";
        }
        {
          context = "Editor && vim_mode == insert";
          bindings = {}; # "j k": "vim::NormalBefore";
        }
        {
          bindings."space f" = "file_finder::Toggle";
        }
        {
          context = "!Editor && !Terminal";
          # Gram keymaps have no `unbind` field; a null action removes the binding.
          bindings."space f" = null;
        }
      ];

      settings = {
        buffer_font_family = "Maple Mono NF";
        buffer_font_size = 12;
        bottom_dock_layout = "contained";
        smooth_cursor.enabled = true;
        debugger.button = false;
        diagnostics.button = true;
        icon_theme = {
          mode = "system";
          light = "Gram (Default)";
          dark = "Gram (Default)";
        };
        lsp = {
          "json-language-server".binary = {
            path = "${pkgs.vscode-langservers-extracted}/bin/vscode-json-language-server";
            arguments = ["--stdio"];
          };
          texlab.settings.texlab = {
            build = {
              onSave = true;
              forwardSearchAfter = true;
            };
            forwardSearch = {
              executable = "/Applications/Skim.app/Contents/SharedSupport/displayline";
              args = ["-r" "-g" "%l" "%p" "%f"];
            };
          };
        };
        project_panel.button = true;
        search.button = false;
        status_bar = {
          line_endings_button = false;
          cursor_position_button = true;
          active_language_button = true;
        };
        terminal.button = false;
        theme = {
          mode = "system";
          light = "Catppuccin Mocha";
          dark = "Catppuccin Mocha";
        };
        title_bar = {
          show_menus = false;
          show_user_picture = false;
          show_onboarding_banner = false;
          show_project_items = true;
          show_branch_name = true;
        };
        ui_font_size = 14;
        use_smartcase_search = true;
        vim_mode = true;
        which_key.enabled = true;
      };
    };
  };
}
