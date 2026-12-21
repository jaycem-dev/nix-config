{ pkgs, ... }:
{
  environment.systemPackages = [ pkgs.bibata-cursors ];

  fonts = {
    enableDefaultPackages = true;

    fontconfig.defaultFonts = {
      sansSerif = [ "Geist" ];
      serif = [ "Geist Serif" ];
      monospace = [ "Geist Mono" ];
    };

    packages = with pkgs; [
      font-awesome
      jetbrains-mono
      geist-font
      nerd-fonts.symbols-only
    ];
  };
}
