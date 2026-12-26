# Powerlevel10k instant prompt. Keep near the top; anything needing console
# input must go above this block.
if [[ -r "${XDG_CACHE_HOME:-$HOME/.cache}/p10k-instant-prompt-${(%):-%n}.zsh" ]]; then
  source "${XDG_CACHE_HOME:-$HOME/.cache}/p10k-instant-prompt-${(%):-%n}.zsh"
fi

has() { (( $+commands[$1] )) }
typeset -U path PATH   # no duplicate PATH entries

####################################
# PATH
####################################
export HOMEBREW_NO_AUTO_UPDATE=1
for _brew in /opt/homebrew/bin/brew /usr/local/bin/brew; do
  [[ -x $_brew ]] && { eval "$($_brew shellenv)"; break; }
done
unset _brew

export GOPATH="$HOME/go"
export GOBIN="$GOPATH/bin"
export ANDROID_HOME="$HOME/Library/Android/sdk"

# (N) drops entries that don't exist on this machine
path=(
  $HOME/bin(N)
  $HOME/.local/bin(N)
  /opt/nvim-linux64/bin(N)
  /usr/local/go/bin(N)
  $path
  $GOBIN
  $ANDROID_HOME/emulator(N)
  $ANDROID_HOME/platform-tools(N)
)

####################################
# oh-my-zsh
####################################
export ZSH="$HOME/.oh-my-zsh"
[[ -z $TMUX ]] && export TERM="xterm-256color"

DEFAULT_USER="$USER"   # hide user@host in the prompt when local
POWERLEVEL9K_LEFT_PROMPT_ELEMENTS=(context virtualenv dir vcs)
POWERLEVEL9K_VIRTUALENV_BACKGROUND=107
ZSH_THEME="powerlevel10k/powerlevel10k"
HIST_STAMPS="mm/dd/yyyy"

# zsh-autosuggestions and you-should-use are cloned into ~/.oh-my-zsh/custom/plugins
plugins=(
  wp-cli
  git
  git-flow
  history-substring-search
  zsh-autosuggestions
  colored-man-pages
  colorize
  dircycle
  dirhistory
  you-should-use
)
[[ $OSTYPE == linux* ]] && plugins+=(ssh-agent)
zstyle ':completion:*:*:make:*' tag-order 'targets'

source $ZSH/oh-my-zsh.sh

####################################
# Shell behaviour
####################################
setopt hist_ignore_dups HIST_IGNORE_ALL_DUPS HIST_FIND_NO_DUPS
ulimit -n 8096
autoload -U zmv

bindkey -v
bindkey -M vicmd 'k' history-substring-search-up
bindkey -M vicmd 'j' history-substring-search-down

####################################
# Tools
####################################
# bat is called batcat on Debian/Ubuntu
if has bat; then BAT=bat; elif has batcat; then BAT=batcat; else BAT=; fi
if [[ -n $BAT ]]; then
  alias cat="$BAT"
  export MANPAGER="sh -c 'col -bx | $BAT -l man -p'"
  export MANROFFOPT="-c"
  export FZF_CTRL_T_OPTS="--preview \"$BAT {} --theme OneHalfDark --color=always\" --height 100%"
fi

if has mvim; then
  alias m="mvim" vi="mvim -v" vim="mvim -v"
  export EDITOR='vim'
elif has nvim; then
  export EDITOR='nvim'
else
  export EDITOR='vim'
fi

has htop && alias top='htop'

# mattermost's `make test` uses $GO; richgo gives nicer output
has richgo && export GO="$commands[richgo]"

source $HOME/.zsh.aliases
source $HOME/.zsh.functions

# fzf (default command is also used by vim :Files; --hidden would include .git)
export FZF_PREVIEW_PREVIEW_BAT_THEME='TwoDark'
export FZF_DEFAULT_COMMAND='rg --files'
export FZF_CTRL_T_COMMAND='rg --files --hidden'
if [[ -f ~/.fzf.zsh ]]; then
  source ~/.fzf.zsh
elif has fzf && fzf --zsh &>/dev/null; then
  source <(fzf --zsh)
fi

[[ -f ~/.iterm2_shell_integration.zsh ]] && source ~/.iterm2_shell_integration.zsh

# nvm: Homebrew or standard install
export NVM_DIR="$HOME/.nvm"
for _nvm in "$HOMEBREW_PREFIX/opt/nvm/nvm.sh" "$NVM_DIR/nvm.sh"; do
  [[ -s $_nvm ]] && { source "$_nvm"; break; }
done
unset _nvm

# Auto-switch node version based on .nvmrc
if (( $+functions[nvm_find_nvmrc] )); then
  autoload -U add-zsh-hook
  load-nvmrc() {
    local nvmrc_path="$(nvm_find_nvmrc)"
    [[ -n $nvmrc_path ]] || return 0
    local wanted="$(nvm version "$(<"$nvmrc_path")")"
    if [[ $wanted == "N/A" ]]; then
      nvm install
    elif [[ $wanted != "$(nvm version)" ]]; then
      nvm use
    fi
  }
  add-zsh-hook chpwd load-nvmrc
  load-nvmrc
fi

# Machine-specific and private settings (not in git)
[[ -f ~/.private.zsh ]] && source ~/.private.zsh

# To customize the prompt, run `p10k configure` or edit ~/.p10k.zsh.
[[ -f ~/.p10k.zsh ]] && source ~/.p10k.zsh

# zoxide replaces cd; keep last
has zoxide && eval "$(zoxide init --cmd cd zsh)"

# vim:foldmethod=marker:foldlevel=0
