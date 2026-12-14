# Path to your oh-my-zsh configuration.
ZSH=$HOME/.oh-my-zsh

# Kein oh-my-zsh-Theme, den Prompt macht Starship (siehe unten)
ZSH_THEME=""

# Hide username in prompt
DEFAULT_USER=$(whoami)

# Which plugins would you like to load? (plugins can be found in ~/.oh-my-zsh/plugins/*)
# Custom plugins may be added to ~/.oh-my-zsh/custom/plugins/
# Example format: plugins=(rails git textmate ruby lighthouse)
plugins=(git laravel composer macos)

# Keine doppelten PATH-Einträge
typeset -U path PATH

# Docker-Completions vor oh-my-zsh eintragen, damit compinit nur einmal läuft
[ -d "$HOME/.docker/completions" ] && fpath=("$HOME/.docker/completions" $fpath)

source $ZSH/oh-my-zsh.sh

#set numeric keys
# 0 . Enter
bindkey -s "^[Op" "0"
bindkey -s "^[Ol" "."
bindkey -s "^[OM" "^M"
# 1 2 3
bindkey -s "^[Oq" "1"
bindkey -s "^[Or" "2"
bindkey -s "^[Os" "3"
# 4 5 6
bindkey -s "^[Ot" "4"
bindkey -s "^[Ou" "5"
bindkey -s "^[Ov" "6"
# 7 8 9
bindkey -s "^[Ow" "7"
bindkey -s "^[Ox" "8"
bindkey -s "^[Oy" "9"
# + -  * /
bindkey -s "^[Ok" "+"
bindkey -s "^[Om" "-"
bindkey -s "^[Oj" "*"
bindkey -s "^[Oo" "/"

# Load the shell dotfiles, and then some:
# * ~/.dotfiles-custom can be used for other settings you don’t want to commit.
for file in ~/.dotfiles/shell/.{exports,aliases,functions}; do
    [ -r "$file" ] && [ -f "$file" ] && source "$file"
done

for file in ~/.dotfiles-custom/shell/.{exports,aliases,functions,zshrc}; do
    [ -r "$file" ] && [ -f "$file" ] && source "$file"
done
unset file

# Import ssh keys in keychain
ssh-add --apple-load-keychain 2>/dev/null

# Setup xdebug
export XDEBUG_CONFIG="idekey=PHPSTORM"

# Android SDK
export ANDROID_HOME=$HOME/Library/Android/sdk
export PATH=$PATH:$ANDROID_HOME/platform-tools:$ANDROID_HOME/emulator

# Extra paths
export PATH="$HOME/.composer/vendor/bin:$PATH"
export PATH=/usr/local/bin:$PATH
export PATH=/opt/homebrew/bin:$PATH
export PATH=/opt/homebrew/sbin:$PATH
export PATH=/Users/jonas/Library/Python/3.11/bin:$PATH

export UID=$(id -u)
export GID=$(id -g)

export NVM_DIR="$HOME/.nvm"
# nvm.sh ist langsam: Standard-Node direkt in den PATH, nvm selbst erst beim ersten Aufruf laden
load_nvm() {
    unset -f nvm load_nvm
    [ -s "$NVM_DIR/nvm.sh" ] && \. "$NVM_DIR/nvm.sh" "$@"
    [ -s "$NVM_DIR/bash_completion" ] && \. "$NVM_DIR/bash_completion"
}
nvm() { load_nvm --no-use; nvm "$@"; }

nvm_default=""
[ -r "$NVM_DIR/alias/default" ] && nvm_default=$(<"$NVM_DIR/alias/default")
# Neueste installierte Version, die zum Alias passt (z. B. 26 oder 26.12.1)
nvm_bin=($NVM_DIR/versions/node/v${nvm_default#v}(|.*)/bin(NnOn))
if [[ -n "$nvm_default" && -n "$nvm_bin[1]" ]]; then
    path=("$nvm_bin[1]" $path)
else
    load_nvm # Alias wie lts/* oder node: nvm selbst auflösen lassen
fi
unset nvm_default nvm_bin

# Ruby
if [ -d "/opt/homebrew/opt/ruby/bin" ]; then
    export PATH=/opt/homebrew/opt/ruby/bin:$PATH
    path=(/opt/homebrew/lib/ruby/gems/*/bin(NnOn) $path)
fi

# uv tools und andere Nutzer-Binaries
export PATH="$PATH:$HOME/.local/bin"
export PATH="/opt/homebrew/opt/libpq/bin:$PATH"

# opencode
export PATH="$HOME/.opencode/bin:$PATH"

# direnv
command -v direnv >/dev/null && eval "$(direnv hook zsh)"

# Unity CLI
if [ -f "/Users/jonas/.unity/env" ]; then . "/Users/jonas/.unity/env"; fi

# Interaktive Helfer. Reihenfolge ist wichtig: fzf, fzf-tab, autosuggestions, syntax-highlighting zuletzt
if [[ -t 0 && -t 1 && -o zle ]]; then # nur mit echtem Terminal, nicht bei zsh -ic
    # fzf: Ctrl+R History, Ctrl+T Dateien (Alt+C aus, Option wird für Sonderzeichen gebraucht)
    if command -v fzf >/dev/null; then
        export FZF_DEFAULT_OPTS="--height=50% --layout=reverse --border --color=16"
        export FZF_DEFAULT_COMMAND="fd --type f --hidden --exclude .git"
        export FZF_CTRL_T_COMMAND="$FZF_DEFAULT_COMMAND"
        export FZF_CTRL_T_OPTS="--preview 'bat --color=always --style=numbers --line-range=:200 {}'"
        FZF_ALT_C_COMMAND= source <(fzf --zsh)
    fi

    # Tab-Vervollständigung als durchsuchbare Liste
    if [ -r /opt/homebrew/opt/fzf-tab/share/fzf-tab/fzf-tab.zsh ]; then
        source /opt/homebrew/opt/fzf-tab/share/fzf-tab/fzf-tab.zsh
        zstyle ':completion:*' menu no
        zstyle ':completion:*:descriptions' format '[%d]'
        zstyle ':fzf-tab:*' use-fzf-default-opts yes
        zstyle ':fzf-tab:complete:(cd|z):*' fzf-preview 'eza -1 --color=always --icons $realpath'
    fi

    # zoxide: z <teil> springt, zi wählt aus
    command -v zoxide >/dev/null && eval "$(zoxide init zsh)"
    command -v starship >/dev/null && eval "$(starship init zsh)"

    for file in /opt/homebrew/share/{zsh-autosuggestions/zsh-autosuggestions,zsh-syntax-highlighting/zsh-syntax-highlighting}.zsh; do
        [ -r "$file" ] && source "$file"
    done
    unset file
fi
