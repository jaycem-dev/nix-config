export TERMINAL="kitty"
export CARAPACE_MATCH=true

HISTSIZE=10000
SAVEHIST=10000
HISTFILE="$HOME/.zsh_history"

setopt HIST_FCNTL_LOCK HIST_IGNORE_DUPS HIST_IGNORE_SPACE HIST_SAVE_NO_DUPS
setopt SHARE_HISTORY NO_APPEND_HISTORY

alias cp='cp -i'
alias gP='git push'
alias gc='git commit -m'
alias gp='git pull'
alias gs='git status'
alias mkdir='mkdir -p'
alias mv='mv -i'
alias n=nvim
alias oc=opencode
alias rm=trash
alias v=nvim

bindkey "^[[A" history-search-backward
bindkey "^[[B" history-search-forward

eval "$(starship init zsh)"
eval "$(zoxide init zsh)"
source <(carapace _carapace zsh)
source zsh-autosuggestions
source zsh-syntax-highlighting
