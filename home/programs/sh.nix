{ lib, pkgs, ... }:
{
  home = {
    sessionVariables = {
      EDITOR = "nvim";
      TERMINAL = "foot";
      PAGER = "nvim +Man!";
    };

    shellAliases = {
      v = "nvim";
      n = "nvim";
      gp = "git pull";
      gs = "git status";
      gP = "git push";
      oc = "opencode";
      ns = "${lib.getExe pkgs.nh} os switch --accept-flake-config";
      hs = "${lib.getExe pkgs.nh} home switch --accept-flake-config -b backup";
      gc = "git commit -m";
      rm = "trash";
      cp = "cp -i";
      mv = "mv -i";
      mkdir = "mkdir -p";
    };
  };

  programs = {
    bash.enable = true; # needed to load env in compositor

    carapace = {
      enable = true;
      environment.CARAPACE_MATCH = true;
    };

    starship = {
      enable = true;
      presets = [ "no-runtime-versions" ];
      settings.package.disabled = true;
    };

    zsh = {
      enable = true;
      defaultKeymap = "viins";
      completionInit = ''
        autoload -U compinit && compinit
        zstyle ':completion:*' matcher-list 'm:{a-zA-Z}={A-Za-z}'
      '';
      localVariables.KEYTIMEOUT = "1";
      historySubstringSearch.enable = true;
      syntaxHighlighting.enable = true;
      autosuggestion = {
        enable = true;
        strategy = [ "completion" ];
      };
      history = {
        ignoreDups = true;
        saveNoDups = true;
      };
    };
  };
}
