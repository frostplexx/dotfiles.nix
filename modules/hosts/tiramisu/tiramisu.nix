{
  self,
  inputs,
  lib,
  config,
  ...
}: let
  inherit (config.flake.lib) collectModules nixpkgsConfig;

  overlays = [
    inputs.vicinae.overlays.default
  ];
in {
  flake = {
    nixosConfigurations.tiramisu = inputs.nixpkgs.lib.nixosSystem {
      system = "x86_64-linux";
      modules =
        [
          # Core modules
          inputs.home-manager.nixosModules.home-manager
          inputs.nixkit.nixosModules.default
          inputs.determinate.nixosModules.default
          inputs.chaotic.nixosModules.default
          inputs.sops-nix.nixosModules.sops
          inputs.disko.nixosModules.disko
          inputs.umbriel.nixosModules.default
          # Nixpkgs configuration
          {
            nixpkgs.config = nixpkgsConfig;
            nixpkgs.overlays = overlays;
          }

          # Home Manager shared modules
          {
            home-manager = {
              useGlobalPkgs = true;
              useUserPackages = true;
              backupFileExtension = "backup";
              extraSpecialArgs = {
                inherit inputs;
                inherit (config.flake) defaults;
              };
              sharedModules =
                [
                  inputs.noctalia.homeModules.default
                  inputs.umbriel.homeModules.default
                  inputs.nixcord.homeModules.nixcord
                  inputs.nixkit.homeModules.default
                  inputs.sonora.homeManagerModules.default
                  inputs.zen-browser.homeModules.beta
                  inputs.tidaluna.homeManagerModules.default
                  inputs.sops-nix.homeManagerModules.sops
                ]
                ++ collectModules (
                  lib.filterAttrs
                  (n: _: !(builtins.elem n ["aerospace" "obsidian" "skhd" "rex"]))
                  self.homeManagerModules
                );
            };
          }
        ]
        ++ collectModules self.nixOSModules;
      specialArgs = {
        inherit inputs;
        inherit (config.flake) defaults;
      };
    };
  };
}
