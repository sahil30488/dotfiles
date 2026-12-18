#!/bin/bash
# Rebuild and reinstall AeroSpace from the fork ~/code/AeroSpace (branch feature/focus-mru: 'focus mru-next|mru-prev').
#
# Follows upstream *releases*: it rebuilds only when a release newer than the feature's base appears,
# or when the feature branch itself changes. The feature branch (used for the upstream PR) is never rewritten:
# the build happens on the throwaway branch local/aerospace-build = target + feature commits.
#
# Nothing is installed unless the tests pass and the build is verified.
#
# Usage: update_aerospace_fork.sh [--check] [--force]
#   --check  only report what would happen
#   --force  rebuild even if nothing changed
set -euo pipefail

REPO="$HOME/code/AeroSpace"
FEATURE_BRANCH="feature/focus-mru"
BUILD_BRANCH="local/aerospace-build"
CERT="aerospace-codesign-certificate"
APP="/Applications/AeroSpace.app"
CLI="/opt/homebrew/bin/aerospace"
STATE_DIR="$HOME/.local/state/aerospace-fork"
STATE_FILE="$STATE_DIR/last-build"

check_only=false
force=false
for arg in "$@"; do
    case "$arg" in
        --check) check_only=true ;;
        --force) force=true ;;
        *) echo "Unknown option $arg" >&2; exit 1 ;;
    esac
done

# The upstream build scripts need Homebrew's bash >= 5 and swiftly, which come after /bin in the login PATH
export PATH="/opt/homebrew/bin:$PATH"

step() { echo; echo "==> $*"; }
die() { echo "ERROR: $*" >&2; exit 1; }
# output_contains <regex> <command...>: whether the command's output (stdout + stderr) matches.
# Not 'command | grep -q': grep -q exits on the first match, the command gets SIGPIPE,
# and with pipefail the whole pipeline fails even though it matched
output_contains() {
    local pattern="$1" output
    shift
    output="$("$@" 2>&1)" || true
    grep -q -- "$pattern" <<< "$output"
}

cd "$REPO"

#################
### Preflight ###
#################
step "Preflight"
test -z "$(git status --porcelain)" || die "$REPO has uncommitted changes. Commit or stash them first"
git remote get-url upstream > /dev/null 2>&1 || die "git remote 'upstream' (nikitabobko/AeroSpace) is missing"
cert_pem="$(security find-certificate -c "$CERT" -p 2> /dev/null)" || die "certificate '$CERT' not found in the keychain"
if ! echo "$cert_pem" | openssl x509 -noout -checkend 0 > /dev/null; then
    die "certificate '$CERT' expired. Create a new one (Keychain Access > Certificate Assistant), then re-grant Accessibility"
fi
if ! echo "$cert_pem" | openssl x509 -noout -checkend $((30 * 24 * 3600)) > /dev/null; then
    echo "WARNING: certificate '$CERT' expires within 30 days: $(echo "$cert_pem" | openssl x509 -noout -enddate)"
fi
original_branch="$(git branch --show-current)"

#####################
### Choose target ###
#####################
step "Fetching upstream"
git fetch --quiet --tags upstream

latest_tag="$(git for-each-ref --count=1 --sort=-v:refname --format='%(refname:short)' 'refs/tags/v*')"
if git grep -q "mru-next" "$latest_tag" -- grammar/commands-bnf-grammar.txt 2> /dev/null; then
    cat << EOF

'focus mru-next' is part of the upstream release $latest_tag. The fork isn't needed anymore. To switch back:
  1. Quit AeroSpace, then: rm -rf $APP $CLI
  2. Uncomment the AeroSpace cask in ~/dotfiles/brew_config/Brewfile
  3. bash ~/dotfiles/brew_config/sync_brew.sh
EOF
    exit 0
fi

feature_tip="$(git rev-parse "$FEATURE_BRANCH")"
feature_base="$(git merge-base "$FEATURE_BRANCH" upstream/main)"
# A release is used only if it already contains the feature's base. Otherwise the feature could depend on newer code
if git merge-base --is-ancestor "$feature_base" "$latest_tag"; then
    target="$(git rev-parse "$latest_tag^{commit}")"
    target_name="$latest_tag"
else
    target="$feature_base"
    target_name="the feature's base (latest release $latest_tag is older)"
fi

wanted_state="$target $feature_tip"
last_state="$(cat "$STATE_FILE" 2> /dev/null || true)"
mkdir -p "$STATE_DIR"
# First run: if the running AeroSpace is already exactly this build, just record it
if test -z "$last_state" && test "$target" = "$feature_base" &&
    output_contains "server version: .* $feature_tip" "$CLI" --version; then
    echo "$wanted_state" > "$STATE_FILE"
    last_state="$wanted_state"
