#!/usr/bin/env bash
set -euo pipefail

if command -v brew >/dev/null; then
    echo "Homebrew is already installed."
else
    installer=$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)
    /bin/bash -c "$installer"
fi
