{ pkgs, ... }:
{
  environment.systemPackages = with pkgs; [
    adw-gtk3
    bibata-cursors
    papirus-icon-theme
  ];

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
