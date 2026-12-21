{ pkgs, ... }:
{
  environment.sessionVariables.CODEX_HOME = "$HOME/.config/codex";

  environment.systemPackages = with pkgs; [
    android-tools
    antigravity-cli
    codex
    gh
    git
    grok-build
    lazygit
    nodejs # provides npm
    opencode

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
