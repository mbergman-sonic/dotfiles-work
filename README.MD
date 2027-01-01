# Quick Start — Work Dotfiles (WSL2 · Ubuntu)

This quick start provides the **fastest supported path** to set up the work dotfiles environment on **Ubuntu 20.04 or 24.04 running under WSL2**.

> **On Arch / Omarchy?** See [Arch Linux / Omarchy](#arch-linux--omarchy) at the end.

---

## 1. Prerequisites

- Windows running **WSL2**
- Ubuntu **20.04 LTS** or **24.04 LTS**
- Internet access

Install minimal required packages:

```bash
sudo apt update
sudo apt install -y git curl ca-certificates
```

---

## 2. Clone the Dotfiles Repository (Bare Repo)

Clone the repository using **HTTPS**:

```bash
git clone --bare https://github.com/<ORG>/dotfiles.git ~/.dotfiles
```

Create the helper alias:

```bash
alias dot='git --git-dir=$HOME/.dotfiles --work-tree=$HOME'
```

Check out the tracked files into your home directory:

```bash
dot checkout
```

Hide untracked home files from git status:

```bash
dot config --local status.showUntrackedFiles no
```

---

## 3. Run the Bootstrap Script

Install all required tools and handle Ubuntu-version differences automatically:

```bash
./bootstrap/ubuntu.sh
```

This script is the **only supported method** for installing dependencies.

---

## 4. Set Zsh as the Default Shell

```bash
chsh -s $(which zsh)
```

Close **all** WSL terminal windows and reopen Ubuntu.

---

## 5. Authenticate to GitHub (HTTPS)

GitHub access is handled via the GitHub CLI (`gh`).

```bash
gh auth login
```

Choose:
- GitHub.com
- HTTPS
- Browser-based authentication

Verify authentication:

```bash
gh auth status
```

---

## 6. Install Nerd Font (Windows Host)

This environment requires Nerd Font support for prompt icons.

### Required Font

- **JetBrainsMono Nerd Font**

### Install on Windows

1. Download from:
   https://github.com/ryanoasis/nerd-fonts/releases
2. Extract `JetBrainsMono.zip`
3. Select all `.ttf` files
4. Right-click → **Install for all users**

### Configure Windows Terminal

In **Windows Terminal → Settings → Ubuntu profile**:

- Font face: `JetBrainsMono Nerd Font`
- Font size: 11–13 (recommended)
- Disable “Automatically detect paths”
- Starting directory:

```
\\wsl$\Ubuntu-20.04\home\<username>
```

---

## 7. (Optional) Generate SSH Key

SSH keys are required for server and internal system access (not for GitHub).

```bash
ssh-keygen -t ed25519 -C "work-wsl"
eval "$(ssh-agent -s)"
ssh-add ~/.ssh/id_ed25519
```

---

## Done ✅

You should now have:

- Zsh as your default shell
- Starship prompt with icons
- GitHub access via HTTPS
- A completed, standardized work environment

If anything appears missing, re-run:

```bash
./bootstrap/ubuntu.sh
```

---

## Windows: Obsidian vault backup

Obsidian Sync keeps the vault current on every machine. One machine also commits
it to GitHub every 30 minutes, and that is the PC's Windows side. The vault must
already be a git repository with a GitHub remote.

In PowerShell, from a clone of this repo:

```powershell
cd bootstrap\windows
powershell -ExecutionPolicy Bypass -File .\vault-backup.ps1 -Attach
powershell -ExecutionPolicy Bypass -File .\vault-backup.ps1 -DryRun
powershell -ExecutionPolicy Bypass -File .\install-vault-backup.ps1
```

`-Attach` is needed once, to pick up the commits another machine pushed. It takes
GitHub's `.gitignore` but changes no notes and pushes nothing. `-DryRun` lists what
the next backup would commit: check it before installing. Unexpected deletions or
changes usually mean Obsidian Sync hasn't finished, or a file name isn't allowed
on Windows (`* ? : " < > |`).
All three default to `C:\Vaults\Command`; pass `-VaultDir` for another path.

Runs are logged to `%USERPROFILE%\.vault-backup\vault-backup.log`. To stop the
backup, run `install-vault-backup.ps1 -Uninstall`.

On Omarchy, `arch.sh` turns the old systemd timer off. To do only that:

```bash
systemctl --user disable --now vault-backup.timer
```

---

## Arch Linux / Omarchy

The same dotfiles work on Arch-based systems. `.zshrc` detects WSL vs. native Linux
and picks the right aliases (`bat`/`batcat`, `xdg-open`/`explorer.exe`, `wl-copy`/`clip.exe`).

### 1. Clone and check out

```bash
git clone --bare git@github.com:mbergmanpga/dotfiles.git ~/.dotfiles
alias dot='git --git-dir=$HOME/.dotfiles --work-tree=$HOME'

# Omarchy ships its own starship config; back it up so checkout doesn't abort
mv ~/.config/starship.toml ~/.config/starship.toml.omarchy

dot checkout
dot config --local status.showUntrackedFiles no
```

### 2. Run the bootstrap script

```bash
~/bootstrap/arch.sh
```

Installs `zsh`, the CLI baseline via `pacman --needed`, and Zinit. Safe to re-run.

### 3. Set Zsh as the default shell

```bash
chsh -s /usr/bin/zsh
```

Log out and back in. The first zsh start downloads the Zinit plugins.

### 4. Git identity per machine (optional)

`~/.gitconfig` uses the work identity and then loads `~/.gitconfig.local` if it
exists. On a personal machine, keep your personal identity by default and use
the work identity only under `~/Work`:

```ini
# ~/.gitconfig.local
[user]
	name = Michael Bergman
	email = mbergmanpga@gmail.com
[includeIf "gitdir:~/Work/"]
	path = ~/.gitconfig-work
```

```ini
# ~/.gitconfig-work
[user]
	name = Mike Bergman
	email = michael.bergman@sonicautomotive.com
```

### 5. Authenticate to GitHub

```bash
gh auth login
```

Fonts are handled by Omarchy (JetBrainsMono Nerd Font is the default).
