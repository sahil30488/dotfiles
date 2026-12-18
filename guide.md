## brew install

/bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"

    echo >> /Users/sahilsharma/.zprofile
    echo 'eval "$(/opt/homebrew/bin/brew shellenv zsh)"' >> /Users/sahilsharma/.zprofile
    eval "$(/opt/homebrew/bin/brew shellenv zsh)"


## Brew bundel install
brew bundle install --no-upgrade --file="$HOME/dotfiles/brew_config/Brewfile"

## Git: global secret-scanning hook
Runs gitleaks on staged changes before every commit in every repo (installed by the Brewfile).

    git config --global core.hooksPath ~/dotfiles/git/hooks

False positive: add `gitleaks:allow` in a comment on that line, or its fingerprint to `.gitleaksignore` in the repo.
Skip once: `git commit --no-verify`. Scan a repo's whole history: `gitleaks git <repo> --redact`.
