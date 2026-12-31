# dotfiles

Config for zsh, tmux, readline, git and neovim on Ubuntu. This repo is only the
files. The `dotfiles` role in my infra repo (private) installs the programs, clones
this to `~/dotfiles`, and links each file into `$HOME`. Emacs config lives in
[its own repo](https://github.com/josterpi/emacs.d).

## Without Ansible

The layout works with [GNU Stow](https://www.gnu.org/software/stow/):

    git clone https://github.com/josterpi/dotfiles.git ~/dotfiles
    sudo apt install stow zsh tmux
    stow --no-folding --dir ~/dotfiles --target ~ zsh tmux readline git

Neovim needs 0.12 or later: `sudo snap install nvim --classic`, then stow `nvim` too.

## Updating

    git -C ~/dotfiles pull

Then reload whatever is running: `exec zsh`, `tmux source ~/.tmux.conf`, or restart
neovim.

## Machine-specific settings

These are not in git:

- `~/.gitconfig.local`: email, `safe.directory`, credentials helpers
- `~/.zshrc.local`: anything for one machine's shell

`git config --global` writes to the tracked `.gitconfig`. For a local setting, use
`git config --file ~/.gitconfig.local ...`.

## Adding a config

Put it at `<component>/<path relative to $HOME>`, then add it to the list in the
infra repo's `roles/dotfiles/tasks/main.yml` and run the playbook.