fi
echo "Target:  $target_name ($(git rev-parse --short "$target"))"
echo "Feature: $(git log -1 --format='%h %s' "$feature_tip")"
if test "$wanted_state" = "$last_state" && ! $force; then
    echo "Up to date. Nothing to do (use --force to rebuild anyway)"
    exit 0
fi
if $check_only; then
    echo "An update is available. Run without --check to build and install it"
    exit 0
fi

#############################
### Build branch and test ###
#############################
cleanup() {
    git cherry-pick --abort > /dev/null 2>&1 || true
    git checkout --quiet "$original_branch" 2> /dev/null || true
}
trap cleanup EXIT

step "Preparing $BUILD_BRANCH"
if test "$target" = "$feature_base"; then
    # No newer release: build the feature branch as it is
    git checkout --quiet -B "$BUILD_BRANCH" "$feature_tip"
else
    # Newer release: replay the feature commits on top of it
    git checkout --quiet -B "$BUILD_BRANCH" "$target"
    git cherry-pick "$feature_base..$feature_tip" > /dev/null ||
        die "the feature conflicts with $target_name. Rebase $FEATURE_BRANCH manually, then run this script again"
fi
build_sha="$(git rev-parse HEAD)"

step "Running tests"
test_log="$STATE_DIR/test.log"
swift test > "$test_log" 2>&1 || die "tests failed, nothing was installed. Log: $test_log"
grep -E "Test run with .* passed" "$test_log" | tail -1

#############
### Build ###
#############
step "Building (a few minutes)"
version="0.0.0-mru"
rm -rf .release && mkdir .release
printf '%s\n%s\n%s\n' "$version" "$build_sha" "$(git rev-parse --short HEAD)" > .build-info.txt

# Upstream bug: build-release-cli.sh exits before codesign when the binary has no rpaths to strip
# ('grep -v' matches nothing + pipefail). So its exit code isn't trusted: the binary is checked and signed below
./script/build-release-cli.sh --build-info-file "$PWD/.build-info.txt" > .release/build-cli.log 2>&1 || true
test -x .release/aerospace || die "CLI build failed. Log: $REPO/.release/build-cli.log"
output_contains "client version: $version $build_sha" .release/aerospace --version ||
    die "the built CLI doesn't carry the expected build hash. Log: $REPO/.release/build-cli.log"
codesign --force -s "$CERT" .release/aerospace

./script/build-release-app.sh --build-info-file "$PWD/.build-info.txt" --build-version "$version" > .release/build-app.log 2>&1 ||
    die "app build failed. Log: $REPO/.release/build-app.log"

step "Verifying the build"
codesign --verify --deep --strict .release/AeroSpace.app
codesign --verify .release/aerospace
output_contains "^Authority=$CERT$" codesign -dvv .release/AeroSpace.app || die "the app isn't signed with $CERT"
grep -q "mru-next" .release/AeroSpace.app/Contents/MacOS/AeroSpace || die "the built app doesn't contain mru-next"
echo "OK: signed with $CERT, contains mru-next"

###############
### Install ###
###############
step "Installing"
# Copy next to the destination first, so the swap is two renames and a failed copy never leaves AeroSpace missing
rm -rf "$APP.new" && cp -R .release/AeroSpace.app "$APP.new"
cp .release/aerospace "$CLI.new"

osascript -e 'tell application id "bobko.aerospace" to quit' > /dev/null 2>&1 || true
for _ in $(seq 1 15); do pgrep -f "$APP/Contents/MacOS/AeroSpace" > /dev/null || break; sleep 1; done
pgrep -f "$APP/Contents/MacOS/AeroSpace" > /dev/null && die "AeroSpace didn't quit. Nothing was replaced. The new build is at $APP.new"

rm -rf "$APP.old" && mv "$APP" "$APP.old"
mv "$APP.new" "$APP"
mv "$CLI.new" "$CLI"
rm -rf "$APP.old"

open "$APP"
for _ in $(seq 1 20); do
    if output_contains "server version: $version $build_sha" "$CLI" --version; then break; fi
    sleep 1
done
output_contains "server version: $version $build_sha" "$CLI" --version ||
    die "the new AeroSpace didn't start or reports a different version. Check: $CLI --version"

mkdir -p "$STATE_DIR"
echo "$wanted_state" > "$STATE_FILE"
step "Done. AeroSpace $version ($(git rev-parse --short HEAD), on $target_name) is running"
