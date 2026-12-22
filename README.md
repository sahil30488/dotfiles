# dotfiles

My macOS setup: AeroSpace (tiling windows), SketchyBar and borders (status bar and window borders), kitty, fish, Neovim, yazi and Karabiner-Elements. Configs are managed with [GNU Stow](https://www.gnu.org/software/stow/).

## How it is organised

Each config is a stow *package*: a folder that mirrors where its files belong under the home folder. Running `stow` creates the symlinks.

```
~/dotfiles/kitty/.config/kitty/kitty.conf   ← the real file, tracked here
~/.config/kitty  →  ~/dotfiles/kitty/.config/kitty   (symlink made by stow)
```

| Packages (stowed into `~`) | Not packages (used in place) |
|---|---|
| `aerospace` `borders` `fish` `karabiner` `kitty` `nvim` `sketchybar` `yazi` | `brew_config/` Brewfile and sync script<br>`wall/` wallpaper accent-colour script<br>`git/hooks/` global pre-commit hook<br>`aerospace_config/` script to update my AeroSpace fork<br>`mac_config.sh` macOS preferences |

The folders on the right are referenced by full path (for example `~/dotfiles/wall/wall`), so the repo must be cloned to `~/dotfiles`.

## Setting up a new Mac

1. Install Homebrew:

   ```sh
   /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
   echo 'eval "$(/opt/homebrew/bin/brew shellenv zsh)"' >> ~/.zprofile
   eval "$(/opt/homebrew/bin/brew shellenv zsh)"
   ```

2. Clone this repo and install everything in the Brewfile:

   ```sh
   git clone https://github.com/sahil30488/dotfiles.git ~/dotfiles
   brew bundle install --no-upgrade --file="$HOME/dotfiles/brew_config/Brewfile"
   ```

3. Link the configs. Stow refuses to overwrite files it didn't create, so move any existing `~/.config/<app>` folder out of the way first.

   ```sh
   cd ~/dotfiles && stow -t ~ aerospace borders fish karabiner kitty nvim sketchybar yazi
   ```

4. Finish the pieces stow doesn't cover:

   ```sh
   git config --global core.hooksPath ~/dotfiles/git/hooks   # secret-scanning hook, below
   ya pkg install                                             # yazi plugins and flavors from package.toml
   cp ~/dotfiles/wall/local.wallaccent.plist ~/Library/LaunchAgents/ && \
     launchctl bootstrap gui/$(id -u) ~/Library/LaunchAgents/local.wallaccent.plist
   bash ~/dotfiles/mac_config.sh                              # macOS preferences
   ```

   The launch agent runs `wall`, which writes the wallpaper accent colour into kitty, SketchyBar and borders. `kitty/accent.conf` is generated, so it isn't in git.

## Day to day

- **Edit configs in place.** `~/.config/kitty/kitty.conf` and `~/dotfiles/kitty/.config/kitty/kitty.conf` are the same file, so edit either one and commit from `~/dotfiles`.
- **Add a new app:** `mkdir -p ~/dotfiles/<app>/.config && mv ~/.config/<app> ~/dotfiles/<app>/.config/ && cd ~/dotfiles && stow -t ~ <app>`
- **Remove an app's links:** `stow -D -t ~ <app>`
- **Fork a Claude Code chat into a side pane:** press `ctrl+shift+y` in a kitty pane running Claude Code. kitty's `claude-fork.sh` splits the pane and runs `claude --resume <session> --fork-session` there, without calling the model, so side questions don't grow the main chat's context. Press it inside a fork to go a level deeper. `/exit` in the fork closes its pane. The pane stays open only if Claude fails, so you can read the error. It needs `allow_remote_control` and `listen_on` in `kitty.conf`.
- **kitty splits:**

  | Key | Action |
  |---|---|
  | `cmd+enter` / `cmd+shift+enter` | New split beside / below, in the same folder |
  | `ctrl+[` / `ctrl+]` | Previous / next split. kitty takes `ctrl+[`, so use the real Esc key for Escape. |
  | `ctrl+w` | Close the focused split. It asks first if a command is running. The last split closes its tab. |
  | `ctrl+shift+w` | Close the whole tab |
  | `ctrl+shift+m` | Zoom the focused split and back |
  | `ctrl+shift+=` / `ctrl+shift+-` | Grow / shrink the focused split. Font size moves to `cmd+=` / `cmd+-`. |

  Karabiner turns `ctrl+w` into `cmd+w` and blocks the real `cmd+w`, so `kitty.conf` binds the `cmd` versions. Split border colours come from the wallpaper accent through `wall/split_colours.py`: a pale tint for the focused split and a dark tint for the others.
- **Install Homebrew packages** by declaring them, then running `brew_config/sync_brew.sh`:
  - Permanent tools go in `brew_config/Brewfile`.
  - Packages for a temporary experiment go in `~/experiments/<name>/Brewfile`, outside this repo. Deleting that folder and running `sync` uninstalls them, unless another Brewfile still declares them.

  | Command | What it does |
  |---|---|
  | `plan` | Dry run: what `sync` would install and uninstall, and what is outdated. `plan --without <name>` previews ending an experiment. |
  | `sync` | Installs everything declared and uninstalls everything not declared in any Brewfile. Never upgrades. |
  | `upgrade` | Upgrades outdated packages (pinned ones are skipped), then checks for broken library links |
  | `clean` | Deletes old versions and download caches to free disk space |
  | `status` | Lists experiments with their size and Homebrew packages |

## Git: global secret-scanning hook

Every commit in every repo on this Mac runs `git/hooks/pre-commit`, which scans the staged changes with gitleaks and blocks the commit if it finds a secret. It is turned on by `core.hooksPath` (step 4).

- False positive: add `gitleaks:allow` in a comment on that line, or put the finding's fingerprint in `.gitleaksignore` in that repo.
- Skip the check once: `git commit --no-verify`.
- Scan a repo's whole history: `gitleaks git <repo> --redact`.
