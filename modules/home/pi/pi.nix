_: {
  flake.homeManagerModules.pi-coding-agent = {
    config,
    pkgs,
    ...
  }: {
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
        # Update pi extensions. Run by `jinx update` rather than on every
        # activation, so deploys don't depend on the network.
        (pkgs.writeShellApplication {
          name = "pi-update-extensions";
          runtimeInputs = [
            pkgs.nodejs
            pkgs.git
          ];
          text = ''
            exec ${config.programs.pi-coding-agent.package}/bin/pi update --extensions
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
        ".pi/agent/sandbox.json" = {
          source = ./pi_settings/sandbox.json;
        };

        ".pi/agent/zentui.json" = {
          source = ./pi_settings/zentui.json;
        };

        ".pi/agent/extensions/sandbox-attention.ts" = {
          source = ./pi_settings/extensions/sandbox-attention.ts;
        };
      };
    };

    programs.pi-coding-agent = {
      enable = true;
      settings = {
        compaction = {
          enabled = true;
        };
        # defaultTools = ["+codemode"];
        defaultTools = ["codemode" "bash"];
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
          "npm:pi-sandbox"
          "npm:pi-zentui"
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
