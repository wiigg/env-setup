#!/usr/bin/env bash
set -euo pipefail

install_desktop_app() {
    local app="$1" cask="$2"
    if [[ ! -d "/Applications/$app.app" ]]; then
        brew install --cask "$cask"
    fi
}

install_desktop_app "Blender" blender
install_desktop_app "ChatGPT" chatgpt
install_desktop_app "Claude" claude
install_desktop_app "Epic Games Launcher" epic-games
install_desktop_app "Firefox Developer Edition" firefox@developer-edition
install_desktop_app "Google Chrome" google-chrome
install_desktop_app "Raspberry Pi Imager" raspberry-pi-imager

if [[ ! -f "$HOME/Library/Fonts/FiraCodeNerdFont-Regular.ttf" && ! -f /Library/Fonts/FiraCodeNerdFont-Regular.ttf ]]; then
    brew install --cask font-fira-code-nerd-font
fi

install_redact() (
    # Stage on the same volume so an interrupted copy cannot leave a partial app at the final path.
    work_dir=$(mktemp -d /Applications/.redact-install.XXXXXXXX)
    mounted=false
    cleanup() {
        if [[ "$mounted" == true ]]; then
            hdiutil detach "$work_dir/volume" -quiet || return
        fi
        rm -rf "$work_dir"
    }
    trap cleanup EXIT

    curl --fail --location --silent --show-error --proto '=https' --proto-redir '=https' \
        https://download.redact.dev/macos --output "$work_dir/Redact.dmg"
    mkdir "$work_dir/volume"
    hdiutil attach "$work_dir/Redact.dmg" -readonly -nobrowse -quiet -mountpoint "$work_dir/volume"
    mounted=true
    ditto "$work_dir/volume/Redact.app" "$work_dir/Redact.app"
    codesign --verify --strict --deep -R='anchor apple generic and certificate leaf[subject.OU] = "3G7DDLFP97" and identifier "dev.redact.desktop"' "$work_dir/Redact.app"
    mv -n "$work_dir/Redact.app" /Applications/
)
if [[ ! -d /Applications/Redact.app ]]; then
    install_redact
fi

install_store_app() {
    local app="$1" store_id="$2"
    if [[ ! -d "/Applications/$app.app" ]]; then
        if ! command -v mas >/dev/null; then
            brew install mas
        fi
        mas install "$store_id"
    fi
}

install_store_app "Xcode" 497799835
install_store_app "Notability" 360593530
install_store_app "Unzip - RAR ZIP 7Z Unarchiver" 1537056818

unset DEVELOPER_DIR
xcode_dir=/Applications/Xcode.app/Contents/Developer
if [[ "$(xcode-select -p)" != "$xcode_dir" ]]; then
    sudo xcode-select --switch "$xcode_dir"
fi
if ! xcodebuild -license check; then
    sudo xcodebuild -license
fi
if ! xcodebuild -checkFirstLaunchStatus; then
    sudo xcodebuild -runFirstLaunch
fi
