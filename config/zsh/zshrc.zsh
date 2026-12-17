# profiling / time zsh -icx exit
#zmodload zsh/zprof

local cpath=$HOME/.config/zsh

source $cpath/env.zsh
source $cpath/general.zsh
source $cpath/plugin.zsh
source $cpath/func.zsh
source $cpath/common.zsh

source $HOME/.config/zsh/behind-window-notify/behind-window-notify.zsh

source $XDG_CACHE_HOME/zsh/fzf.zsh
source $XDG_CACHE_HOME/zsh/mise.zsh
source $XDG_CACHE_HOME/zsh/navi.zsh

ZSH_AUTOSUGGEST_STRATEGY=(history completion)
source /run/current-system/sw/share/zsh/plugins/zsh-autosuggestions/zsh-autosuggestions.zsh

# source <(navi widget zsh)
bindkey -r '^G'
bindkey "^[j" _navi_widget

# source <(fzf --zsh)
export FZF_DEFAULT_COMMAND='rg --files --sort path --hidden --glob "!.git"'
export FZF_DEFAULT_OPTS='--height 40% --reverse --border --bind ctrl-v:page-down,alt-v:page-up,ctrl-k:kill-line'
export FZF_DEFAULT_OPTS=$FZF_DEFAULT_OPTS'
  --color=fg:#d0d0d0,fg+:#3D4258,bg:-1,bg+:#74A8DF
  --color=hl:#5f87af,hl+:#5fd7ff,info:#afaf87,marker:#87ff00
  --color=prompt:#d7005f,spinner:#af5fff,pointer:#af5fff,header:#87afaf
  --color=gutter:#d0d0d0,border:#262626,label:#aeaeae,query:#d9d9d9
  --border="rounded" --border-label="" --preview-window="border-rounded" --prompt="$ "
  --marker=">" --pointer=">" --separator="─" --scrollbar="│"
  --layout="reverse"'
fzf() {
    if [[ $1 == (--version|--help|-h|--man|--zsh|--bash|--fish) ]]; then
        command fzf "$@"
        return
    fi

    local z
    [[ "$FZF_DEFAULT_OPTS $*" == *--read0* ]] && z=-z

    () {
        local src=$1; shift
        command fzf --disabled --bind "start,change:reload:fzf-migemo $z {q} < ${(q)src}" "$@" < /dev/null
    } =(if [[ -t 0 ]]; then command fzf "$@" --filter ''; else cat; fi) "$@"
}

source <(mise activate zsh)
eval "$(navi widget zsh)"

case "${OSTYPE}" in
  darwin*)
    source $cpath/mac.zsh
    ;;
  linux*)
    source $cpath/linux.zsh
    ;;
esac

# zshrc local setting
[ -f $cpath/local.zsh ] && source $cpath/local.zsh

autoload -U compinit
compinit

# workaround: diff args2 file name completion not working
compdef '_diff_options diff "*:file:_files"' diff

export PNPM_HOME='/Users/yuu/.local/share/pnpm'
case ":$PATH:" in
  ":$PNPM_HOME/bin:"*) ;;
  *) export PATH="$PNPM_HOME/bin:$PATH" ;;
esac

# profiling
# if type zprof > /dev/null 2>&1; then
#     zprof |less
# fi
