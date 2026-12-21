{ pkgs, ... }:
{
  environment.systemPackages = with pkgs; [
    android-tools
    gh
    git
    lazygit
    nodejs # provides npm

    # nix
    devenv
    nixfmt
    alejandra
    nixd

    # lua
    stylua
    lua-language-server

    # web
    vscode-langservers-extracted
    oxfmt
    oxlint

    bash-language-server
    shellcheck
  ];
}
