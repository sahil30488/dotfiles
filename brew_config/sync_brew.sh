#!/bin/bash
set -euo pipefail

BREWFILE="$HOME/dotfiles/brew_config/Brewfile"

echo "==> Installing declared packages..."
HOMEBREW_NO_INSTALL_CLEANUP=1 brew bundle install --file="$BREWFILE"

echo "==> Removing undeclared packages..."
brew bundle cleanup --force --file="$BREWFILE"

echo "==> Removing unused dependencies..."
brew autoremove

echo "==> Cleaning outdated downloads and versions..."
brew cleanup || echo "WARNING: Cache cleanup failed; package synchronization continued."

echo "==> Verifying Brewfile..."
brew bundle check --file="$BREWFILE"

echo "==> Homebrew is synchronized."
