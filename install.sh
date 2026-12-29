#!/usr/bin/env bash
# Set up dotfiles on Ubuntu. Safe to re-run. See README.md.
set -euo pipefail

DOTFILES="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
BACKUP="$HOME/.dotfiles-backup/$(date +%Y%m%d-%H%M%S)"
ALL=(zsh tmux readline git nvim emacs)
PROMPT_DIR="$HOME/.config/zsh/plugins/agkozak-zsh-prompt"

usage() {
  cat <<USAGE
Usage: install.sh [--no-packages] [component...]

Components (default: all): ${ALL[*]}
  --no-packages   never use apt/sudo; stow and git must already be installed
Environment:
  GIT_EMAIL       git email for this machine, saved in ~/.gitconfig.local
USAGE
}
log()  { printf '==> %s\n' "$*"; }
warn() { printf 'warning: %s\n' "$*" >&2; }
notes=()
note() { notes+=("$*"); }   # shown under "Next steps" at the end
die()  { printf 'error: %s\n' "$*" >&2; exit 1; }
have() { command -v "$1" >/dev/null 2>&1; }

use_apt=1
components=()
for arg in "$@"; do
  case "$arg" in
    -h|--help) usage; exit 0 ;;
    --no-packages) use_apt=0 ;;
    *) [[ " ${ALL[*]} " == *" $arg "* ]] || { usage >&2; die "unknown argument: $arg"; }
       components+=("$arg") ;;
  esac
done
(( ${#components[@]} )) || components=("${ALL[@]}")
want() { [[ " ${components[*]} " == *" $1 "* ]]; }

# --- Packages ---------------------------------------------------------------
as_root() {
  if (( EUID == 0 )); then "$@"
  elif [[ -t 0 ]]; then sudo "$@"
  else sudo -n "$@" || die "'$*' failed; without a terminal this needs passwordless sudo. Install packages first or use --no-packages."
  fi
}

# init.lua uses vim.pack, which arrived in 0.12
nvim_ok() {
  have nvim || return 1
  local v; v="$(nvim --version)"
  [[ $v =~ v([0-9]+)\.([0-9]+) ]] || return 1
  (( BASH_REMATCH[1] > 0 || BASH_REMATCH[2] >= 12 ))
}

if (( use_apt )); then
  missing=()
  have git  || missing+=(git)
  have stow || missing+=(stow)
  if want zsh; then
    have zsh || missing+=(zsh)
    for p in zsh-autosuggestions zsh-syntax-highlighting; do
      [[ -r /usr/share/$p/$p.zsh ]] || missing+=("$p")
    done
  fi
  if want tmux;  then have tmux  || missing+=(tmux); fi
  if want emacs; then have emacs || missing+=(emacs); fi
  need_nvim=0
  if want nvim && ! nvim_ok; then need_nvim=1; fi

  if (( ${#missing[@]} || need_nvim )); then
    as_root apt-get update -q
    if (( need_nvim )); then
      candidate="$(apt-cache policy neovim | awk '/Candidate:/ {print $2}')"
      if [[ -z $candidate || $candidate == "(none)" ]] || dpkg --compare-versions "$candidate" lt 0.12; then
        log "Ubuntu's neovim is older than 0.12; adding the neovim unstable PPA"
        have add-apt-repository || as_root apt-get install -y software-properties-common
        as_root add-apt-repository -y ppa:neovim-ppa/unstable
      fi
      missing+=(neovim)
    fi
    log "Installing: ${missing[*]}"
    as_root apt-get install -y "${missing[@]}"
  fi
fi
have git  || die "git is not installed"
have stow || die "stow is not installed"

# --- Git identity (read the old config before it is replaced) ---------------
if want git; then
  local_cfg="$HOME/.gitconfig.local"
  if [[ -n ${GIT_EMAIL:-} ]]; then
    git config --file "$local_cfg" user.email "$GIT_EMAIL"
  elif [[ -z "$(git config --file "$local_cfg" user.email 2>/dev/null || true)" ]]; then
    email="$(git config --global user.email || true)"
    if [[ -z $email && -t 0 ]]; then
      read -rp "Git email for this machine (blank to skip): " email
    fi
    if [[ -n $email ]]; then
      git config --file "$local_cfg" user.email "$email"
    else
      note "Set a git email for this machine: git config --file ~/.gitconfig.local user.email you@example.com"
    fi
  fi
fi

# --- Symlinks ---------------------------------------------------------------
link() {
  local pkg=$1 src rel target
  while IFS= read -r -d '' src; do
    rel="${src#"$DOTFILES/$pkg/"}"
    target="$HOME/$rel"
    if [[ -e $target || -L $target ]] && ! [[ $target -ef $src ]]; then
      mkdir -p "$BACKUP/$(dirname "$rel")"
      mv "$target" "$BACKUP/$rel"
      log "Backed up ~/$rel to $BACKUP/$rel"
    fi
  done < <(find "$DOTFILES/$pkg" -type f -print0)
  # --no-folding: link files, not directories, so that things other programs
  # put in ~/.config/* don't land in this repo.
  stow --no-folding --restow --dir "$DOTFILES" --target "$HOME" "$pkg"
  log "Linked $pkg"
}

for c in "${components[@]}"; do
  case "$c" in
    emacs)
      if [[ -e $HOME/.emacs.d ]]; then log "$HOME/.emacs.d exists; leaving it alone"
      else git clone https://github.com/josterpi/emacs.d.git "$HOME/.emacs.d"; fi ;;
    nvim)
      if nvim_ok; then link nvim
      else note "Neovim config was skipped (needs neovim 0.12+). To install both: $DOTFILES/install.sh nvim"; fi ;;
    zsh)
      [[ -e $PROMPT_DIR ]] || git clone https://github.com/agkozak/agkozak-zsh-prompt "$PROMPT_DIR"
      link zsh
      if [[ "$(getent passwd "$(id -un)" | cut -d: -f7)" != */zsh ]]; then
        note "Make zsh your login shell: chsh -s $(command -v zsh || echo /usr/bin/zsh)"
      fi ;;
    *) link "$c" ;;
  esac
done
log "Done"
if (( ${#notes[@]} )); then
  printf '\nNext steps:\n'
  printf '  - %s\n' "${notes[@]}"
fi
