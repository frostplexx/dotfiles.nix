_: {
  flake.homeManagerModules.tidal = {
    inputs,
    pkgs,
    lib,
    ...
  }: {
    programs.tidaluna = {
      enable = true;

      package = let
        latestTidal =
          if pkgs.stdenv.hostPlatform.isDarwin
          then
            pkgs.stdenv.mkDerivation {
              pname = "tidal";
              version = "2.49.0";

              src = pkgs.fetchurl {
                url = "https://download.tidal.com/desktop/TIDAL.arm64.dmg";
                hash = "sha256-6v0HibrCYDn6uXdGwCzRxB1I7dToQwsRpNkuZO6qGAk=";
              };

              nativeBuildInputs = [pkgs.undmg];
              sourceRoot = ".";
              strictDeps = true;
              __structuredAttrs = true;
              dontStrip = true;

              installPhase = ''
                runHook preInstall
                mkdir -p $out/Applications
                cp -r *.app $out/Applications
                runHook postInstall
              '';
            }
          else null;

        # Upstream PR 255 signs the app with codesign, but codesign is not in the build sandbox.
        upstream =
          if pkgs.stdenv.hostPlatform.isDarwin
          then
            (pkgs.callPackage (inputs.tidaluna.outPath + "/nix/darwin-package.nix") {tidal = latestTidal;})
            .overrideAttrs (old: {
              postInstall = ''
                ${lib.replaceStrings
                  [''codesign --force --deep --sign - "$out/Applications/TIDAL.app"'']
                  [''echo "tidaluna: skipped codesign, no codesign tool in the build sandbox"'']
                  (old.postInstall or "")}

                # Electron reports this package.json version to Squirrel, so without
                # syncing it TIDAL sees Luna's 1.x version as older and keeps prompting
                # for an update it cannot apply.
                appDir="$out/Applications/TIDAL.app/Contents/Resources/app"
                chmod u+w "$appDir"
                ${pkgs.jq}/bin/jq --arg version "${latestTidal.version}" '.version = $version' \
                  "$appDir/package.json" > "$TMPDIR/package.json"
                mv "$TMPDIR/package.json" "$appDir/package.json"
                chmod 0444 "$appDir/package.json"
                chmod u-w "$appDir"
              '';
            })
          else inputs.tidaluna.packages.${pkgs.stdenv.hostPlatform.system}.default;
      in
        upstream;
      stores = [
        "https://github.com/meowarex/TidalLuna-Plugins/releases/download/latest/store.json"
        "https://github.com/Inrixia/luna-plugins/releases/download/dev/store.json"
        "https://release.radiant-lyrics.org/store.json"
      ];

      plugins = [
        # "meowarex.radiant-lyrics"
        "Song Downloader"
        "NoBuffer"
        "ListenBrainz"
        "DiscordRPC"
      ];

      # To list store names and keys: const idb = await luna.core.ReactiveStore.getStore("@luna/pluginStorage").dump(); console.log(JSON.stringify(idb, null, 2));
      storage = {
        "@luna/pluginStorage" = {
          # "RadiantLyrics" = {
          #   "lyricsGlowEnabled" = true;
          #   "textGlow" = 20;
          #   "lyricsStyle" = 2;
          #   "lyricsFontSize" = 100;
          #   "blurInactive" = true;
          #   "contextAwareLyrics" = true;
          #   "bubbledLyrics" = true;
          #   "romanizeLyrics" = false;
          #   "aiSyllables" = false;
          #   "syllableStyle" = 0;
          #   "syllableLogging" = false;
          #   "lyricsOffsetMs" = 0;
          #   "hideUIEnabled" = true;
          #   "playerBarVisible" = false;
          #   "qualityProgressColor" = false;
          #   "integratedSeekBar" = false;
          #   "floatingPlayerBar" = true;
          #   "playerBarRadius" = 15;
          #   "playerBarSpacing" = 4;
          #   "playerBarBlur" = true;
          #   "playerBarBlurAmount" = 15;
          #   "playerBarTintEnabled" = true;
          #   "playerBarTint" = 5;
          #   "playerBarTintColor" = "#000000";
          #   "playerBarTintCustomColors" = [];
          #   "backdropEnabled" = false;
          #   "backdropStyle" = 0;
          #   "backdropPlaybackReactive" = true;
          #   "CoverEverywhere" = true;
          #   "performanceMode" = false;
          #   "backdropOpacity" = 100;
          #   "backdropWarp" = 10;
          #   "backdropBlurPasses" = 6;
          #   "backdropSpeed" = 175;
          #   "backdropContrast" = 125;
          #   "backdropSaturation" = 125;
          #   "backdropDithering" = 15;
          #   "backdropScale" = 100;
          #   "backdropDarken" = 8;
          # };
          "SongDownloader" = {
            "downloadQuality" = "HI_RES_LOSSLESS";
            "pathFormat" = "{artist} - {album} - {title}";
            "useRealMAX" = true;
          };
        };
      };
    };
  };
}
