{ pkgs, ... }:
{
  fonts = {
    enableDefaultPackages = true;

    packages = with pkgs; [
      font-awesome
      jetbrains-mono
      geist-font
      nerd-fonts.symbols-only
    ];
  };
}
