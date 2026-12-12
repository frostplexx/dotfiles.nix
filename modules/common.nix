_: let
  common = {
    pkgs,
    defaults,
    inputs,
    config,
    ...
  }: {
    time.timeZone = defaults.system.timeZone;

    environment = {
      pathsToLink = ["/share/fish"];
      shells = [pkgs.fish];
    };

    programs = {
      fish.enable = true;
      _1password.enable = true;
      _1password-gui.enable = true;

      # Sets NH_FLAKE so plain `nh darwin switch` / `nh os switch` find the repo.
      nh = {
        enable = true;
        flake = "${config.home.homeDirectory}/${defaults.paths.flake}";
      };
    };

    fonts.packages = with pkgs; [maple-mono.NF];

    sops = {
      age.keyFile = "${config.home.homeDirectory}/.config/sops/age/keys.txt";
    };

    home.packages = [
      inputs.nvim.packages.${pkgs.stdenv.hostPlatform.system}.default
    ];

    home-manager.users.${defaults.user} = {
      home = {
        username = defaults.user;
        sessionVariables.EDITOR = "nvim";
      };
      programs.home-manager.enable = true;
    };
  };
in {
  # Every host collects self.darwinModules / self.nixOSModules, so both of these
  # reach the two configurations without an explicit import.
  flake.darwinModules.common = {imports = [common];};

  flake.nixOSModules.common = {imports = [common];};
}
