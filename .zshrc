# Clone zcomet if necessary
if [[ ! -f ${ZDOTDIR:-${HOME}}/.zcomet/bin/zcomet.zsh ]]; then
    command git clone https://github.com/agkozak/zcomet.git ${ZDOTDIR:-${HOME}}/.zcomet/bin
fi
source ${ZDOTDIR:-${HOME}}/.zcomet/bin/zcomet.zsh

# LS_COLORS pre-generated with: vivid generate tokyonight-night > ~/.lscolors
source ~/.lscolors
export LS_COLORS

# Rebuild the completion dump at most once a day; otherwise trust the cache.
setopt extended_glob
autoload -Uz compinit
if [[ -n ${ZDOTDIR:-$HOME}/.zcompdump(#qN.mh+24) ]]; then
    compinit
else
    compinit -C
fi
# cmp opts
zstyle ':completion:*' menu select # tab opens cmp menu
zstyle ':completion:*' special-dirs true # force . and .. to show in cmp menu
zstyle ':completion:*' list-colors ${(s.:.)LS_COLORS} ma=0\;33 # colorize cmp menu
# zstyle ':completion:*' file-list true # more detailed list
zstyle ':completion:*' squeeze-slashes false # explicit disable to allow /*/ expansion

autoload -U colors && colors

# Plugins
zcomet load zsh-users/zsh-syntax-highlighting
zcomet load Aloxaf/fzf-tab
zstyle ':completion:*:git-checkout:*' sort false
# preview directory's content with exa when completing cd
zstyle ':fzf-tab:complete:cd:*' fzf-preview 'eza -1 --color=always $realpath'

# User configuration

# History
HISTFILE=~/.zsh_history
HISTSIZE=10000
SAVEHIST=10000
setopt INC_APPEND_HISTORY SHARE_HISTORY HIST_IGNORE_ALL_DUPS
setopt HIST_IGNORE_SPACE # commands starting with a space are not saved

send() {
    curl -x 127.0.0.1:5444 "http://$1"
}

# fzf
source <(fzf --zsh) # allow for fzf history widget

# main opts
setopt auto_menu menu_complete # autocmp first menu match
setopt autocd # type a dir to cd
setopt auto_param_slash # when a dir is completed, add a / instead of a trailing space
setopt no_case_glob no_case_match # make cmp case insensitive
setopt globdots # include dotfiles
setopt extended_glob # match ~ # ^
setopt interactive_comments # allow comments in shell
setopt prompt_sp # autoclean blanklines
stty stop undef # disable accidental ctrl s

# autoload -U colors && colors

# Command prompt
precmd() {
    EXIT_STT=$?
    PWD_LENGTH=$((${#PWD}-12))
    SHORT_PWD=$(pwd | tr '/' ' ' | awk '{printf(".../%s/%s", $(NF-1), $(NF))}')

    FIRSTBGCOLOR=127
    FIRSTFGCOLOR=15
    SECONDBGCOLOR=164
    SECONDFGCOLOR=15
    THIRDBGCOLOR=134
    THIRDFGCOLOR=15
    ERRORCOLOR=red
    OKCOLOR=cyan

    PS1_NAME=$(if [[ $COLUMNS -ge 60 && $PWD_LENGTH -lt $(($COLUMNS - 38)) ]] then printf "%%F{$FIRSTBGCOLOR}%%f%%K{$FIRSTBGCOLOR}%%F{$FIRSTFGCOLOR} %%n %%f%%F{$FIRSTBGCOLOR}%%K{$SECONDBGCOLOR}%%f%%k%%K{$SECONDBGCOLOR}%%F{$SECONDFGCOLOR} %%~ %%f%%k"; elif [[ $COLUMNS -lt 60 && $PWD_LENGTH -lt $COLUMNS ]]  then printf "%%F{$SECONDBGCOLOR}%%f%%K{$SECONDBGCOLOR}%%F{$SECONDFGCOLOR} %%~ %%f%%k" ;elif [[ $COLUMNS -ge 60 && $PWD_LENGTH -ge $(($COLUMNS - 38)) ]]; then printf "%%F{$FIRSTBGCOLOR}%%f%%K{$FIRSTBGCOLOR}%%F{$FIRSTFGCOLOR} %%n %%f%%F{$FIRSTBGCOLOR}%%K{$SECONDBGCOLOR}%%f%%k%%K{$SECONDBGCOLOR}%%F{$SECONDFGCOLOR} %s %%f%%k" $SHORT_PWD; else printf "%%F{$SECONDBGCOLOR}%%f%%K{$SECONDBGCOLOR}%%F{$SECONDFGCOLOR} %s%%f%%k" $SHORT_PWD; fi)

    PS1_BRANCH=$(if [ -n "$VIRTUAL_ENV" ]; then printf "󰌠 %s" $(basename "$VIRTUAL_ENV"); elif git rev-parse --is-inside-work-tree >/dev/null 2>&1 && [[ $COLUMNS -ge 60 ]]; then printf " %s" $(git branch --show-current); elif [ $COLUMNS -ge 60 ]; then echo "󰥔 %T"; fi)

    PS1_STATUS=$(if [[ $EXIT_STT -eq 0 ]]; then echo "%F{$OKCOLOR} 󰣇 %f"; else echo "%F{$ERRORCOLOR} 󰣇 %f"; fi)

    PS1_INCOGNITO="$(if [[ -z $HISTFILE ]]; then echo "%F{$THIRDBGCOLOR} 󰗹%f"; fi)"
    NEWLINE=$'\n'

    PROMPT=${debian_chroot:+($debian_chroot)}$PS1_NAME%F{015}%F{$SECONDBGCOLOR}%K{$THIRDBGCOLOR}%f%F{$THIRDFGCOLOR}$PS1_BRANCH%f%k%F{$THIRDBGCOLOR}%f$PS1_INCOGNITO$NEWLINE$PS1_STATUS%F{cyan}󰅂%f\

    }
setopt PROMPT_SUBST
setopt TRANSIENT_RPROMPT

# Alias

alias ll='eza -l'
alias la='eza -a'
alias l='eza'
alias ls='eza'
alias tonto='echo no hablas de nacho, eso esta claro'
alias givemeass='objdump -drwC -Mintel'
alias nv="nvim"
alias v="nvim"
alias fullgrind='valgrind --leak-check=full -s --track-origins=yes'
alias pls=sudo
alias thanks='echo de nada'
alias greprec='grep -rn . -e'
alias kittyconf='nv ~/.config/kitty/kitty.conf'
alias py="python3"
alias heaviestfiles="sudo find / -type f -size +500M 2>/dev/null | xargs du -h | sort -hr | head -20"
alias brainrot="mpv --vo=kitty --really-quiet ~/.local/share/nvim/lazy/brainrot.nvim/brainrot.mp4"
alias image="kitty +kitten icat"
alias diffk="kitty +kitten diff"
alias myip="curl http://ipecho.net/plain; echo"
alias zotyalbum='zotify --output "new/{artist}/{album}/{track_number}-{artists} - {song_name}"'
alias rt='trash'
alias c=clear
alias g=git
alias incognito="if [[ -z \$HISTFILE ]]; then HISTFILE=$HISTFILE; else unset HISTFILE; fi"

# KEYBINDINGS
# zle -al to see all keybindings
bindkey '\e[1;5C' forward-word  # Ctrl + Right Arrow
bindkey '\e[1;5D' backward-word # Ctrl + Left Arrow
bindkey '^H' backward-kill-word	# Ctrl + Basckspace
bindkey "^[[3~" delete-char	# Delete
bindkey "^[[3;5~" kill-word	# Ctrl + Delete

bindkey -e # emacs mode

# ZOXIDE setup
eval "$(zoxide init zsh)"

# Environment
export EDITOR="nvim"
export TERMINAL="kitty"
export BROWSER="librewolf"
export MANPAGER='nvim +Man!'
export PATH="$PATH:$HOME/.custom_commands:$HOME/.local/bin"

# direnv: loads per-project environments from .envrc (use flake / use nix)
eval "$(direnv hook zsh)"

# CoJudge CLI
alias cojudge='node $HOME/Desktop/Programming/cojudge/bin/cojudge'
