<#
.SYNOPSIS
  Commit the Obsidian vault and push it to GitHub.

.DESCRIPTION
  Runs every 30 minutes from Task Scheduler (see install-vault-backup.ps1).
  Obsidian Sync keeps every machine's vault current; only this machine commits
  to git.

  If GitHub has commits this clone lacks, the script stops instead of guessing.
  Run it once with -Attach to adopt GitHub's history. Attach moves the branch to
  GitHub's latest commit and takes GitHub's .gitignore, which Obsidian Sync does
  not carry between machines. It changes no notes, commits nothing and pushes
  nothing: the next normal run commits whatever differs, so check -DryRun first.

.PARAMETER DryRun
  Show what would be committed. Commits nothing and pushes nothing.

.EXAMPLE
  .\vault-backup.ps1 -Attach
.EXAMPLE
  .\vault-backup.ps1 -DryRun
#>
[CmdletBinding()]
param(
  [string]$VaultDir = 'C:\Vaults\Command',
  [string]$LogFile = (Join-Path $HOME '.vault-backup/vault-backup.log'),
  [switch]$Attach,
  [switch]$DryRun
)

$ErrorActionPreference = 'Stop'

# Fail instead of waiting for a sign-in prompt nobody will see.
$env:GIT_TERMINAL_PROMPT = '0'
$env:GCM_INTERACTIVE = 'never'

function Write-Log([string]$Message) {
  $line = '{0:yyyy-MM-dd HH:mm:ss}  {1}' -f (Get-Date), $Message
  Write-Host $line
  Add-Content -LiteralPath $LogFile -Value $line -Encoding UTF8
}

# Runs git in the vault and returns its output; throws if git fails.
# autocrlf=false commits the exact bytes Obsidian Sync wrote, as Linux did.
# protectNTFS=false lets git read history holding names Windows forbids, such as
# "Metrics?.md". Such a file can't exist here, so the next backup records it as
# deleted: rename it on Linux or macOS first.
function Invoke-Git {
  $ErrorActionPreference = 'Continue'  # PowerShell 5.1 treats git's stderr as an error
  $out = & git -C $VaultDir -c core.autocrlf=false -c core.longpaths=true -c core.protectNTFS=false -c commit.gpgsign=false @args 2>&1 |
    ForEach-Object { if ($_ -is [Management.Automation.ErrorRecord]) { $_.Exception.Message } else { $_ } }
  if ($LASTEXITCODE -ne 0) {
    throw "git $($args -join ' ') failed ($LASTEXITCODE): $((@($out) -ne '') -join ' | ')"
  }
  $out
}

New-Item -ItemType Directory -Force -Path (Split-Path $LogFile) | Out-Null
if ((Test-Path -LiteralPath $LogFile) -and (Get-Item -LiteralPath $LogFile).Length -gt 1MB) {
  Move-Item -LiteralPath $LogFile -Destination "$LogFile.old" -Force
}

try {
  if (-not (Get-Command git -ErrorAction SilentlyContinue)) { throw 'git is not on PATH.' }
  if (-not (Test-Path -LiteralPath (Join-Path $VaultDir '.git'))) { throw "$VaultDir is not a git repository." }

  $branch = Invoke-Git symbolic-ref --short HEAD
  foreach ($state in 'MERGE_HEAD', 'rebase-merge', 'rebase-apply', 'CHERRY_PICK_HEAD') {
    if (Test-Path -LiteralPath (Join-Path $VaultDir ".git/$state")) { throw "A merge or rebase is in progress ($state)." }
  }

  Invoke-Git fetch --quiet | Out-Null
  $upstream = Invoke-Git rev-parse --abbrev-ref '@{u}'
  $ahead, $behind = (Invoke-Git rev-list --left-right --count "HEAD...$upstream") -split '\s+' | ForEach-Object { [int]$_ }

  if ($DryRun) {
    # Stage into a throwaway index so the real one is untouched.
    $env:GIT_INDEX_FILE = Join-Path ([IO.Path]::GetTempPath()) "vault-backup-$PID.index"
    try {
      Invoke-Git read-tree $upstream | Out-Null
      Invoke-Git add -A | Out-Null
      $changes = @(Invoke-Git diff --cached --no-renames --name-status $upstream)
    } finally {
      Remove-Item -LiteralPath $env:GIT_INDEX_FILE -ErrorAction SilentlyContinue
      Remove-Item Env:GIT_INDEX_FILE
    }
    $added = @($changes -match '^A').Count
    $modified = @($changes -match '^[MT]').Count
    $deleted = @($changes -match '^D').Count
    Write-Host "Branch ${branch}: $ahead local commit(s) not on GitHub, $behind GitHub commit(s) not here."
    Write-Host "Vault compared with ${upstream}: $added added, $modified modified, $deleted deleted."
    $changes | ForEach-Object { Write-Host "  $_" }
    exit 0
  }

  if ($behind -gt 0) {
    if (-not $Attach) {
      throw "GitHub has $behind commit(s) this clone lacks, so another machine may still be backing up. Turn that off, then run vault-backup.ps1 -Attach."
    }
    if ($ahead -gt 0) {
      $keep = 'before-attach-{0:yyyyMMdd-HHmmss}' -f (Get-Date)
      Invoke-Git branch $keep | Out-Null
      Write-Log "Kept $ahead local commit(s) on branch $keep."
    }
    Invoke-Git reset --mixed --quiet $upstream | Out-Null  # moves the branch and index, not the files
    if (Invoke-Git ls-tree --name-only $upstream .gitignore) {
      Invoke-Git checkout $upstream -- .gitignore | Out-Null
    }
    Write-Log "Attached to $upstream ($behind commit(s) adopted). Nothing committed yet."
  } elseif ($Attach) {
    Write-Log 'Already attached.'
  }
  if ($Attach) { exit 0 }

  Invoke-Git add -A | Out-Null
  $staged = @(Invoke-Git diff --cached --no-renames --name-only)
  if ($staged.Count -gt 0) {
    Invoke-Git commit --quiet -m ('vault backup: {0:yyyy-MM-dd HH:mm}' -f (Get-Date)) | Out-Null
  }

  # Also covers commits left over from a push that failed earlier.
  $unpushed = [int](Invoke-Git rev-list --count "$upstream..HEAD")
  if ($unpushed -gt 0) {
    Invoke-Git push --quiet | Out-Null
    Write-Log "Pushed $unpushed commit(s), $($staged.Count) file(s) changed in this run."
  } else {
    Write-Log 'No changes.'
  }
  exit 0
} catch {
  Write-Log "FAILED: $($_.Exception.Message)"
  exit 1
}
