{ osConfig, pkgs, ... }:
let
  border = if osConfig.customSettings.theme.borderRadius == 0 then "single" else "rounded";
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
      codediff-nvim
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
