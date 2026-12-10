_: {
  flake.homeManagerModules.luciole = {
    inputs,
    pkgs,
    ...
  }: {
    imports = [inputs.luciole.homeModules.default];

    programs.luciole = {
      enable = true;
      package = inputs.luciole.packages.${pkgs.stdenv.hostPlatform.system}.default;
    };
  };
}
