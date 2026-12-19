_: {
  flake.homeManagerModules.rex = {
    config,
    lib,
    pkgs,
    ...
  }: let
    # The palettes are hardcoded from the Catppuccin Ghostty themes; colors 16-255 are generated from
    # them (extended palettes are on).
    hexDigits = {
      "0" = 0;
      "1" = 1;
      "2" = 2;
      "3" = 3;
      "4" = 4;
      "5" = 5;
      "6" = 6;
      "7" = 7;
      "8" = 8;
      "9" = 9;
      "a" = 10;
      "b" = 11;
      "c" = 12;
      "d" = 13;
      "e" = 14;
      "f" = 15;
    };

    hexDigit = char: hexDigits.${lib.toLower char};

    toRexColor = color: let
      hex = lib.removePrefix "#" color;
    in {
      red = (hexDigit (builtins.substring 0 1 hex) * 16 + hexDigit (builtins.substring 1 1 hex)) / 255.0;
      green = (hexDigit (builtins.substring 2 1 hex) * 16 + hexDigit (builtins.substring 3 1 hex)) / 255.0;
      blue = (hexDigit (builtins.substring 4 1 hex) * 16 + hexDigit (builtins.substring 5 1 hex)) / 255.0;
      alpha = 1.0;
      colorSpace = "srgb";
    };

    mkRexTheme = {
      name,
      id,
      appearance,
      fileName,
      colors,
    }: {
      inherit id name appearance;
      palette = {
        ansi = map toRexColor colors.ansi;
        background = toRexColor colors.background;
        foreground = toRexColor colors.foreground;
        cursor = toRexColor colors.cursor;
        cursorText = toRexColor colors.cursorText;
        selectionBackground = toRexColor colors.selectionBackground;
        selectionForeground = toRexColor colors.selectionForeground;
        paletteBase = {};
        paletteOverrides = {};
        paletteGenerate = true;
        paletteHarmonious = false;
      };
      source.ghosttyFile.fileName = fileName;
      createdAt = 0;
    };

    # Fixed IDs so Workspace.darkThemeID and Workspace.lightThemeID can point at
    # the themes.
    catppuccinMocha = mkRexTheme {
      name = "Catppuccin Mocha";
      id = "custom-5B7A2A3C-1F4D-4E5A-9C8B-7D6E5F4A3B2C";
      appearance = "dark";
      fileName = "catppuccin-mocha.conf";
      colors = {
        ansi = [
          "#45475a"
          "#f38ba8"
          "#a6e3a1"
          "#f9e2af"
          "#89b4fa"
          "#f5c2e7"
          "#94e2d5"
          "#a6adc8"
          "#585b70"
          "#f38ba8"
          "#a6e3a1"
          "#f9e2af"
          "#89b4fa"
          "#f5c2e7"
          "#94e2d5"
          "#bac2de"
        ];
        background = "#11111b";
        foreground = "#cdd6f4";
        cursor = "#f5e0dc";
        cursorText = "#11111b";
        selectionBackground = "#353749";
        selectionForeground = "#cdd6f4";
      };
    };

    catppuccinLatte = mkRexTheme {
      name = "Catppuccin Latte";
      id = "custom-7C9E1B24-3D5A-4F68-9B0E-2A8F6D4C1E93";
      appearance = "light";
      fileName = "catppuccin-latte.conf";
      colors = {
        ansi = [
          "#5c5f77"
          "#d20f39"
          "#40a02b"
          "#df8e1d"
          "#1e66f5"
          "#ea76cb"
          "#179299"
          "#acb0be"
          "#6c6f85"
          "#d20f39"
          "#40a02b"
          "#df8e1d"
          "#1e66f5"
          "#ea76cb"
          "#179299"
          "#bcc0cc"
        ];
        background = "#eff1f5";
        foreground = "#4c4f69";
        cursor = "#dc8a78";
        cursorText = "#eff1f5";
        selectionBackground = "#d8dae1";
        selectionForeground = "#4c4f69";
      };
    };

    rexThemeJSON = builtins.toJSON [catppuccinMocha catppuccinLatte];
  in {
    # Symlink the config directory to ~/.config/rex
    # Symlink instead of using store because i'm lazy and want to modify stuff on the fly.
    xdg.configFile."rex" = {
      source = config.lib.file.mkOutOfStoreSymlink "${./config}";
      recursive = true;
    };

    # The themes cannot go through targets.darwin.defaults: Rex keeps imported
    # themes as JSON data, which a plist attrset cannot express. Writing the key
    # replaces any themes imported in the app.
    home.activation.rexTheme = lib.mkIf pkgs.stdenv.hostPlatform.isDarwin (
      lib.hm.dag.entryAfter ["writeBoundary" "setDarwinDefaults"] ''
        themeHex=$(printf '%s' ${lib.escapeShellArg rexThemeJSON} | ${pkgs.coreutils}/bin/od -An -v -tx1 | ${pkgs.coreutils}/bin/tr -d ' \n')
        run /usr/bin/defaults write com.superlogical.rex 'Workspace.customThemes' -data "$themeHex"
      ''
    );

    targets.darwin.defaults = lib.mkIf pkgs.stdenv.hostPlatform.isDarwin {
      "com.superlogical.rex" = {
        RexAppUpdateAutomation = "install";
        # RexAppUpdateChannel = "snapshot";

        "rex.agents.names-sessions" = true;
        "rex.client.remoteControl" = true;
        "rex.developer-mode-enabled" = true;
        "rex.server.automatic-restart-enabled" = true;
        "rex.server.run-mode" = "bundled";
        "rex.server.tailnet-allow-tailnet-members" = true;
        "rex.server.tailnet-enabled" = true;

        "Workspace.cursorShader" = "sweep";
        "Workspace.cursorShadersEnabled" = false;
        "Workspace.activePaneBorderOpacity" = 0.5;
        "Workspace.activePaneBorderTransition" = "instant";
        "Workspace.animationStyle" = "snappy";
        # "Workspace.toolbarBehavior" = "onHover";
        "Workspace.toolbarBehavior" = "always";
        "Workspace.appIconVisibility" = "dockOnly";
        "Workspace.appearance" = "dark";
        "Workspace.darkThemeID" = catppuccinMocha.id;
        "Workspace.darkUsesExtendedThemePalette" = true;
        "Workspace.hiddenChromeButtons" = ["commandPalette" "newTab"];
        "Workspace.inactivePaneFadeMode" = "none";
        "Workspace.insertPathShowsRecentPaths" = true;
        "Workspace.interfaceStyle" = "blendTheme";
        "Workspace.lightThemeID" = catppuccinLatte.id;
        "Workspace.lightUsesExtendedThemePalette" = true;
        "Workspace.notificationPosition" = "top-center";
        "Workspace.paneDensity" = "compact";
        "Workspace.shellIconTheme" = "default";
        "Workspace.tabIconColorMode" = "activeTabs";
        "Workspace.showsActivePaneBorder" = true;
        "Workspace.showsIdleProgramsInActivity" = false;
        "Workspace.paneHeaderVisibility" = "onHover";
        "Workspace.sidebarCollapsed" = false;
        "Workspace.sidebarPosition" = "left";
        "Workspace.tabIconTintMode" = "off";
        # "Workspace.tabStyle" = "horizontal";
        "Workspace.tabsFillAvailableSpace" = true;
        "Workspace.terminalCopyOnSelect" = false;
        "Workspace.terminalCursorRounded" = true;
        "Workspace.terminalCursorStyle" = "block";
        "Workspace.terminalCursorThickness" = 1.0;
        "Workspace.terminalFontName" = "Maple Mono NF";
        "Workspace.terminalFontPointSize" = 13.0;
        "Workspace.terminalFontSmoothing" = false;
        "Workspace.terminalImproveTextContrast" = false;
        "Workspace.terminalPaddingColor" = "extend";
        "Workspace.terminalPaddingX" = 10;
        "Workspace.terminalPaddingY" = 0;
        "Workspace.terminalSelectionBackground" = "theme";
        "Workspace.terminalSelectionForeground" = "theme";
        "Workspace.terminalSelectionRoundedCorners" = true;
        "Workspace.terminalSmoothCursorMovement" = true;
        "Workspace.terminalSmoothScrolling" = true;
        "Workspace.tintsPanesWithProgramBackground" = false;
        "Workspace.usesPaneGlass" = true;
        "Workspace.usesStandardInactiveWindowPaneStyles" = false;
      };
    };
  };
}
