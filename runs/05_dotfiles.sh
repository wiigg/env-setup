#!/usr/bin/env bash
set -euo pipefail

dotfiles_dir="$HOME/.dotfiles"

if [ ! -e "$dotfiles_dir" ]; then
    git clone --recurse-submodules https://github.com/wiigg/dotfiles.git "$dotfiles_dir"
fi

cd "$dotfiles_dir"
app_configs=("ghostty/Library/Application Support/com.mitchellh.ghostty/config" "rex/.config/rex/init.lua")
for source_file in mise/.config/mise/config.toml "${app_configs[@]}"; do
    if [ ! -f "$source_file" ]; then
        echo "Missing $source_file in $dotfiles_dir. Copy the reviewed dotfiles working tree here and run this stage again." >&2
        exit 1
    fi
done

if [ ! -f nvim/.config/nvim/init.lua ] && [ -e .git ]; then
    git submodule update --init --recursive -- nvim/.config/nvim
fi
if [ ! -f nvim/.config/nvim/init.lua ]; then
    echo "Missing the Neovim configuration. Copy the populated nvim/.config/nvim directory into $dotfiles_dir." >&2
    exit 1
fi

for source_file in "${app_configs[@]}"; do
    target="$HOME/${source_file#*/}"
    if [ -f "$target" ] && [ ! -L "$target" ] && ! cmp -s "$target" "$source_file"; then
        echo "Existing config differs from the dotfiles. Back up $target before replacing it." >&2
        exit 1
    fi
done

mkdir -p "$HOME/.config/mise"
stow -t "$HOME" git mise nvim zsh
for source_file in "${app_configs[@]}"; do
    package="${source_file%%/*}"
    target="$HOME/${source_file#*/}"
    mkdir -p "${target%/*}"
    if [ -f "$target" ] && [ ! -L "$target" ]; then
        # The single-file package can adopt the existing, byte-identical config.
        stow -t "$HOME" --adopt "$package"
    else
        stow -t "$HOME" "$package"
    fi
done
mise -C "$HOME" install
uv python install 3.13
