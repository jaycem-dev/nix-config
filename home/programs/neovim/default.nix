{ config, pkgs, ... }:
let
  border = if config.userSettings.theme.borderRadius == 0 then "single" else "rounded";
  # not in nixpkgs (no PR yet), so build from the repo
  org-nvim = pkgs.vimUtils.buildVimPlugin {
    name = "org.nvim";
    # full discovery trips over org.nvim's lazy module loader; the entry point is the real check
    nvimRequireCheck = "org";
    src = pkgs.fetchFromGitHub {
      owner = "xheisenbugx";
      repo = "org.nvim";
      rev = "v3.9.1";
      hash = "sha256-dkc+sCOuJoXOQgCx8lzviqYG071OKAjRsWe5cBRF8pg=";
    };
  };
  # TODO: drop once Neovim supports OSC 7577 upstream; also remove the
  # vim.g.osc7577 setting in initLua below.
  # https://github.com/neovim/neovim/issues/42995
  # not in nixpkgs yet
  nvim-osc7577 = pkgs.vimUtils.buildVimPlugin {
    name = "nvim-osc7577";
    nvimRequireCheck = "osc7577";
    src = pkgs.fetchFromGitHub {
      owner = "jeffrom";
      repo = "nvim-osc7577";
      rev = "fed5752f1249723f73495e7fc36ae6feff011002";
      hash = "sha256-MDeYcc+/dZai8I1fmfPH7/2V6NqbQKvxvcW7CzSwieU=";
    };
  };
in
{
  programs.neovim = {
    enable = true;
    defaultEditor = true;
    vimAlias = true;
    viAlias = true;

    plugins = with pkgs.vimPlugins; [
      blink-cmp
      conform-nvim
      copilot-vim
      diffview-nvim
      flash-nvim
      friendly-snippets
      fzf-lua
      mini-ai
      mini-diff
      mini-icons
      mini-pairs
      mini-surround
      neogit
      nvim-colorizer-lua
      nvim-lspconfig
      nvim-osc7577
      nvim-treesitter.withAllGrammars
      oil-nvim
      org-nvim
      render-markdown-nvim
      which-key-nvim
    ];

    extraPackages = with pkgs; [
      fd
      fzf
      ripgrep
    ];

    initLua = ''
      -- nvim-osc7577: report the resume command, otherwise it uses /nix/store.
      -- Keep session files in the global state directory, not per project. This
      -- path must match the `resume.trust.nvim` rule in the Rex config.
      vim.g.osc7577 = {
        cmd = "nvim",
        dir = "${config.xdg.stateHome}/nvim/osc7577",
      }
      vim.opt.winborder = "${border}"
      vim.opt.pumborder = "${border}"
      ${builtins.readFile ./lua/main.lua}
      ${builtins.readFile ./lua/statusline.lua}
      ${builtins.readFile ./lua/picker.lua}
      ${builtins.readFile ./lua/languages.lua}
      ${builtins.readFile ./lua/keymaps.lua}
    '';
  };
}
