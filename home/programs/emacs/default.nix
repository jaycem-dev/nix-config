{
  config,
  pkgs,
  ...
}:
let
  configFiles = [
    "agents.el"
    "completion.el"
    "early-init.el"
    "evil-binds.el"
    "init.el"
    "org.el"
    "programming.el"
    "terminal.el"
  ];
in
{
  services.emacs = {
    enable = true;
    defaultEditor = true;
    startWithUserSession = "graphical";
  };

  programs.emacs = {
    enable = true;
    package = pkgs.emacs-pgtk; # wayland build

    extraPackages = epkgs: [
      epkgs.agent-shell
      epkgs.agent-shell-attention
      epkgs.apheleia
      epkgs.colorful-mode
      epkgs.corfu
      epkgs.doom-modeline
      epkgs.ef-themes
      epkgs.elfeed
      epkgs.evil
      epkgs.evil-collection
      epkgs.ghostel
      epkgs.evil-ghostel
      epkgs.magit
      epkgs.forge
      epkgs.modus-themes
      epkgs.nerd-icons-dired
      epkgs.nix-ts-mode
      epkgs.orderless
      epkgs.treesit-grammars.with-all-grammars
      (epkgs.melpaBuild {
        pname = "au-themes";
        version = "0.6.0";
        src = pkgs.fetchFromGitHub {
          owner = "szymonwilczek";
          repo = "au-themes";
          rev = "43382274b5633bc7c7efe001b8176af952fab03b";
          hash = "sha256-YGqdz0/FCY/iz3vWVnpqmVdiC+u6l9gHz+9gxYGZjg0=";
        };
        packageRequires = [ epkgs.modus-themes ];
      })
    ];
  };

  xdg.configFile = builtins.listToAttrs (
    map (file: {
      name = "emacs/${file}";
      value.source = config.lib.file.mkOutOfStoreSymlink "${config.home.homeDirectory}/Projects/nix-config/home/programs/emacs/el/${file}";
    }) configFiles
  );
}
