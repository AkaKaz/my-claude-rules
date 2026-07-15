#!/usr/bin/env bash
# Distribute personal Claude Code config (personal/) into ~/.claude/.
# Re-runnable and idempotent.
#
#   ./install.sh            symlink mode (default) — `git pull` alone updates live files
#   ./install.sh --copy     copy mode — re-run this after each `git pull`
#
# Note: this only handles the user-level CLAUDE.md/rules (local machine).
# The kazuma-cc plugin (skill + hook) updates separately via `/plugin`.
# @claude (cloud) reads neither of these — commit conventions into each repo for that.
set -euo pipefail

REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
SRC="$REPO_DIR/personal"
DEST="${CLAUDE_HOME:-$HOME/.claude}"
MODE="symlink"
[ "${1:-}" = "--copy" ] && MODE="copy"

mkdir -p "$DEST"

place() {
  local src="$1" dest="$2"
  [ -e "$src" ] || return 0
  # Back up a real (non-symlink) file/dir before replacing it.
  if [ -e "$dest" ] && [ ! -L "$dest" ]; then
    mv "$dest" "$dest.bak.$(date +%Y%m%d%H%M%S)"
    echo "backed up existing -> $dest.bak.*"
  fi
  rm -rf "$dest"
  if [ "$MODE" = "copy" ]; then
    cp -r "$src" "$dest"
  else
    ln -s "$src" "$dest"
  fi
  echo "$MODE  $dest -> $src"
}

place "$SRC/CLAUDE.md" "$DEST/CLAUDE.md"
place "$SRC/rules"    "$DEST/rules"

echo
if [ "$MODE" = "symlink" ]; then
  echo "done. update later with:  git -C \"$REPO_DIR\" pull"
else
  echo "done. update later with:  git -C \"$REPO_DIR\" pull && \"$REPO_DIR/install.sh\" --copy"
fi
