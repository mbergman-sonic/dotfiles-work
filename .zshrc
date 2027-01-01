# =========================
# Work Zsh Configuration
# WSL2 · Ubuntu 24.04 & 20.04 · Arch / Omarchy · macOS
# =========================

# ---- Environment detection ----
IS_WSL=false
[[ -r /proc/version ]] && grep -qi microsoft /proc/version && IS_WSL=true
IS_MAC=false
[[ "$OSTYPE" == darwin* ]] && IS_MAC=true

# ---- Homebrew (macOS) ----
# Must run before compinit and tool activation: it sets PATH and FPATH.
if $IS_MAC; then
  [[ -x /opt/homebrew/bin/brew ]] && eval "$(/opt/homebrew/bin/brew shellenv zsh)"
  export PATH="$HOME/.local/bin:$PATH"
fi

# ---- History ----
HISTFILE="$HOME/.zsh_history"
HISTSIZE=10000
SAVEHIST=10000
setopt HIST_IGNORE_ALL_DUPS
setopt INC_APPEND_HISTORY
setopt SHARE_HISTORY

# ---- Behavior ----
setopt AUTO_CD
setopt CORRECT
setopt NO_BEEP

# ---- Performance ----
autoload -Uz compinit
compinit -C

# ---- SSH Agent ----
# Skip if an agent socket is already provided (desktop session, 1Password, etc.)
if [[ -z "$SSH_AUTH_SOCK" || ! -S "$SSH_AUTH_SOCK" ]]; then
  if ! pgrep -u "$USER" ssh-agent >/dev/null 2>&1; then
    eval "$(ssh-agent -s)" >/dev/null
    ssh-add ~/.ssh/id_ed25519 >/dev/null 2>&1
  fi
fi

# ---- WSL PATH cleanup ----
if [[ "$PATH" == *"/mnt/c/"* ]]; then
  export PATH=$(echo "$PATH" | tr ':' '\n' | grep -v '^/mnt/c/' | paste -sd:)
fi

# ---- Tool activation (if installed) ----
command -v mise   >/dev/null 2>&1 && eval "$(mise activate zsh)"
command -v zoxide >/dev/null 2>&1 && eval "$(zoxide init zsh)"

# ---- Zinit ----
ZINIT_HOME="${XDG_DATA_HOME:-$HOME/.local/share}/zinit/zinit.git"
if [[ ! -f "$ZINIT_HOME/zinit.zsh" ]] && command -v git >/dev/null 2>&1; then
  echo "Installing Zinit..."
  mkdir -p "$(dirname "$ZINIT_HOME")"
  git clone --depth 1 https://github.com/zdharma-continuum/zinit.git "$ZINIT_HOME"
fi

if [[ -f "$ZINIT_HOME/zinit.zsh" ]]; then
  source "$ZINIT_HOME/zinit.zsh"

  zinit light zsh-users/zsh-autosuggestions
  zinit light zsh-users/zsh-completions
  zinit light zsh-users/zsh-syntax-highlighting
  zinit light junegunn/fzf

  # Zinit annexes
  zinit light zdharma-continuum/zinit-annex-as-monitor
  zinit light zdharma-continuum/zinit-annex-bin-gem-node
  zinit light zdharma-continuum/zinit-annex-patch-dl
  zinit light zdharma-continuum/zinit-annex-rust
else
  echo "⚠️  Zinit not installed. Run the bootstrap script for this OS."
fi

# ---- Prompt ----
command -v starship >/dev/null 2>&1 && eval "$(starship init zsh)"

# ---- Aliases (Work-safe) ----
if command -v eza >/dev/null 2>&1; then
  alias ls="eza --icons=auto"
  alias ll="eza -la --icons=auto"
else
  alias ls="ls --color=auto"
  alias ll="ls -lah --color=auto"
fi

# Ubuntu ships bat as "batcat"; Arch ships it as "bat"
if command -v batcat >/dev/null 2>&1; then
  alias cat="batcat"
  alias bat="batcat"
elif command -v bat >/dev/null 2>&1; then
  alias cat="bat"
fi

command -v rg >/dev/null 2>&1 && alias grep="rg"

alias gs="git status"
alias gl="git log --oneline --graph --decorate"

# Open / clipboard helpers
if $IS_WSL; then
  alias open="explorer.exe"
  alias clip="clip.exe"
elif $IS_MAC; then
  # `open` is built in
  alias clip="pbcopy"
else
  alias open="xdg-open"
  alias clip="wl-copy"
fi

# ---- Dotfiles helper ----
alias dot='git --git-dir=$HOME/.dotfiles --work-tree=$HOME'
