#!/usr/bin/env bash
# Bootstrap for Arch Linux / Omarchy
# Safe to re-run: skips anything already installed.
set -euo pipefail

if ! command -v pacman >/dev/null; then
  echo "This script is for Arch-based systems (pacman not found)." >&2
  exit 1
fi

# ---- Core packages (work baseline) ----
# Arch names differ from Ubuntu: fd (not fd-find), bat (not batcat),
# openbsd-netcat (not netcat-openbsd). eza is always available.
sudo pacman -S --needed --noconfirm \
  zsh git curl wget \
  fzf fd ripgrep \
  bat eza \
  openbsd-netcat \
  starship

# ---- GitHub CLI ----
# Omarchy may already provide gh via mise; only install if missing.
if ! command -v gh >/dev/null; then
  sudo pacman -S --needed --noconfirm github-cli
fi

# ---- Zinit (required by .zshrc) ----
ZINIT_HOME="${XDG_DATA_HOME:-$HOME/.local/share}/zinit/zinit.git"
if [[ ! -d "$ZINIT_HOME" ]]; then
  mkdir -p "$(dirname "$ZINIT_HOME")"
  git clone --depth 1 https://github.com/zdharma-continuum/zinit.git "$ZINIT_HOME"
fi

# ---- Default shell ----
ZSH_PATH="$(command -v zsh)"
if [[ "${SHELL:-}" != "$ZSH_PATH" ]]; then
  echo
  echo "To make zsh your default shell, run:"
  echo "  chsh -s $ZSH_PATH"
  echo "then log out and back in."
fi

echo
echo "✅ Arch bootstrap complete."
