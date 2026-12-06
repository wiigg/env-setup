# Mac workstation setup

Run this in a native terminal on an Apple Silicon Mac using an administrator account. Sign in to the Mac App Store with the Apple Account that owns your apps. Set aside time for the full Xcode download and keep the terminal open for any macOS, App Store, or Xcode prompts.

## Restore from a local working copy

You can transfer the setup before publishing either repository. On the source Mac, package the working files, including the populated Neovim configuration and its plugin lockfile:

```sh
cd "$HOME"
tar --exclude=.git --exclude=.DS_Store --exclude=.ruff_cache --exclude='*.log' --exclude=.nvimlog \
    -czf "$HOME/Desktop/mac-setup.tar.gz" \
    env-setup/{run,runs,Brewfile,README.md} \
    .dotfiles/{.stowrc,.gitmodules,Brewfile,README.md,git,ghostty,mise,nvim,rex,zsh}
```

Transfer the archive to the new Mac. With the archive in Downloads, extract it into the new user's home and run the installer:

```sh
tar -xzf "$HOME/Downloads/mac-setup.tar.gz" -C "$HOME"
cd "$HOME/env-setup"
./run --dry
./run
```

The dotfiles stage uses the copy at `~/.dotfiles`, including local edits. When that directory is absent, it clones the published `wiigg/dotfiles` repository and initializes its Neovim submodule. If the published copy predates the setup you want, transfer the local working copy first.

## What the runner installs

| Stage | Result |
| --- | --- |
| `01_xcode.sh` | Requests Apple's Command Line Tools and waits for their installation. |
| `02_zsh.sh` | Sets Zsh as the login shell and installs Oh My Zsh, autosuggestions, and syntax highlighting. |
| `03_homebrew.sh` and `04_brewfile.sh` | Install Homebrew and missing entries from the workstation Brewfile. |
| `04_desktop_apps.sh` | Installs the remaining desktop apps, FiraCode Nerd Font, and full Xcode. Selects Xcode for developer tools and completes first launch. |
| `05_dotfiles.sh` | Links Git, Zsh, Neovim, mise, Ghostty, and Rex settings. Installs Node LTS, Go, Hugo, pnpm, Dart Sass, and Playwright CLI through mise, plus Python 3.13 through uv. |
| `06_system_config.sh` | Restores Finder and screenshot settings, creates `~/Documents/Screenshots`, and applies the ten pinned apps and 46-point icon size to the right-hand Dock. |

The desktop stage checks for existing app bundles before installing. On a fresh Mac it uses Homebrew casks for apps such as ChatGPT and Firefox Developer Edition, and verifies the vendor signature for Redact. The `mas` CLI is installed on demand to restore Xcode, Notability, and Unzip through the App Store. Xcode may ask you to accept its license. The Brewfile and mise config express package names and release channels, so new installs can receive newer versions.

Run a single stage by its filename, for example `./run 05_dotfiles` or `./run 06_system_config`. To preview the stage order, use `./run --dry`. Existing dotfiles with conflicting contents require a backup or merge before Stow can link them. The Dock stage checks that all ten apps exist before replacing its pinned app list.

## After installation

Open a new terminal and run:

```sh
brew bundle check --no-upgrade --file="$HOME/env-setup/Brewfile"
mise ls --current
node -v
uv python find --managed-python 3.13
dockutil --list
```

Sign in to 1Password, enable its SSH agent and CLI integration, and authorize your Git signing key. Restore accounts and personal files separately. Neovim installs its configured plugins at first launch. If you use the Dell U3223QE firmware updater, obtain it from Dell for that monitor. VS Code is installed as an application only.

## Refresh the Homebrew snapshot

From this repository, save the current formulae, casks, and taps:

```sh
brew bundle dump --formula --cask --tap --no-describe --force --file=Brewfile
```
