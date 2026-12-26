_: {
  flake.homeManagerModules.nixcord = {
    lib,
    pkgs,
    config,
    inputs,
    ...
  }: let
    sunbird = pkgs.callPackage (inputs.nixcord.outPath + "/pkgs/sunbird") {};
  in {
    # trace: warning: daniel profile: programs.nixcord is enabled, but no client is enabled. No packages or settings will be installed.
    # Set programs.nixcord.discord.electron.enable = true; or programs.nixcord.discord.phoenix.enable = true;
    # or enable an alternative client such as programs.nixcord.vesktop or programs.nixcord.browser.

    programs.nixcord = {
      enable = true;
      discord.phoenix = {
        enable = true;
        clientMod = "sunbird";
        sunbird = {
          package = sunbird.overrideAttrs (old: {
            patches =
              lib.filter (
                p: !(lib.hasSuffix "external-launcher.patch" (toString p))
              ) (old.patches or [])
              ++ [
                ./sunbird-external-launcher.patch
                ./sunbird-no-tray.patch
              ];
          });
          themes.catppuccin-mocha = ./catppuccin-mocha.theme.css;
        };
      };
      config.plugins.sunbird = {
        # FIXME: Theme is ugly :(
        # desktop-themes = {
        #   enable = true;
        #   theme = "file:catppuccin-mocha.theme.css";
        # };
        bigger-stream-preview.enable = true;
        double-click-voice-channel.enable = true;
        fakenitro.enable = true;
        game-activity-toggle.enable = true;
        gif-paste.enable = true;
        member-count.enable = true;
        no-f1.enable = true;
        permissions-viewer.enable = true;
        read-all.enable = true;
        send-timestamps.enable = true;
        translate.enable = true;
        view-raw.enable = true;
      };
    };

    home.file = {
      "${config.programs.nixcord.vesktop.configDir}/settings.json" = {
        text = builtins.toJSON {
          discordBranch = "stable";
          minimizeToTray = true;
          appBadge = false;
          enableSplashScreen = false;
          splashTheming = true;
          arRPC = true;
          customTitleBar = pkgs.stdenv.hostPlatform.isDarwin;
        };
        force = true;
      };
    };
  };
}
