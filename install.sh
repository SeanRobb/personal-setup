#!/bin/bash
# install.sh - Set up symlinks for dotfiles and Claude Code config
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
echo ""
echo "Claude Code:"
mkdir -p "$HOME/.claude"

# Global instructions
link_file "$REPO_DIR/claude/CLAUDE.md" "$HOME/.claude/CLAUDE.md"

# Role agents (model-tier hierarchy — see claude/CLAUDE.md section 1).
# Linked per-file, not as a directory: ~/.claude/agents also holds agents
# installed by other tools, and a directory symlink would shadow them.
mkdir -p "$HOME/.claude/agents"
for agent in "$REPO_DIR"/claude/agents/*.md; do
    [ -e "$agent" ] || continue
    link_file "$agent" "$HOME/.claude/agents/$(basename "$agent")"
done

# Skills and agents live in the seanrobb-plugins marketplace (SeanRobb/claude-plugins).
# Install with: claude plugin marketplace add git@github.com:SeanRobb/claude-plugins.git
#               /plugin install personal@seanrobb-plugins

echo ""
echo "=== Done! ==="
echo ""
echo "Restart your shell or run: source ~/.zshrc"
