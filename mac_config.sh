
#!/usr/bin/env bash
set -euo pipefail

echo "Applying macOS preferences..."

# ── 1. Dock ───────────────────────────────────────────────

# Hide Dock until the pointer reaches the screen edge
defaults write com.apple.dock autohide -bool true

# Remove delay before the hidden Dock appears
defaults write com.apple.dock autohide-delay -float 0

# Shorten the Dock show/hide animation
defaults write com.apple.dock autohide-time-modifier -float 0.15

# Keep open-app indicators visible
defaults write com.apple.dock show-process-indicators -bool true

# make dock smaller
defaults write com.apple.dock tilesize -int 32

# dont keep recents in dock
defaults write com.apple.dock show-recents -bool false

# ── 2. Trackpad ───────────────────────────────────────────

# Enable tap-to-click on the built-in trackpad
defaults write com.apple.AppleMultitouchTrackpad Clicking -bool true
defaults write com.apple.driver.AppleBluetoothMultitouch.trackpad Clicking -bool true

# ── 3. Keyboard ───────────────────────────────────────────

# Faster key repeat and shorter delay when holding a key
defaults write NSGlobalDomain KeyRepeat -int 6
defaults write NSGlobalDomain InitialKeyRepeat -int 15

# Make held keys repeat instead of showing accent menus
defaults write NSGlobalDomain ApplePressAndHoldEnabled -bool false

# Disable smart punctuation that can interfere with code
defaults write NSGlobalDomain NSAutomaticQuoteSubstitutionEnabled -bool false
defaults write NSGlobalDomain NSAutomaticDashSubstitutionEnabled -bool false


# Allow Tab to navigate more types of UI controls
defaults write NSGlobalDomain AppleKeyboardUIMode -int 3

# ── 4. Finder ─────────────────────────────────────────────

# Use List view for new Finder windows
defaults write com.apple.finder FXPreferredViewStyle -string "Nlsv"

# Show file extensions, e.g. .py, .sh, .toml
defaults write NSGlobalDomain AppleShowAllExtensions -bool true

# Show the current folder path and file information
defaults write com.apple.finder ShowPathbar -bool true
defaults write com.apple.finder ShowStatusBar -bool true

# Search the current folder by default
defaults write com.apple.finder FXDefaultSearchScope -string "SCcf"

# Keep folders above files when sorting by name
defaults write com.apple.finder _FXSortFoldersFirst -bool true

# ── 5. Save and print dialogs ─────────────────────────────

# Expand Save and Print dialogs by default
defaults write NSGlobalDomain NSNavPanelExpandedStateForSaveMode -bool true
defaults write NSGlobalDomain NSNavPanelExpandedStateForSaveMode2 -bool true
defaults write NSGlobalDomain PMPrintingExpandedStateForPrint -bool true
defaults write NSGlobalDomain PMPrintingExpandedStateForPrint2 -bool true

# ── 6. Screenshots ────────────────────────────────────────

# Save screenshots as PNG and omit window shadows
defaults write com.apple.screencapture type -string "png"
defaults write com.apple.screencapture disable-shadow -bool true

# ── 7. Spaces ─────────────────────────────────────────────

# Keep "Displays have separate Spaces" on (false means separate).
# SketchyBar needs it; with it off, clicks on the bar never reach SketchyBar.
# Takes effect after logging out and back in.
defaults write com.apple.spaces spans-displays -bool false

# ── 8. Apply changes ──────────────────────────────────────

killall Dock 2>/dev/null || true
killall Finder 2>/dev/null || true
killall SystemUIServer 2>/dev/null || true

echo "Done. Some settings may require signing out or restarting."

