#!/usr/bin/env bash

# Backup exiting dotfiles and add symblic links to the ones in this dir
OLD_DOTFILES="${HOME}/.dotfile_backup_$(date -u +"%Y%m%d%H%M%S")"

backup_if_exists() {
	# Doesn't error if exists
	mkdir -p "$OLD_DOTFILES"

	if [ -L "$1" ] || [ -f "$1" ]; then
		mv "$1" "$OLD_DOTFILES"
	fi
	if [ -d "$1" ]; then
		mv "$1" "$OLD_DOTFILES"
	fi
}

dotfiles=(
	".aliases"
	".bashrc"
	".env"
	".gitconfig"
	".spaceshiprc.zsh"
	".tmux.conf"
	".vimrc"
	".zshrc"
)

for dotfile in "${dotfiles[@]}"; do
	backup_if_exists "${HOME}/$dotfile"
	ln -s "$(pwd)/$dotfile" "${HOME}/$dotfile"
done

# Directories symlinked into ~/.config: "<repo dir>:<config name>"
config_dirs=(
	"neovim:nvim"
	"ghostty:ghostty"
)

mkdir -p "${HOME}/.config"
for entry in "${config_dirs[@]}"; do
	src="${entry%%:*}"
	dest="${HOME}/.config/${entry#*:}"
	backup_if_exists "$dest"
	ln -s "$(pwd)/$src" "$dest"
done

# On macOS, Ghostty also reads a config from Application Support that takes
# precedence over ~/.config/ghostty. Move it aside so the dotfiles one wins.
if [ "$(uname)" = "Darwin" ]; then
	backup_if_exists "${HOME}/Library/Application Support/com.mitchellh.ghostty/config.ghostty"
	backup_if_exists "${HOME}/Library/Application Support/com.mitchellh.ghostty/config"
fi

# zsh plugins (git submodules) and prompt, symlinked into ~/.zsh.
# Bookmark data lives in ~/.local/share/zsh-bookmarks and is not part of this repo.
git -C "$(pwd)" submodule update --init
mkdir -p "${HOME}/.zsh"
zsh_entries=(
	".zsh/fzf-tab:fzf-tab"
	".zsh/zsh-autosuggestions:zsh-autosuggestions"
	".zsh/zsh-bookmarks:zsh-bookmarks"
	".zsh/zsh-snippets:zsh-snippets"
	"prompt.zsh:prompt.zsh"
)
for entry in "${zsh_entries[@]}"; do
	src="${entry%%:*}"
	dest="${HOME}/.zsh/${entry#*:}"
	backup_if_exists "$dest"
	ln -s "$(pwd)/$src" "$dest"
done

echo "Done!"
