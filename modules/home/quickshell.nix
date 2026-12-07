_: {
  flake.homeManagerModules.quickshell = {
    pkgs,
    lib,
    ...
  }: {
    home.packages = lib.mkIf pkgs.stdenv.hostPlatform.isLinux [pkgs.quickshell];

    xdg.configFile = lib.mkIf pkgs.stdenv.hostPlatform.isLinux {
      "quickshell/shell.qml".source = ./quickshell/shell.qml;
    };
  };
}
