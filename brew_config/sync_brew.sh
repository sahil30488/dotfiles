#!/bin/bash
# Keep Homebrew in step with what is declared, in two separate places:
#
#   System packages      ~/dotfiles/brew_config/Brewfile   permanent, committed to dotfiles
#   Experiment packages  ~/experiments/<name>/Brewfile     temporary, one file per experiment
#
# A package stays installed while at least one of these files declares it. A
# dependency shared by two experiments, or by an experiment and the system, is
# removed only when the last file that needs it is gone. So ending an
# experiment is: delete its folder, then run `sync`.
set -euo pipefail

SYSTEM_BREWFILE="$HOME/dotfiles/brew_config/Brewfile"
EXPERIMENTS_DIR="${EXPERIMENTS_DIR:-$HOME/experiments}"
MERGED=""

usage() {
	cat <<EOF
Usage: $(basename "$0") <command>

  plan [--without NAME]  Show what sync would install and remove, and what is outdated.
                         Changes nothing. --without previews ending experiment NAME.
  sync                   Install declared packages and remove undeclared ones. Never upgrades.
  upgrade                Upgrade every outdated package (pinned ones are skipped),
                         then check for broken library links.
  clean                  Delete old package versions and all download caches.
  status                 List experiments with their folder size and Homebrew packages.

System Brewfile:  $SYSTEM_BREWFILE
Experiments:      $EXPERIMENTS_DIR/<name>/Brewfile
EOF
}

remove_merged() {
	if [ -n "$MERGED" ]; then rm -f "$MERGED"; fi
}
trap remove_merged EXIT

# Write the system Brewfile plus every experiment Brewfile (except $1, if given)
# into one temporary file, and point MERGED at it.
build_merged_brewfile() {
	local skip="${1:-}" f name
	MERGED="$(mktemp -t brewfile)"
	{
		echo "# ---- system: $SYSTEM_BREWFILE"
		cat "$SYSTEM_BREWFILE"
		echo
		for f in "$EXPERIMENTS_DIR"/*/Brewfile; do
			[ -f "$f" ] || continue
			name="$(basename "$(dirname "$f")")"
			[ "$name" = "$skip" ] && continue
			echo "# ---- experiment: $name"
			cat "$f"
			echo
		done
	} >"$MERGED"
}

check_linkage() {
	local out
	echo "==> Checking for broken library links..."
	if out="$(brew linkage --test 2>&1)"; then
		echo "No broken links."
	else
		echo "$out" | tail -40
		echo "WARNING: some packages have broken library links (above). Fix each with 'brew upgrade <name>' or 'brew reinstall <name>'." >&2
	fi
}

cmd_plan() {
	local skip=""
	if [ "${1:-}" = "--without" ]; then
		skip="${2:?--without needs an experiment name}"
		if [ ! -d "$EXPERIMENTS_DIR/$skip" ]; then
			echo "No experiment named '$skip' in $EXPERIMENTS_DIR." >&2
			exit 1
		fi
		echo "(Previewing the system as if experiment '$skip' were deleted.)"
	fi
	build_merged_brewfile "$skip"

	echo "==> Declared but not installed (sync would install these):"
	brew bundle check --verbose --no-upgrade --file="$MERGED" || true

	echo
	echo "==> Not declared anywhere (sync would uninstall these), and caches sync would clear:"
	brew bundle cleanup --file="$MERGED" || true

	echo
	echo "==> Outdated (only 'upgrade' touches these):"
	brew outdated || true
	local pinned
	pinned="$(brew list --pinned)"
	if [ -n "$pinned" ]; then
		echo "Pinned (upgrade skips these): $(echo "$pinned" | tr '\n' ' ')"
	fi
}

cmd_sync() {
	build_merged_brewfile
	echo "==> Installing declared packages (no upgrades)..."
	HOMEBREW_NO_INSTALL_CLEANUP=1 brew bundle install --no-upgrade --file="$MERGED"

	echo "==> Removing packages that no Brewfile declares..."
	brew bundle cleanup --force --file="$MERGED"
	brew autoremove

	echo "==> Verifying..."
	brew bundle check --no-upgrade --file="$MERGED"
	# Installing a new formula can still upgrade its outdated dependencies,
	# which can break other packages linked against the old version.
	check_linkage
	echo "==> Homebrew matches the system and experiment Brewfiles."
}

cmd_upgrade() {
	echo "==> Upgrading outdated packages (pinned ones are skipped)..."
	brew upgrade
	check_linkage
}

free_kb() {
	df -k / | awk 'NR == 2 { print $4 }'
}

cmd_clean() {
	local before after
	before="$(free_kb)"
	echo "==> Removing old versions and all download caches..."
	brew cleanup --prune=all
	after="$(free_kb)"
	echo "==> Freed about $(((after - before) / 1024)) MB."
}

cmd_status() {
	local d name found=0
	for d in "$EXPERIMENTS_DIR"/*/; do
		[ -d "$d" ] || continue
		found=1
		name="$(basename "$d")"
		printf '%-32s %8s\n' "$name" "$(du -sh "$d" 2>/dev/null | cut -f1)"
		if [ -f "$d/Brewfile" ]; then
			grep -E '^[[:space:]]*(tap|brew|cask|mas)[[:space:]]' "$d/Brewfile" | sed 's/^[[:space:]]*/    /' || true
		fi
	done
	if [ "$found" = 0 ]; then
		echo "No experiments in $EXPERIMENTS_DIR."
	fi
}

case "${1:-}" in
plan) shift; cmd_plan "$@" ;;
sync) cmd_sync ;;
upgrade) cmd_upgrade ;;
clean) cmd_clean ;;
status) cmd_status ;;
"" | -h | --help | help) usage ;;
*)
	echo "Unknown command: $1" >&2
	usage >&2
	exit 2
	;;
esac
