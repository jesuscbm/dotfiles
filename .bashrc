# Minimal bash for the odd time it's used; zsh is the daily shell.
[[ $- != *i* ]] && return

HISTSIZE=10000
HISTCONTROL=ignoreboth:erasedups # skip dups and lines starting with a space
shopt -s histappend autocd checkwinsize
[[ -f ~/.lscolors ]] && source ~/.lscolors && export LS_COLORS
command_not_found_handle() { # instant; `, cmd` does the slow package lookup on demand
    echo "bash: $1: command not found  (try: , $1)" >&2; return 127
}
alias ls=eza ll='eza -l' la='eza -a' v=nvim nv=nvim g=git c=clear

# Prompt: same look as .zshrc (path ❯ on the left, git and extras on the right).
_prompt_git() { # sets _pg: branch, * if dirty, ⇡⇣ ahead/behind
    local out a b c d head oid dirty ab
    _pg=
    out=$(GIT_OPTIONAL_LOCKS=0 git status --porcelain=v2 --branch 2>/dev/null) || return
    while read -r a b c d; do
        case $a$b in
            '#branch.head') head=$c ;;
            '#branch.oid') oid=$c ;;
            '#branch.ab') ab=${c#+0}${d#-0}; ab=${ab/+/⇡}; ab=${ab/-/⇣} ;;
            '#'*) ;;
            *) dirty='*'; break ;;
        esac
    done <<< "$out"
    [[ $head == '(detached)' ]] && head=${oid:0:7}
    _pg=" $head$dirty${ab:+ $ab}"
}
_seg() { _pr+="  "$'\e['"$1m$2"$'\e[39m'; _pl+="  $2"; } # coloured text + its plain twin for width
_prompt() {
    local status=$? sp
    _pr= _pl= _pchar=$'\001\e[36m\002'
    _prompt_git
    [[ -n $_pg ]] && _seg 94 "$_pg"
    [[ -n $IN_NIX_SHELL ]] && _seg 94 
    [[ -n $VIRTUAL_ENV ]] && _seg 94 "󰌠 ${VIRTUAL_ENV##*/}"
    if [[ -n $_pstart ]] && (( EPOCHSECONDS - _pstart >= 3 )); then
        _seg 37 "$(( EPOCHSECONDS - _pstart ))s"
    fi
    unset _pstart
    [[ -z $HISTFILE ]] && _seg 37 󰗹
    (( status )) && { _seg 31 "✗ $status"; _pchar=$'\001\e[31m\002'; }
    _prt= # right side: printed at the right edge, then \r back to column 0 (zero width for readline)
    if [[ -n $_pl ]] && (( COLUMNS - ${#_pl} > 30 )); then
        printf -v sp '%*s' $(( COLUMNS - ${#_pl} )) ''
        _prt=$'\001'"$sp${_pr# }"$'\r\002'
    fi
}
_psym='❯'; (( EUID )) || _psym='#'
PS1='${_prt}${SSH_CONNECTION:+\[\e[37m\]\u@\h\[\e[39m\] }\[\e[1;36m\]\w\[\e[0m\] ${_pchar}${_psym}\[\e[39m\] '
_pz= PS0='${_pz:$((_pstart=EPOCHSECONDS,0)):0}' # stamp the start time, prints nothing
PROMPT_DIRTRIM=3
PROMPT_COMMAND=_prompt
