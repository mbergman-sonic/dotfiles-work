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

# ---- Obsidian (Omarchy preinstalls it; --needed skips if present) ----
sudo pacman -S --needed --noconfirm obsidian

# ---- Vault git backup (off by default) ----
# Obsidian Sync keeps every machine's vault current; only one machine commits to git.
# That is now the Windows side of the PC: see bootstrap/windows/install-vault-backup.ps1.
# To move the job back here, uninstall it there, then run:
#   VAULT_BACKUP_HOST=<hostname> ./arch.sh
VAULT_BACKUP_HOST="${VAULT_BACKUP_HOST:-}"
VAULT_DIR="${VAULT_DIR:-$HOME/Vaults/Command}"
systemctl --user daemon-reload
if [[ "$(uname -n)" == "$VAULT_BACKUP_HOST" ]]; then
  if [[ -d "$VAULT_DIR/.git" ]]; then
    systemctl --user enable --now vault-backup.timer
  else
    echo
    echo "Vault backup: once Obsidian Sync has finished downloading to $VAULT_DIR, run:"
    echo "  gh auth status || gh auth login; gh auth setup-git"
    echo "  vault-attach"
  fi
else
  systemctl --user disable --now vault-backup.timer 2>/dev/null || true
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
