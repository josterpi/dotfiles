# dotfiles

Config for zsh, tmux, readline, git and neovim on Ubuntu, symlinked into `$HOME`
with [GNU Stow](https://www.gnu.org/software/stow/). Emacs config lives in
[its own repo](https://github.com/josterpi/emacs.d); the installer clones it.

## Install

    git clone https://github.com/josterpi/dotfiles.git ~/dotfiles
    ~/dotfiles/install.sh                 # everything
    ~/dotfiles/install.sh zsh tmux git    # just some of it

It is safe to re-run. Files it would replace are moved to `~/.dotfiles-backup/`.
Neovim comes from the neovim unstable PPA if Ubuntu's version is older than 0.12.

The git email is taken from `$GIT_EMAIL`, then any existing global git config,
then a prompt.

Without a terminal (e.g. from Ansible) apt needs passwordless sudo. Otherwise
install the packages separately and pass `--no-packages`.

## Machine-specific settings

These are not in git:

- `~/.gitconfig.local`: email, `safe.directory`, credentials helpers
- `~/.zshrc.local`: anything for one machine's shell

`git config --global` writes to the tracked `.gitconfig`. For a local setting, use
`git config --file ~/.gitconfig.local ...`.

## Adding a config

Put it at `<component>/<path relative to $HOME>`, add the component to `ALL` in
`install.sh`, and re-run the installer.
