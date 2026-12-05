#!/usr/bin/env bash
set -euo pipefail

dock_apps=(
    "/Applications/Firefox Developer Edition.app"
    "/Applications/Proton Mail.app"
    "/Applications/Spark Desktop.app"
    "/System/Applications/Reminders.app"
    "/System/Applications/Notes.app"
    "/Applications/Spotify.app"
    "/System/Applications/Stocks.app"
    "/Applications/ChatGPT.app"
    "/Applications/Rex.app"
    "/Applications/Ghostty.app"
)

for app in "${dock_apps[@]}"; do
    if [[ ! -d "$app" ]]; then
        printf 'Missing Dock app: %s. Install it and rerun the system configuration stage.\n' "$app" >&2
        exit 1
    fi
done

# Build the complete app list before replacing it. Folder stacks and recent apps use separate keys.
dock_stage=$(mktemp -d "${TMPDIR:-/tmp}/dock-restore.XXXXXXXX")
trap 'rm -rf "$dock_stage"' EXIT
dock_plist="$dock_stage/pins.plist"
plutil -create xml1 "$dock_plist"
plutil -insert persistent-apps -array "$dock_plist"
plutil -insert persistent-others -array "$dock_plist"
for app in "${dock_apps[@]}"; do
    dockutil --add "$app" --no-restart "$dock_plist"
done
pinned_apps=$(plutil -extract persistent-apps xml1 -o - "$dock_plist")

screenshots="$HOME/Documents/Screenshots"
mkdir -p "$screenshots"

defaults write com.apple.finder AppleShowAllFiles -bool true
defaults write com.apple.finder AppleShowAllExtensions -bool true
defaults write com.apple.finder ShowPathbar -bool true
defaults write com.apple.finder ShowPathBar -bool true
defaults write com.apple.finder ShowStatusBar -bool true

defaults write com.apple.dock orientation -string right
defaults write com.apple.dock tilesize -int 46
defaults write com.apple.dock autohide -bool true
defaults write com.apple.dock autohide-delay -float 0
defaults write com.apple.dock autohide-time-modifier -float 0.5
defaults write com.apple.dock persistent-apps "$pinned_apps"

defaults write com.apple.screencapture location -string "$screenshots"
defaults write com.apple.screencapture location-screenshot -string "$screenshots"
defaults write com.apple.screencapture location-screenrecording -string "$screenshots"
defaults write com.apple.screencapture target-screenshot -string file
defaults write com.apple.screencapture target-screenrecording -string file
defaults write com.apple.screencapture type -string png

# During a headless restore these processes may start later and read the saved preferences then.
killall -q Finder Dock SystemUIServer || true
