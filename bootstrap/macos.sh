#!/usr/bin/env bash
# Bootstrap for macOS (Apple silicon)
# Safe to re-run: skips anything already installed.
# Must stay compatible with the bash 3.2 that ships with macOS.
set -euo pipefail

if [[ "$(uname -s)" != "Darwin" ]]; then
  echo "This script is for macOS." >&2
  exit 1
fi

BOOTSTRAP_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

# ---- Homebrew ----
if [[ ! -x /opt/homebrew/bin/brew ]]; then
  /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
fi
eval "$(/opt/homebrew/bin/brew shellenv bash)"

# ---- Packages ----
brew bundle install --file="$BOOTSTRAP_DIR/Brewfile" --no-upgrade

# ---- Ghostty config ----
GHOSTTY_DIR="$HOME/Library/Application Support/com.mitchellh.ghostty"
GHOSTTY_CONFIG="$GHOSTTY_DIR/config.ghostty"
mkdir -p "$GHOSTTY_DIR"
if [[ -e "$GHOSTTY_CONFIG" && ! -L "$GHOSTTY_CONFIG" ]]; then
  BACKUP="$GHOSTTY_CONFIG.backup-$(date +%Y%m%d%H%M%S)"
  mv "$GHOSTTY_CONFIG" "$BACKUP"
  echo "Existing Ghostty config moved to $BACKUP"
fi
ln -sfn "$BOOTSTRAP_DIR/macos/ghostty.config" "$GHOSTTY_CONFIG"

# ---- Neovim: LazyVim with Omarchy's look ----
# Only when there is no Neovim config yet. Built aside, then moved into place,
# so an interrupted run never leaves half a config behind.
NVIM_DIR="${XDG_CONFIG_HOME:-$HOME/.config}/nvim"
if [[ ! -e "$NVIM_DIR" ]]; then
  NVIM_NEW="$(mktemp -d)/nvim"
  git clone --depth 1 https://github.com/LazyVim/starter "$NVIM_NEW"
  rm -rf "$NVIM_NEW/.git"
  cp "$BOOTSTRAP_DIR/macos/nvim-omarchy.lua" "$NVIM_NEW/lua/plugins/omarchy.lua"
  mkdir -p "$(dirname "$NVIM_DIR")"
  mv "$NVIM_NEW" "$NVIM_DIR"
fi

# ---- Zinit (required by .zshrc) ----
ZINIT_HOME="${XDG_DATA_HOME:-$HOME/.local/share}/zinit/zinit.git"
if [[ ! -d "$ZINIT_HOME" ]]; then
  mkdir -p "$(dirname "$ZINIT_HOME")"
  git clone --depth 1 https://github.com/zdharma-continuum/zinit.git "$ZINIT_HOME"
fi

# ---- Claude hub ----
# Private repo, so this needs `gh auth login` first. Never stops the bootstrap.
PROJECTS_DIR="$HOME/projects"
HUB_DIR="$PROJECTS_DIR/github.com/mbergmanpga/claude-hub"
HUB_READY=true
if [[ ! -d "$HUB_DIR/.git" ]]; then
  mkdir -p "$(dirname "$HUB_DIR")"
  GIT_TERMINAL_PROMPT=0 git clone https://github.com/mbergmanpga/claude-hub.git "$HUB_DIR" || HUB_READY=false
fi
if $HUB_READY && [[ ! -f "${CLAUDE_CONFIG_DIR:-$HOME/.claude}/hub.local" ]]; then
  bash "$HUB_DIR/claude/skills/project-sync/scripts/hub.sh" setup "$HUB_DIR" "$PROJECTS_DIR" || HUB_READY=false
fi

# .zshrc runs `compinit -C`, which never notices new completions by itself.
rm -f "$HOME"/.zcompdump*

echo
echo "✅ macOS bootstrap complete."
echo "Next: open AeroSpace and Raycast once and grant the permissions they ask for,"
echo "then open Ghostty. The first zsh start downloads the Zinit plugins."
if ! $HUB_READY; then
  echo
  echo "⚠️  claude-hub was not set up. Run 'gh auth login', then run this script again."
fi
