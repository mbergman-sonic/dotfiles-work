# Quick Start — Work Dotfiles (WSL2 · Ubuntu)

This quick start provides the **fastest supported path** to set up the work dotfiles environment on **Ubuntu 20.04 or 24.04 running under WSL2**.

> **On Arch / Omarchy?** See [Arch Linux / Omarchy](#arch-linux--omarchy) at the end.
>
> **On a Mac?** See [macOS](#macos) at the end.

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

---

## macOS

For Apple silicon Macs on macOS 15 or later. The shell, prompt, aliases and Git
setup are the same files Omarchy uses. AeroSpace and Raycast stand in for Hyprland and Walker.

### 1. Install the Command Line Tools and Homebrew

```bash
xcode-select --install
```

Wait for that to finish, then:

```bash
/bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
eval "$(/opt/homebrew/bin/brew shellenv zsh)"
```

Install full Xcode from the App Store only if you build iOS or macOS apps.

### 2. Sign in to GitHub

```bash
brew install gh
gh auth login
```

Choose GitHub.com, HTTPS, and browser-based authentication.

### 3. Clone and check out

The sign-in can create a `~/.gitconfig`, which would make the checkout stop. The
second line moves it aside. The tracked `.gitconfig` already uses `gh` for GitHub credentials.

```bash
git clone --bare --branch omarchy https://github.com/mbergmanpga/dotfiles.git ~/.dotfiles
[ -f ~/.gitconfig ] && mv ~/.gitconfig ~/.gitconfig.before-dotfiles
alias dot='git --git-dir=$HOME/.dotfiles --work-tree=$HOME'
dot checkout
```

If `dot checkout` lists other files that would be overwritten, move them aside and run it again. Then:

```bash
dot config --local status.showUntrackedFiles no
dot config --local remote.origin.fetch '+refs/heads/*:refs/remotes/origin/*'
dot fetch
dot branch --set-upstream-to=origin/omarchy omarchy
```

### 4. Run the bootstrap script

```bash
~/bootstrap/macos.sh
```

Installs everything in `bootstrap/Brewfile`, the Ghostty config and Zinit, and clones
the private `claude-hub` repo into `~/projects`. If there is no Neovim config yet, it also
sets up LazyVim with Tokyo Night. Safe to re-run. Zsh is already the default shell.

### 5. Grant permissions

- Open **AeroSpace** and allow it under System Settings → Privacy & Security → Accessibility.
- Open **Raycast** and keep its default hotkey, Option+Space.

### 6. Install languages and Terraform

Open Ghostty and run:

```bash
mise use -g node@lts go@latest python@latest uv@latest terraform@latest
```

To pin a version for one project, run the same command without `-g` in its folder, for example `mise use terraform@1`.

### 7. Sign in to AWS

If you sign in to the AWS console with a user name and password or through a federated login:

```bash
aws login
```

If your organization uses IAM Identity Center (SSO), run this instead and follow the prompts:

```bash
aws configure sso
```

### 8. Load Claude settings and projects

Do this before you start Claude Code for the first time. The first command only previews;
if the list looks right, run the second.

```bash
bash ~/projects/github.com/mbergmanpga/claude-hub/claude/skills/project-sync/scripts/hub.sh settings
bash ~/projects/github.com/mbergmanpga/claude-hub/claude/skills/project-sync/scripts/hub.sh settings --apply
```

Then start `claude`, sign in, and type `/project-sync start`.

### Hotkeys

Omarchy's defaults with **Option** in place of **Super**. The file is
`~/.config/aerospace/aerospace.toml`; Option+Shift+R reloads it.

| Keys | Action |
|---|---|
| Option+Space | Launcher (Raycast) |
| Option+Enter | Terminal |
| Option+Shift+Enter / F / O | Browser / Finder / Obsidian |
| Option+W | Close window |
| Option+T / J / F | Float / flip split / fullscreen |
| Option+Arrows | Focus |
| Option+Shift+Arrows | Swap windows |
| Option+1–5 | Go to workspace |
| Option+Shift+1–5 | Move window to workspace |
| Option+Tab | Next workspace |
| Option+- / = | Resize width (add Shift for height) |

Option+Arrow no longer jumps by word in text fields.

### Not carried over from Omarchy

- Waybar: use the macOS menu bar, where AeroSpace shows the current workspace.
- Theme switching: Ghostty is fixed to Tokyo Night in `bootstrap/macos/ghostty.config`.
- Window groups, the scratchpad and the Omarchy menu.
- The vault backup timer: only the Omarchy desktop commits the Obsidian vault.
