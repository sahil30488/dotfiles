# --- PATH: Homebrew first (fish otherwise appends it after /usr/bin via /etc/paths.d)
/opt/homebrew/bin/brew shellenv fish | source
fish_add_path "$HOME/.local/bin" # uv

# --- Environment (needed by scripts too)
set -gx EDITOR nvim
set -gx VISUAL nvim
set -gx STARSHIP_CONFIG ~/.config/starship/starship.toml

if status is-interactive
    set -g fish_greeting ""

    starship init fish | source
    zoxide init fish | source
    # Also make `cd` (and `cdi`) use zoxide; `z` and `zi` keep working.
    zoxide init fish --cmd cd | source

    fzf --fish | source
    set -gx FZF_DEFAULT_COMMAND 'fd --type f --hidden --exclude .git'
    set -gx FZF_CTRL_T_COMMAND $FZF_DEFAULT_COMMAND
    set -gx FZF_ALT_C_COMMAND 'fd --type d --hidden --exclude .git'

    # Abbreviations expand when typed (so `n .` becomes `nvim .`), and only in interactive shells,
    # so scripts and `make` still get the real /usr/bin/cc compiler.
    abbr --add n nvim
    abbr --add cc claude
    abbr --add lg lazygit
    abbr --add g git
    abbr --add gs git status
    abbr --add gd git diff
    abbr --add gl git log --oneline --graph -20
    # ssh via kitty: copies terminfo + shell integration to the remote host
    abbr --add s kitten ssh
end
