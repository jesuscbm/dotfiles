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

# Plugins (syntax highlighting loads at the very end, as it must wrap every widget)
zcomet load Aloxaf/fzf-tab
zstyle ':completion:*:git-checkout:*' sort false
# preview directory's content with exa when completing cd
zstyle ':fzf-tab:complete:cd:*' fzf-preview 'eza -1 --color=always $realpath'

# User configuration

# History
HISTFILE=~/.zsh_history
HISTSIZE=100000
SAVEHIST=100000
setopt SHARE_HISTORY HIST_IGNORE_ALL_DUPS HIST_REDUCE_BLANKS
setopt HIST_VERIFY # !! and !$ expand onto the line first instead of running blind
setopt HIST_IGNORE_SPACE # commands starting with a space are not saved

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
_cached_init fzf fzf --zsh # Ctrl+R history, Ctrl+T files, Alt+C cd
# Palette via ANSI slots (6 accent, 5 dark purple, 12/14 light purples); square, no grey gutter.
export FZF_DEFAULT_OPTS='--layout=reverse --height=40% --border=sharp --pointer=❯ --marker=+
  --color=fg:7,fg+:15,bg+:5,hl:6:bold,hl+:14:bold,gutter:-1,border:5,info:12,prompt:6,pointer:6,marker:12,spinner:6,header:12'
export FZF_DEFAULT_COMMAND='fd --type f --hidden --exclude .git'
export FZF_CTRL_T_COMMAND=$FZF_DEFAULT_COMMAND
export FZF_CTRL_T_OPTS="--preview 'bat --color=always --style=numbers --line-range=:200 {}'"
export FZF_ALT_C_COMMAND='fd --type d --hidden --exclude .git'
export FZF_ALT_C_OPTS="--preview 'eza --tree --level=2 --color=always {} | head -100'"

# main opts
setopt auto_menu menu_complete # autocmp first menu match
setopt autocd # type a dir to cd
setopt auto_param_slash # when a dir is completed, add a / instead of a trailing space
setopt no_case_glob no_case_match # make cmp case insensitive
setopt globdots # include dotfiles
setopt interactive_comments # allow comments in shell
setopt prompt_sp # output without a trailing newline stays visible (marked with %)
stty stop undef # disable accidental ctrl s
command_not_found_handler() { # instant; `, cmd` does the slow package lookup on demand
    print -u2 "zsh: command not found: $1  (try: , $1)"; return 127
}

# Prompt (same look in .bashrc). ANSI slots so it follows the palette: 6 accent, 12 light
# accent, 7 muted, 1 error.
#   ~/dotfiles ❯                                     main* ⇡1    4s  ✗ 1
# Right side only shows what applies: git (* dirty, ⇡⇣ ahead/behind), nix shell / venv,
# commands that took 3s or more, 󰗹 when history is off, exit code. It's dropped from past
# prompts, so scrollback reads "~/dotfiles ❯ cmd". One git call per prompt, no other forks.
zmodload zsh/datetime
_prompt_git() {
    local out a b c d head oid dirty ab
    out=$(GIT_OPTIONAL_LOCKS=0 git status --porcelain=v2 --branch 2>/dev/null) || return
    while read -r a b c d; do
        case $a$b in
            '#branch.head') head=$c ;;
            '#branch.oid') oid=$c ;;
            '#branch.ab') ab=${c#+0}${d#-0}; ab=${${ab/+/⇡}/-/⇣} ;;
            '#'*) ;;
            *) dirty='*'; break ;;
        esac
    done <<< $out
    [[ $head == '(detached)' ]] && head=${oid:0:7}
    _pinfo+="  %F{12} ${head//\%/%%}$dirty${ab:+ $ab}%f"
}
preexec() { _pstart=$EPOCHSECONDS }
precmd() {
    _pinfo=
    _prompt_git
    [[ -n $IN_NIX_SHELL ]] && _pinfo+="  %F{12}%f"
    [[ -n $VIRTUAL_ENV ]] && _pinfo+="  %F{12}󰌠 ${VIRTUAL_ENV:t}%f"
    if [[ -n $_pstart ]] && (( EPOCHSECONDS - _pstart >= 3 )); then
        _pinfo+="  %F{7}$(( EPOCHSECONDS - _pstart ))s%f"
    fi
    unset _pstart
    [[ -z $HISTFILE ]] && _pinfo+="  %F{7}󰗹%f"
    return 0
}
setopt PROMPT_SUBST TRANSIENT_RPROMPT
_pssh=${SSH_CONNECTION:+'%F{7}%n@%m%f '}
PROMPT='${_pssh}%B%F{6}%(4~|…/%3~|%~)%f%b %(?.%F{6}.%F{1})%(!.#.❯)%f '
RPROMPT='${_pinfo# }%(?..  %F{1}✗ %?%f)'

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
alias greprec='rg' # recursive, line numbers, skips .gitignore'd files
alias kittyconf='nv ~/.config/kitty/kitty.conf'
alias py="python3"
alias heaviestfiles='sudo =fd -HI -t f -S +500M . / -X du -h 2>/dev/null | sort -hr | head -20' # =fd: full path, for sudo
alias brainrot="mpv --vo=kitty --really-quiet ~/.local/share/nvim/lazy/brainrot.nvim/brainrot.mp4"
alias image="kitty +kitten icat"
alias diffk="kitty +kitten diff"
alias myip="curl -s https://ifconfig.me; echo"
alias rt='trash'
alias c=clear
alias g=git
alias incognito="if [[ -z \$HISTFILE ]]; then HISTFILE=$HISTFILE; else unset HISTFILE; fi"

# KEYBINDINGS
# zle -al to see all keybindings. Emacs mode must come first: with EDITOR=nvim zsh starts in vi
# mode, and binds made before switching would land in the vi keymap.
bindkey -e
bindkey '\e[1;5C' forward-word  # Ctrl + Right Arrow
bindkey '\e[1;5D' backward-word # Ctrl + Left Arrow
bindkey '^H' backward-kill-word	# Ctrl + Basckspace
bindkey "^[[3~" delete-char	# Delete
bindkey "^[[3;5~" kill-word	# Ctrl + Delete
autoload -Uz edit-command-line; zle -N edit-command-line
bindkey '\ee' edit-command-line # Alt + E: edit the line in nvim, runs on :wq (Ctrl+X is kitty's)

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

# Plugins that must come last: autosuggestions, then highlighting wrapping every widget above.
ZSH_AUTOSUGGEST_HIGHLIGHT_STYLE='fg=8' # dim grey ghost text; → or End accepts, Ctrl+→ one word
zcomet load zsh-users/zsh-autosuggestions
zcomet load zsh-users/zsh-syntax-highlighting
