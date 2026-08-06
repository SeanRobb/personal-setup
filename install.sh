#!/bin/bash
# install.sh - Set up symlinks for dotfiles
# Works on any Mac - run after cloning the repo

set -e

REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

echo "=== Personal Setup Installer ==="
echo "Repo: $REPO_DIR"
echo ""

# Helper function to backup and link
link_file() {
    local src="$1"
    local dest="$2"

    if [ ! -f "$src" ]; then
        echo "  Skipping $dest (source not found)"
        return
    fi

    if [ -f "$dest" ] && [ ! -L "$dest" ]; then
        echo "  Backing up $dest -> ${dest}.backup"
        mv "$dest" "${dest}.backup"
    fi

    ln -sf "$src" "$dest"
    echo "  Linked $dest"
}

# --- Shell Config ---
echo "Shell config:"
link_file "$REPO_DIR/.zshrc" "$HOME/.zshrc"
link_file "$REPO_DIR/.profile" "$HOME/.profile"

# --- Claude Code ---
# Claude config used to live here and get symlinked into ~/.claude. It now
# ships from the seanrobb-plugins marketplace (SeanRobb/claude-plugins), so it
# reaches web sessions too rather than only machines that ran this script:
#
#   claude plugin marketplace add git@github.com:SeanRobb/claude-plugins.git
#   /plugin install delegation@seanrobb-plugins   # tier agents + working guidelines
#   /plugin install personal@seanrobb-plugins     # personal skills
#
# Clean up the symlinks the old layout left behind, so a machine that pulls
# this commit isn't left with a broken ~/.claude/CLAUDE.md pointing at a
# directory that no longer exists.
echo ""
echo "Claude Code:"
removed=0
for link in "$HOME/.claude/CLAUDE.md" "$HOME"/.claude/agents/*.md "$HOME"/.claude/docs/*.md; do
    if [ -L "$link" ] && case "$(readlink "$link")" in "$REPO_DIR/claude/"*) true ;; *) false ;; esac; then
        rm "$link"
        echo "  Removed stale link $link"
        removed=$((removed + 1))
    fi
done
if [ "$removed" -eq 0 ]; then
    echo "  No stale links (config now installs from the seanrobb-plugins marketplace)"
fi

echo ""
echo "=== Done! ==="
echo ""
echo "Restart your shell or run: source ~/.zshrc"
