export EDITOR=${EDITOR:-vim}
export ZSH="${${(%):-%x}:A:h}/plugins/oh-my-zsh"
ZSH_CACHE_DIR="${XDG_CACHE_HOME:-$HOME/.cache}/oh-my-zsh"

ZSH_THEME=robbyrussell
COMPLETION_WAITING_DOTS=true
plugins=(git docker)
zstyle ':omz:update' mode disabled

# Add host-specific settings or change plugins before Oh My Zsh starts.
if [[ -r ${ZDOTDIR:-$HOME}/.zshrc.local ]]; then
    source "${ZDOTDIR:-$HOME}/.zshrc.local"
fi

if [[ -r $ZSH/oh-my-zsh.sh ]]; then
    source "$ZSH/oh-my-zsh.sh"
else
    HISTFILE=${HISTFILE:-"${ZDOTDIR:-$HOME}/.zsh_history"}
    HISTSIZE=10000
    SAVEHIST=10000
    setopt HIST_IGNORE_DUPS SHARE_HISTORY
    autoload -Uz compinit
    compinit
    PROMPT='%n@%m %~ %# '
fi
