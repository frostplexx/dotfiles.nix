_: {
  flake.nixOSModules.netbird = {config, ...}: {
    # Join the self-hosted NetBird overlay so Strata is reachable off-LAN.
    # The setup key is enrolled automatically by the module's login service.
    services.netbird.clients.default = {
      port = 51820;
      interface = "wt0";
      login = {
        enable = true;
        setupKeyFile = config.sops.secrets."netbird-setup-key".path;
      };
      environment.NB_MANAGEMENT_URL = "https://netbird.ext.kuipr.de:443";
    };

    sops.secrets."netbird-setup-key" = {
      sopsFile = ./secrets.yaml;
    };
  };
}
