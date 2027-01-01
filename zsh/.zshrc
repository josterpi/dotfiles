
export PATH="$HOME/.local/bin:$PATH"
if (( $+commands[nvim] )); then
  export EDITOR="nvim"
  alias vim="nvim"
  alias vi="nvim"
else
  export EDITOR="vim"
fi

# HISTORY
HISTFILE=~/.zsh_history
HISTSIZE=100000
SAVEHIST=100000
setopt HIST_IGNORE_DUPS      # don't save immediate duplicate commands
setopt HIST_IGNORE_SPACE     # commands starting with a space aren't saved
setopt SHARE_HISTORY         # share history across open sessions in real time
setopt APPEND_HISTORY        # append instead of overwrite on exit

# COMPLETION
autoload -Uz compinit
compinit
zstyle ':completion:*' menu select          # arrow-key-navigable completion menu
zstyle ':completion:*' matcher-list 'm:{a-z}={A-Z}'   # case-insensitive matching
zstyle ':completion:*' list-colors "${(s.:.)LS_COLORS}"

# OPTIONS
setopt AUTO_CD          # type a dir name alone to cd into it
# Directory stack: every `cd` pushes the old directory onto a stack instead
# of just replacing $PWD. Lets you bounce back with `cd -`, or further back
# with `cd -2` / `cd -3`; `dirs -v` lists the stack with indices.
setopt AUTO_PUSHD        # make plain `cd` push automatically (no need for `pushd`)
setopt PUSHD_IGNORE_DUPS # don't push a directory that's already on the stack
setopt PUSHD_SILENT      # don't print the stack every time cd/pushd/popd runs
setopt CORRECT          # suggest corrections for typo'd commands
setopt EXTENDED_GLOB    # more powerful globbing patterns
bindkey -e              # Emacs keys
# Remove '/' from the set of "word" characters. zsh's default WORDCHARS
# treats '/' as part of a word, so Ctrl-W / Alt-Backspace / Alt-Left/Right
# jump or delete an entire path in one bite instead of stopping at each
# segment. This makes word movement behave the way it does in most other
# tools (per-directory-segment, not whole-path).
WORDCHARS=${WORDCHARS//[\/]}

# Using agkozak for prompt instead
#PROMPT='%F{green}%n@%m%f %F{117}%~%f %# '
autoload -Uz colors && colors     # not strictly required for ls, but you'll want it later
eval "$(dircolors -b)"            # loads the color definitions into $LS_COLORS

alias ls='ls --color=auto'
alias grep='grep --color=auto'

# Start typing, then press up to search
bindkey "${terminfo[kcuu1]}" history-search-backward
bindkey "${terminfo[kcud1]}" history-search-forward

# Plugins (installed by Ansible, see README); skip any this machine doesn't have.
for plugin in \
  /usr/share/zsh-autosuggestions/zsh-autosuggestions.zsh \
  /usr/share/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh \
  ~/.config/zsh/plugins/agkozak-zsh-prompt/agkozak-zsh-prompt.plugin.zsh
do
  [[ -r $plugin ]] && source $plugin
done
unset plugin

# Over SSH, keep a forwarded agent that has keys. Otherwise share one ssh-agent
# across all shells via a fixed socket; start it and load keys if it isn't running.
if [[ -z $SSH_CONNECTION ]] || ! ssh-add -l >/dev/null 2>&1; then
  export SSH_AUTH_SOCK="${XDG_RUNTIME_DIR:-/tmp}/ssh-agent.sock"
  ssh-add -l >/dev/null 2>&1
  if (( $? == 2 )); then
    rm -f "$SSH_AUTH_SOCK"
    eval "$(ssh-agent -a "$SSH_AUTH_SOCK")" >/dev/null
  fi
  ssh-add -l >/dev/null 2>&1 || ssh-add -q 2>/dev/null
fi

# Machine-specific settings, not in git
if [[ -r ~/.zshrc.local ]]; then source ~/.zshrc.local; fi
