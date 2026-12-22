# Shortcuts cheat sheet

Custom shortcuts across the system, collected from the live configs (2026-12-18; kitty, Neovim and AeroSpace rechecked 2026-12-22).
Key names: **Alt** = Option (⌥), **Cmd** = ⌘, **Ctrl** = ⌃, **Shift** = ⇧.
Every `~/.config/<app>` folder below is a stow symlink into `~/dotfiles/<app>/.config/<app>` (see README.md).

| Layer | Config file |
|---|---|
| System remaps | `~/.config/karabiner/karabiner.json` (Karabiner-Elements) |
| Window manager | `~/.config/aerospace/aerospace.toml` (AeroSpace, custom fork) |
| Terminal | `~/.config/kitty/kitty.conf` |
| Status bar | `~/.config/sketchybar/`; window borders `~/.config/borders/bordersrc` |
| Shell | `~/.config/fish/config.fish`, `~/.config/fish/functions/` |
| File manager | `~/.config/yazi/keymap.toml` |
| Editor | `~/.config/nvim/lua/keymaps.lua`, `~/.config/nvim/lua/plugins/*.lua` |

Key events pass through these layers in order: **Karabiner → AeroSpace → app (kitty → fish / nvim)**.
A key grabbed by an earlier layer never reaches the later ones (see [Known conflicts](#known-conflicts)).

---

## 1. System (Karabiner-Elements)

These apply in **every app**.

| Keys | Does |
|---|---|
| `Fn` | acts as **Ctrl** |
| ``Cmd+` `` | **Quit app** (sends Cmd+Q) |
| `Cmd+Q` | disabled (prevents accidental quits) |
| `Ctrl+Q` | disabled |
| `Ctrl+W` | **Close window/tab** (sends Cmd+W) |
| `Cmd+W` | disabled |
| `Left Shift+Caps Lock` | Page Down |
| `Right Shift+Caps Lock` | Cmd + Mission Control |

### Screenshots (bound in AeroSpace, run `~/.config/aerospace/screenshot_clipboard.sh`)

| Keys | Does |
|---|---|
| `Ctrl+Shift+S` | Select an area → saved to `~/Pictures/Screenshots/` **and** copied to the clipboard |
| `Ctrl+Shift+F` | Full screen → saved **and** copied to the clipboard |

### Menu bar (SketchyBar)

| Action | Does |
|---|---|
| Move pointer to the top edge of the screen | reveals the native macOS menu bar; SketchyBar hides while it or its menus show (`sketchybar-menubar` service) |
| Click a workspace pill | switches to that workspace |
| Click the clock | opens Calendar |
| Click the volume | mute / unmute |
| Scroll on the volume | volume up / down |
| Click the battery | opens Battery settings |

Only workspaces with windows (plus the focused one) are shown, each with its app icons.
A red **SERVICE** badge appears while AeroSpace is in service mode. Battery turns amber below 30% and red below 20%.
The accent colour (focused workspace, window border, kitty cursor) follows the wallpaper: `wall` picks a contrasting colour, and launchd rotates wallpaper + accent every 30 min (`local.wallaccent`).
Bar and borders run as launchd services: `brew services restart sketchybar` / `brew services restart borders`.

### Keyboard behaviour (`dotfiles/mac_config.sh`)

Fast key repeat (`KeyRepeat 6`, `InitialKeyRepeat 15`); holding a key repeats it instead of showing the accent menu; smart quotes/dashes off; `Tab` moves between all UI controls.

---

## 2. AeroSpace (window manager)

### Focus and move

| Keys | Does |
|---|---|
| `Alt+H / J / K / L` | Focus window left / down / up / right |
| `Alt+Shift+H / J / K / L` | Move window left / down / up / right |
| `Alt+Tab` | Focus most-recently-used window (custom `mru-next`) |
| `Alt+Shift+Tab` | Focus previous window (wraps around) |
| `Alt+-` / `Alt+=` | Shrink / grow window |

### Layout

| Keys | Does |
|---|---|
| `Alt+/` | Tiles layout (toggle horizontal ↔ vertical) |
| `Alt+,` | Accordion layout (toggle horizontal ↔ vertical) |

### Workspaces (1–10)

Top letter row switches; number row sends the window.

| Workspace | 1 | 2 | 3 | 4 | 5 | 6 | 7 | 8 | 9 | 10 |
|---|---|---|---|---|---|---|---|---|---|---|
| **Go to** (`Alt+…`) | Q | W | E | R | T | Y | U | I | O | P |
| **Send window** (`Alt+…`) | 1 | 2 | 3 | 4 | 5 | 6 | 7 | 8 | 9 | 0 |

`Alt+M` goes to workspace **M** (music). YouTube Music always opens there.

### Launch apps

| Keys | Does |
|---|---|
| `Ctrl+T` | New kitty window |
| `Ctrl+B` | New Brave window |
| `Ctrl+F` | kitty running yazi (file manager) |

### Service mode: `Alt+Shift+;` (red SERVICE badge in the bar), then

| Key | Does (then returns to normal mode) |
|---|---|
| `Esc` | Reload config |
| `R` | Reset layout (flatten workspace tree) |
| `F` | Toggle floating ↔ tiling |
| `Backspace` | Close all windows except the current one |
| `Alt+Shift+H / J / K / L` | Join with the window left / down / up / right |

Finder, System Settings and Activity Monitor always open **floating**.

---

## 3. kitty (terminal)

### Windows, splits, tabs

| Keys | Does |
|---|---|
| `Cmd+Enter` or `Ctrl+Shift+\` | Split side-by-side, in the current folder |
| `Cmd+Shift+Enter` or `Ctrl+Shift+'` | Split top/bottom, in the current folder |
| `Ctrl+Shift+Enter` | New split (built-in; opens in `~`) |
| `Ctrl+Shift+T` | New tab, in the current folder |
| `Ctrl+Shift+M` | Zoom current split to full window / back |
| `Ctrl+[` / `Ctrl+]` | Previous / next split. kitty takes `Ctrl+[`, so use the real `Esc` key for Escape |
| `Ctrl+Shift+[` / `]` | Previous / next split (built-in) |
| `Ctrl+Shift+=` / `Ctrl+Shift+-` | Grow / shrink the focused split |
| `Ctrl+Shift+Left / Right` | Previous / next tab (built-in) |
| `exit` or `Ctrl+D` (at the prompt) | Close the current split |
| `Ctrl+W` | Close the focused split; asks first if a command is running. The last split closes its tab (Karabiner sends Cmd+W) |
| `Ctrl+Shift+W` | Close the whole tab (Karabiner sends Cmd+Shift+W) |
| `Ctrl+Shift+Y` | Fork the Claude Code session in this split into a new split (`claude-fork.sh`, see README) |

Over `kitten ssh` (fish: `s`), new splits/tabs opened with the keys above connect to the same server.

### Output and scrollback (shell integration)

| Keys | Does |
|---|---|
| `Ctrl+Shift+Z` / `Ctrl+Shift+X` | Jump to previous / next command prompt |
| `Ctrl+Shift+G` | Last command's output in a pager (`q` closes, `/` searches) |
| `Ctrl+Shift+H` | Whole scrollback in a pager (20k lines + 64 MB extra) |
| Click on the command line | Move the cursor there |

Long commands (>15 s) send a macOS notification when they finish while the window is unfocused.

### Hints: pick things on screen with the keyboard

| Keys | Does |
|---|---|
| `Ctrl+Shift+E` | Label all URLs; press a label to open it |
| `Ctrl+Shift+P`, then `F` | Pick a file path and insert it at the prompt |
| `Ctrl+Shift+P`, then `H` | Pick a hash (git commit) and insert it |
| `Ctrl+Shift+P`, then `L` | Pick a line and insert it |

### Look and general

| Keys | Does |
|---|---|
| `Cmd+C` / `Cmd+V` | Copy / paste |
| `Cmd+Click` | Open link under the pointer |
| `Cmd+=` / `Cmd+-` | Bigger / smaller font (default 14 pt) |
| `Cmd+Shift+=` / `Cmd+Shift+-` | Background more / less opaque, in steps of 0.1. Lasts until the window closes; the default is `background_opacity` (0.70) |
| `Ctrl+Shift+F5` | Reload config (font, socket, title bar, Option key need a full restart) |
| **Left** Option | acts as **Alt** inside kitty; right Option still types special characters |

Quit kitty with ``Cmd+` `` (Karabiner). `kitty_mod` is `Ctrl+Shift`.
Security: remote control only via the local socket (`/tmp/kitty-<pid>`); programs reading the clipboard trigger a prompt.

---

## 4. fish (shell)

### Abbreviations: type, then Space/Enter expands them

| Type | Becomes |
|---|---|
| `n` | `nvim` (so `n .` opens the current folder) |
| `cc` | `claude` (the C compiler is still `command cc` / `clang`) |
| `lg` | `lazygit` |
| `g` | `git` |
| `gs` | `git status` |
| `gd` | `git diff` |
| `gl` | `git log --oneline --graph -20` |
| `s` | `kitten ssh` (ssh that brings kitty's terminfo and features to the server) |

### Commands

| Command | Does |
|---|---|
| `y` | Open yazi; on quit, the shell `cd`s to the folder you ended in |
| `wall` | Random wallpaper from `~/Pictures/wallpapers` + matching accent (bar, borders, kitty cursor) |
| `wall <file>` | Set a specific wallpaper (path or file name) + accent |
| `wall --apply` / `wall --current` | Re-apply accent for current wallpaper / show current wallpaper and accent |
| `z <words>` | Jump to the most frecent folder matching the words (zoxide) |
| `zi` | Pick a folder interactively with fzf |

### Keys (fzf)

| Keys | Does |
|---|---|
| `Ctrl+R` | Fuzzy-search command history |
| `Alt+C` (left Option) | Fuzzy-pick a subfolder and `cd` into it |
| `Ctrl+T` | Fuzzy-pick files into the command line, **currently blocked by AeroSpace** (see conflicts) |

---

## 5. yazi (file manager)

| Keys | Does |
|---|---|
| `Space q` | Quit |
| `q` | disabled (prevents accidental quits) |
| `Space Space` | Toggle selection and move down |

---

## 6. Neovim

Leader is **Space**.

### Files and search (Telescope / neo-tree)

| Keys | Does |
|---|---|
| `Space f` | Find files |
| `Space g` | Live grep (search text) |
| `Space c` | Grep the word under the cursor |
| `Space h` | Recent files |
| `Space r` | Registers |
| `Space i` | Git status |
| `Space p` | Clipboard history (neoclip) |
| `Space o` | Telescope file browser |
| `Ctrl+P` | neo-tree file tree (floating) |
| `Space b` | neo-tree buffer list |
| In Telescope: `Ctrl+J / K` | Next / previous result |
| In Telescope: `Ctrl+Q` | Send selected results to the quickfix list |
| In neo-tree: `Backspace` / `.` / `H` / `/` | Up a folder / set root / toggle hidden / fuzzy find |

### Telescope file browser (`Space o`, normal mode)

| Keys | Does |
|---|---|
| `a` / `r` / `m` / `y` / `d` | Create / rename / move / copy / delete |
| `o` | Open with the system app |
| `p` / `` ` `` / `c` | Go to the parent folder / home / the cwd |
| `cd` | Change Neovim's cwd to the current folder |
| `f` / `h` / `s` | Toggle files ↔ folders / toggle hidden files / select all |
| `Backspace` | Up a folder |
| `/` | Start typing a search |
| `PageUp` / `PageDown` | Scroll the preview |

### Editing and navigation

| Keys | Does |
|---|---|
| `jj` (insert mode) | Escape |
| `Esc` or `jj` (leaving insert mode) | **Auto-saves** the file, like `:w` (formatting and linting run too) |
| `0` / `1` | End of line (`$`) / first non-blank (`^`), **remapped** |
| `Tab` / `Shift+Tab` | Next / previous buffer |
| `Ctrl+H / J / K / L` | Move to split left / down / up / right |
| `Ctrl+Arrows` | Resize split |
| `ss` / `sv` / `sq` / `sm` | Vertical split / horizontal split / close split / maximize toggle |
| `<` / `>` (visual) | Indent and keep the selection |
| `Enter` / `Backspace` (normal) | Grow / shrink treesitter selection |
| `Space /` | Toggle comment |
| `ys{motion}{char}` / `yss{char}` | Surround text / the whole line with `{char}` (nvim-surround) |
| `ds{char}` / `cs{old}{new}` | Delete / change surrounding `{char}` |
| `Space +` / `Space -` | Increment / decrement number |
| `Space nh` | Clear search highlight |
| `Space w` | Save all |
| `Space q` | Close buffer (quit if it's the last one) |
| `Space 1` | Quit without saving |
| ``Space ` `` | Quit all |
| `Space mp` | Format file / selection (conform) |
| `Space l` | Lint file |
| `Space t` | Toggle tag outline (Vista) |
| `Space ?` | Show buffer keymaps (which-key) |
| `Space G` | Lazygit in a floating window (snacks) |
| `Space N` | Notification history (snacks) |
| `Ctrl+\` | Toggle terminal |

`s` on its own is disabled (it's the prefix for the split keys).

### LSP (when a language server is attached)

| Keys | Does |
|---|---|
| `gd` | Go to declaration |
| `gD` | Definitions (Telescope) |
| `gR` | References (Telescope) |
| `gi` | Implementations (Telescope) |
| `gt` | Type definitions (Telescope) |
| `K` | Hover documentation |
| `R` | Rename symbol |
| `Space a` | Code actions |
| `Space d` | Diagnostics for this file (Telescope) |
| `Space Shift+D` | Diagnostics for this line |
| `Space rs` | Restart LSP |
| `gp` | Preview definition in a float (goto-preview) |
| `gq` | Close all preview floats |

### Git hunks (gitsigns)

| Keys | Does |
|---|---|
| `]h` / `[h` | Next / previous changed hunk |
| `Space Hp` | Preview hunk |
| `Space Hs` | Stage hunk |
| `Space Hr` | Reset hunk |
| `Space Hb` | Blame line |

### Completion menu (blink.cmp)

| Keys | Does |
|---|---|
| `Ctrl+J / K` | Next / previous suggestion |
| `Ctrl+Space` | Show suggestions |
| `Ctrl+E` | Close menu |
| `Enter` | Confirm the selected item |
| `Tab` | Accept the selected (or first) item; in a snippet, jump to the next placeholder |
| `Shift+Tab` | Previous snippet placeholder |
| `Ctrl+B / F` | Scroll docs, **blocked by AeroSpace** |

---

## Known conflicts

Found while collecting this list.

| Key | Wanted by | Taken by | Effect |
|---|---|---|---|
| `Ctrl+T` | fzf file picker (fish) | AeroSpace (new kitty) | fzf's `Ctrl+T` never fires |
| `Ctrl+F`, `Ctrl+B` | Vim page down/up; blink.cmp doc scroll | AeroSpace (yazi, Brave) | Those Vim/cmp keys never fire |
| `Ctrl+W` | Shell: delete word back; Vim: `Ctrl+W` window commands | Karabiner (→ Cmd+W) | Closes the kitty split instead (kitty maps Cmd+W to that) |

Fixed since: `Ctrl+Shift+W` used to close the whole kitty window, and now closes the tab (kitty maps Cmd+Shift+W). gitsigns' hunk preview moved off `gp` to `Space Hp`.

AeroSpace bindings are global hotkeys, and the Karabiner rule has no per-app condition, so both
win over every app. Typical fixes: move the AeroSpace launchers to `Alt+Shift+…`, and limit the
Karabiner `Ctrl+W` rule to non-terminal apps with a `frontmost_application_unless` condition.
