{ pkgs, inputs, ... }: {
  home.packages = [
    inputs.rex-rune.packages.${pkgs.stdenv.hostPlatform.system}.default
    inputs.rexia.packages.${pkgs.stdenv.hostPlatform.system}.default
  ];
}
