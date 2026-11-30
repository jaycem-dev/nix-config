{
  nixpkgs.overlays = [
    # Duckstation appimage
    (
      final: prev:
      let
        # Upstream no longer attaches Linux AppImages to versioned releases; they
        # are only published under the moving "latest" (stable) and "preview"
        # channel tags. Bump the hashes when a new stable build is published.
        v = "latest";
        src = prev.fetchurl (
          if prev.stdenv.hostPlatform.system == "aarch64-linux" then
            {
              url = "https://github.com/stenzek/duckstation/releases/download/${v}/DuckStation-arm64.AppImage";
              hash = "sha256-PNnoRlppeemO6mn1xRLUdkufH52MxYQiZl7t5LCj4EU=";
            }
          else
            {
              url = "https://github.com/stenzek/duckstation/releases/download/${v}/DuckStation-x64.AppImage";
              hash = "sha256-wTZu5ZM9gKnffsM3vwI9puuvklGLZd+KdsDcwXexeoI=";
            }
        );
        extracted = prev.appimageTools.extract {
          pname = "duckstation";
          version = v;
          inherit src;
        };
      in
      {
        duckstation = prev.appimageTools.wrapType2 {
          pname = "duckstation";
          version = v;
          inherit src;
          extraInstallCommands = ''
            mkdir -p $out/share/applications $out/share/icons/hicolor/256x256/apps
            cp ${extracted}/*.desktop $out/share/applications/
            substituteInPlace $out/share/applications/*.desktop \
              --replace 'Exec=duckstation-qt' 'Exec=duckstation' \
              --replace 'TryExec=duckstation-qt' 'TryExec=duckstation'
            cp ${extracted}/*.png $out/share/icons/hicolor/256x256/apps/
          '';
          meta = {
            description = "PS1 emulator";
            homepage = "https://github.com/stenzek/duckstation";
            mainProgram = "duckstation";
          };
        };
      }
    )
  ];
}
