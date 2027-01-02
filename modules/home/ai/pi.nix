_: {
  flake.homeManagerModules.pi-coding-agent = {
    config,
    lib,
    pkgs,
    ...
  }: let
    piBase = pkgs.pi-coding-agent;

    sandboxProfile = "${config.home.homeDirectory}/dotfiles.nix/modules/home/ai/sandbox.sb";
    sandboxPrefix =
      lib.optionalString pkgs.stdenv.hostPlatform.isDarwin
      "/usr/bin/sandbox-exec -D \"CWD=$PWD\" -f ${lib.escapeShellArg sandboxProfile} ";
  in {
    sops.secrets = {
      "pi/models" = {
        sopsFile = ./pi_settings/models.json;
        format = "json";
        key = "";
        mode = "0640";
        path = "${config.home.homeDirectory}/.pi/agent/models.json";
      };
    };

    home = {
      sessionVariables = {
        PI_SKIP_VERSION_CHECK = 1;
      };

      packages = [
        # Pi extensions update script
        (pkgs.writeShellApplication {
          name = "pi-update-extensions";
          runtimeInputs = [
            pkgs.nodejs
            pkgs.git
          ];
          text = ''
            # Extension updates fetch packages and write outside the sandbox,
            # so run the unwrapped binary.
            exec ${piBase}/bin/pi update --extensions
          '';
        })
      ];

      file = {
        ".agents/skills" = {
          source = ./skills;
          recursive = true;
        };

        ".pi/agent/themes/catppuccin.json" = {
          source = ./pi_settings/catppuccin.json;
        };
      };
    };

    programs.pi-coding-agent = {
      enable = true;
      package = pkgs.writeShellScriptBin "pi" ''
        exec ${sandboxPrefix}${piBase}/bin/pi "$@"
      '';
      settings = {
        compaction = {
          enabled = true;
        };
        defaultTools = ["+codemode"];
        hideThinkingBlock = true;
        quietStartup = true;
        enableInstallTelemetry = false;
        enableAnalytics = false;
        warnings.anthropicExtraUsage = false;
        defaultProvider = "opencode-go";
        defaultModel = "deepseek-v4.1-flash";
        fullscreenCopyOnSelect = false;
        tuiMode = "regular";
        packages = [
          "npm:pi-web-access"
          "pi-skills"
        ];
        retry = {
          enabled = true;
          maxRetries = 3;
        };
        theme = "catppuccin";
      };
      appendSystem = ''
        **always** follow these programming principles:

        - Keep it simple stupid
        - Premature optimization is the root of all evil
        - Don't repeat yourself
        - You aren't gonna need it
        - There is more than one way to do it
      '';
    };
  };
}
