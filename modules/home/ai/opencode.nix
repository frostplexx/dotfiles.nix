_: {
  flake.homeManagerModules.opencode = {
    config,
    lib,
    pkgs,
    ...
  }: let
    # Vendored from opencode v2.5.1 (packages/tui/src/theme/assets/catppuccin.json)
    catppuccin = builtins.fromJSON (builtins.readFile ./opencode/catppuccin.json);
  in {
    # OpenCode stores service settings (including pairing credentials) in
    # service.json, outside the declarative opencode.json. Merge the flag in so
    # future CLI runs use private servers instead of the shared background service.
    home.activation.opencodeDisableService = lib.hm.dag.entryAfter ["writeBoundary"] ''
      serviceConfig="${config.xdg.configHome}/opencode/service.json"
      if [[ -v DRY_RUN ]]; then
        echo "Would ensure OpenCode background service is disabled in $serviceConfig"
      elif [[ -f "$serviceConfig" ]]; then
        tmp="$(mktemp "$serviceConfig.XXXXXX")"
        if ${pkgs.jq}/bin/jq '.disabled = true' "$serviceConfig" > "$tmp"; then
          mv "$tmp" "$serviceConfig"
        else
          rm -f "$tmp"
          exit 1
        fi
      else
        mkdir -p "$(dirname "$serviceConfig")"
        (umask 077 && printf '{\n  "disabled": true\n}\n' > "$serviceConfig")
      fi
    '';

    programs.opencode = {
      enable = true;
      cli = {
        "theme" = {
          "name" = "catppuccin-transparent";
          "mode" = "system";
        };
        "animations" = false;
        "attention" = {
          "notifications" = true;
        };
        "session" = {
          "sidebar" = "hide";
          "scrollbar" = false;
          "thinking" = "hide";
          "verbosity" = "medium";
        };
        "tabs" = {
          "mode" = "off";
        };
        "terminal" = {
          "title" = false;
        };
      };
      settings = {
        autoshare = false;
        autoupdate = true;
        model = "opencode/deepseek-v4.1-flash";
        snapshots = false;
        "permissions" = [
          {
            "action" = "read";
            "resource" = "*";
            "effect" = "allow";
          }
          {
            "action" = "read";
            "resource" = "*.env";
            "effect" = "deny";
          }
        ];
        "providers" = {
          "strata" = {
            "name" = "Strata";
            "env" = ["STRATA_API_KEY"];
            "package" = "@opencode/ai/providers/openai-compatible";
            "settings" = {
              "baseURL" = "http://100.124.168.90:8080/v1";
            };
            "models" = {
              "qwen4-35b-a3b-compact" = {
                "name" = "Qwen 4";
              };
            };
          };
        };
      };
      themes.catppuccin-transparent =
        catppuccin
        // {
          theme = catppuccin.theme // {background = "transparent";};
        };
    };
  };
}
