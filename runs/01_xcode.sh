#!/usr/bin/env bash
set -euo pipefail

if ! pkgutil --pkg-info com.apple.pkg.CLTools_Executables >/dev/null 2>&1; then
    xcode-select --install
    echo "Waiting for Xcode CLT to finish..."
    until pkgutil --pkg-info com.apple.pkg.CLTools_Executables >/dev/null 2>&1; do
        sleep 10
    done
else
    echo "Xcode Command Line Tools are already installed."
fi
