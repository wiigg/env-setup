#!/usr/bin/env bash
set -euo pipefail

if [ "$SHELL" != "/bin/zsh" ]; then
    echo "Changing default shell to zsh."
    chsh -s /bin/zsh
fi

if [ ! -d "${HOME}/.oh-my-zsh" ]; then
    git clone https://github.com/ohmyzsh/ohmyzsh.git "${HOME}/.oh-my-zsh"
else
    echo "oh-my-zsh is already installed."
fi

plugins_dir="${ZSH_CUSTOM:-$HOME/.oh-my-zsh/custom}/plugins"
mkdir -p "$plugins_dir"
for plugin in zsh-autosuggestions zsh-syntax-highlighting; do
    if [ ! -d "$plugins_dir/$plugin" ]; then
        git clone "https://github.com/zsh-users/$plugin.git" "$plugins_dir/$plugin"
    fi
done
