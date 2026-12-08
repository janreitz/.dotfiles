# Add deno completions to search path
if [[ ":$FPATH:" != *":$HOME/.zsh/completions:"* ]]; then export FPATH="$HOME/.zsh/completions:$FPATH"; fi

# ---- Completion system -----------------------------------------------
autoload -Uz compinit
# Only rebuild the completion cache once a day (much faster startup than
# oh-my-zsh's default of re-checking every single time).
if [[ -n ${HOME}/.zcompdump(#qN.mh+24) ]]; then
	compinit
else
	compinit -C
fi

# ---- History -------------------------------------------------------------
HISTFILE=~/.zsh_history
HISTSIZE=50000                # lines kept in memory during the session
SAVEHIST=50000                # lines kept in the history file on disk

setopt EXTENDED_HISTORY       # record timestamp + duration of each command
setopt HIST_EXPIRE_DUPS_FIRST # when trimming for size, drop duplicates first
setopt HIST_IGNORE_DUPS       # don't record a command if it's the same as the previous one
setopt HIST_IGNORE_ALL_DUPS   # if a new command dupes an older one, remove the older one
setopt HIST_FIND_NO_DUPS      # skip duplicates when searching (Ctrl-R)
setopt HIST_IGNORE_SPACE      # don't record commands that start with a space
setopt HIST_SAVE_NO_DUPS      # don't write duplicate lines to the history file
setopt HIST_VERIFY            # expand history refs (e.g. !!) into the prompt, don't run immediately
setopt SHARE_HISTORY          # share history across all open sessions in real time
setopt APPEND_HISTORY         # append to the file instead of overwriting on exit

# ---- fzf: shell integration ---------------------------------------------
# apt-installed fzf on Debian/Ubuntu
source /usr/share/doc/fzf/examples/key-bindings.zsh
source /usr/share/doc/fzf/examples/completion.zsh

export FZF_DEFAULT_OPTS='--layout=reverse'

# ---- Prompt --------------------------------------------------------------
source ~/.zsh/prompt.zsh

# ---- Plugin: fzf-tab  ---------------------------------------
# Needs to be loaded before widgets that wrap completion widgets -> zsh-autosuggestions
source ~/.zsh/fzf-tab/fzf-tab.plugin.zsh

# ---- Plugin: zsh-autosuggestions ---------------------------------------
source ~/.zsh/zsh-autosuggestions/zsh-autosuggestions.zsh
export ZSH_AUTOSUGGEST_HIGHLIGHT_STYLE='fg=#6c6c6c'

# ---- Plugin: zsh-bookmarks ----------------------------------------------
# Uses compdef; must stay below the compinit block.
source ~/.zsh/zsh-bookmarks/zsh-bookmarks.zsh

# Alt+J: pick a bookmark via fzf (frecency-ranked) and cd to it
bmk-jump() {
  local dir
  dir=$(bml | fzf --preview 'ls -la {}') && bmg "$dir"
  zle reset-prompt
}
zle -N bmk-jump
# Alt+J is khala-jump now (below); bmk-jump stays callable as a widget

# Alt+M: bookmark the current directory; leaves the edit buffer untouched
bmk-add() {
  zle -M "$(bm)"
}
zle -N bmk-add
bindkey '\em' bmk-add

# ---- Plugin: zsh-snippets -------------------------------------------------
source ~/.zsh/zsh-snippets/zsh-snippets.zsh

# Alt+P: snippet palette; enter inserts at cursor, ctrl-e edits the snippet
bindkey '\ep' snip-pick

# ---- khala-tui file picker ------------------------------------------------
# Alt+F: files below $PWD; Alt+Shift+F: khala's configured index roots.
# Enter inserts the path, Alt+Enter cds there, Ctrl+E opens it in $EDITOR
# Alt+J: jump to a directory, the most visited first (khala.zsh counts
# every cd for khala's ranking)
if [[ -r ~/.zsh/khala/khala.zsh ]]; then
	source ~/.zsh/khala/khala.zsh
	bindkey '\ef' khala-pick
	bindkey '\eF' khala-pick-roots
	bindkey '\ej' khala-jump
fi

# Ctrl-X Ctrl-E: edit the current command line in $EDITOR
autoload -Uz edit-command-line
zle -N edit-command-line
bindkey '^x^e' edit-command-line


# ---- Misc options ---------------------------------------------------------
unsetopt BEEP # Turn off all beeps

if [ -f "${HOME}/.aliases" ]; then
	source "${HOME}/.aliases"
fi

if [ -f "${HOME}/.env" ]; then
	source "${HOME}/.env"
fi

n ()
{
    # Block nesting of nnn in subshells
    [ "${NNNLVL:-0}" -eq 0 ] || {
        echo "nnn is already running"
        return
    }

    # The behaviour is set to cd on quit (nnn checks if NNN_TMPFILE is set)
    # If NNN_TMPFILE is set to a custom path, it must be exported for nnn to
    # see. To cd on quit only on ^G, remove the "export" and make sure not to
    # use a custom path, i.e. set NNN_TMPFILE *exactly* as follows:
    #      NNN_TMPFILE="${XDG_CONFIG_HOME:-$HOME/.config}/nnn/.lastd"
    export NNN_TMPFILE="${XDG_CONFIG_HOME:-$HOME/.config}/nnn/.lastd"

    # Unmask ^Q (, ^V etc.) (if required, see `stty -a`) to Quit nnn
    # stty start undef
    # stty stop undef
    # stty lwrap undef
    # stty lnext undef

    # The command builtin allows one to alias nnn to n, if desired, without
    # making an infinitely recursive alias
    command nnn "$@"

    [ ! -f "$NNN_TMPFILE" ] || {
        . "$NNN_TMPFILE"
        rm -f -- "$NNN_TMPFILE" > /dev/null
    }
}

updir() {
  cd ..
  zle reset-prompt
}
zle -N updir
bindkey "\eh" updir

fcd() {
  local dir
  dir=$(fd --type d --base-directory "${1:-.}" --absolute-path | fzf --preview 'ls -la {}') && cd "$dir"
}

mcd() {
	mkdir -p $1 && cd $1
}


# Created by `pipx` on 2025-12-22 18:46:10
export PATH="$PATH:$HOME/.local/bin"

# Rust (rustup from Homebrew on macOS; cargo-installed binaries everywhere)
[[ -d /opt/homebrew/opt/rustup/bin ]] && export PATH="/opt/homebrew/opt/rustup/bin:$PATH"
export PATH="$HOME/.cargo/bin:$PATH"

# Deno (only where installed)
[[ -r "$HOME/.deno/env" ]] && . "$HOME/.deno/env"
