_: let
  common = {
    pkgs,
    defaults,
    inputs,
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
    };

    fonts.packages = with pkgs; [maple-mono.NF];

    # Home-scoped options live here: this block is evaluated as a
    # home-manager module, so `config` is the user's HM config.
    home-manager.users.${defaults.user} = {config, ...}: {
      home = {
        username = defaults.user;
        sessionVariables.EDITOR = "nvim";
        packages = [
          inputs.nvim.packages.${pkgs.stdenv.hostPlatform.system}.default
        ];
      };

      sops = {
        age.keyFile = "${config.home.homeDirectory}/.config/sops/age/keys.txt";
      };

      programs = {
        home-manager.enable = true;

        # Sets NH_FLAKE so plain `nh darwin switch` / `nh os switch` find the repo.
        nh = {
          enable = true;
          flake = "${config.home.homeDirectory}/${defaults.paths.flake}";
        };
      };
    };
  };
in {
  # Every host collects self.darwinModules / self.nixOSModules, so both of these
  # reach the two configurations without an explicit import.
  flake.darwinModules.common = {imports = [common];};

  flake.nixOSModules.common = {imports = [common];};
}
