{ pkgs, inputs, ... }: {
  home.packages = [
    inputs.rex-rune.packages.${pkgs.stdenv.hostPlatform.system}.default
  ];
}
