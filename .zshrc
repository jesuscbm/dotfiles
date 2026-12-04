# Clone zcomet if necessary
if [[ ! -f ${ZDOTDIR:-${HOME}}/.zcomet/bin/zcomet.zsh ]]; then
    command git clone https://github.com/agkozak/zcomet.git ${ZDOTDIR:-${HOME}}/.zcomet/bin
fi
source ${ZDOTDIR:-${HOME}}/.zcomet/bin/zcomet.zsh

# LS_COLORS pre-generated with: vivid generate ansi (uses the terminal palette, so it follows the Dux Shell theme)
source ~/.lscolors
export LS_COLORS

# Rebuild the completion dump at most once a day; otherwise trust the cache.
setopt extended_glob # match ~ # ^ (needed here for the (#q...) qualifier below)
setopt no_nomatch    # a pattern that matches nothing is passed as typed (git HEAD^, nixpkgs#pkg)
autoload -Uz compinit
if [[ -n ${ZDOTDIR:-$HOME}/.zcompdump(#qN.mh+24) ]]; then
    compinit && touch ${ZDOTDIR:-$HOME}/.zcompdump # compinit leaves the date alone if nothing changed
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

# Init scripts of fzf, zoxide and direnv, cached: running them on every shell cost ~40 ms.
# The cache is keyed on the binary's resolved path, so a Nix upgrade regenerates it.
_cached_init() { # _cached_init NAME COMMAND...
    local bin=${commands[$2]:A} cache=${XDG_CACHE_HOME:-$HOME/.cache}/zsh/init-$1.zsh
    if [[ ! -s $cache || $(<$cache.key 2>/dev/null) != $bin ]]; then
        mkdir -p ${cache:h}; "${@:2}" >| $cache; print -r -- $bin >| $cache.key; zcompile $cache
    fi
    source $cache
}

# fzf
_cached_init fzf fzf --zsh # allow for fzf history widget

# main opts
setopt auto_menu menu_complete # autocmp first menu match
setopt autocd # type a dir to cd
setopt auto_param_slash # when a dir is completed, add a / instead of a trailing space
setopt no_case_glob no_case_match # make cmp case insensitive
setopt globdots # include dotfiles
setopt interactive_comments # allow comments in shell
setopt prompt_sp # autoclean blanklines
stty stop undef # disable accidental ctrl s

# autoload -U colors && colors

# Command prompt
precmd() {
    EXIT_STT=$?
    PWD_LENGTH=$((${#PWD}-12))
    SHORT_PWD=".../${PWD:h:t}/${PWD:t}"

    FIRSTBGCOLOR=127
    FIRSTFGCOLOR=15
    SECONDBGCOLOR=164
    SECONDFGCOLOR=15
    THIRDBGCOLOR=134
    THIRDFGCOLOR=15
    ERRORCOLOR=red
    OKCOLOR=cyan

    if [[ $COLUMNS -ge 60 && $PWD_LENGTH -lt $(($COLUMNS - 38)) ]] then printf -v PS1_NAME "%%F{$FIRSTBGCOLOR}%%f%%K{$FIRSTBGCOLOR}%%F{$FIRSTFGCOLOR} %%n %%f%%F{$FIRSTBGCOLOR}%%K{$SECONDBGCOLOR}%%f%%k%%K{$SECONDBGCOLOR}%%F{$SECONDFGCOLOR} %%~ %%f%%k"; elif [[ $COLUMNS -lt 60 && $PWD_LENGTH -lt $COLUMNS ]]  then printf -v PS1_NAME "%%F{$SECONDBGCOLOR}%%f%%K{$SECONDBGCOLOR}%%F{$SECONDFGCOLOR} %%~ %%f%%k" ;elif [[ $COLUMNS -ge 60 && $PWD_LENGTH -ge $(($COLUMNS - 38)) ]]; then printf -v PS1_NAME "%%F{$FIRSTBGCOLOR}%%f%%K{$FIRSTBGCOLOR}%%F{$FIRSTFGCOLOR} %%n %%f%%F{$FIRSTBGCOLOR}%%K{$SECONDBGCOLOR}%%f%%k%%K{$SECONDBGCOLOR}%%F{$SECONDFGCOLOR} %s %%f%%k" $SHORT_PWD; else printf -v PS1_NAME "%%F{$SECONDBGCOLOR}%%f%%K{$SECONDBGCOLOR}%%F{$SECONDFGCOLOR} %s%%f%%k" $SHORT_PWD; fi

    PS1_BRANCH=
    if [[ -n $VIRTUAL_ENV ]]; then printf -v PS1_BRANCH "󰌠 %s" ${VIRTUAL_ENV:t}
    elif (( COLUMNS >= 60 )) && __branch=$(git branch --show-current 2>/dev/null); then printf -v PS1_BRANCH " %s" $__branch
    elif (( COLUMNS >= 60 )); then PS1_BRANCH="󰥔 %T"; fi

    if (( EXIT_STT == 0 )); then PS1_STATUS="%F{$OKCOLOR} 󰣇 %f"; else PS1_STATUS="%F{$ERRORCOLOR} 󰣇 %f"; fi

    PS1_INCOGNITO=; [[ -z $HISTFILE ]] && PS1_INCOGNITO="%F{$THIRDBGCOLOR} 󰗹%f"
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
_cached_init zoxide zoxide init zsh

# Environment
export EDITOR="nvim"
export TERMINAL="kitty"
export BROWSER="librewolf"
export MANPAGER='nvim +Man!'
export PATH="$PATH:$HOME/.custom_commands:$HOME/.local/bin"

# direnv: loads per-project environments from .envrc (use flake / use nix)
_cached_init direnv direnv hook zsh

# CoJudge CLI
alias cojudge='node $HOME/Desktop/Programming/cojudge/bin/cojudge'
