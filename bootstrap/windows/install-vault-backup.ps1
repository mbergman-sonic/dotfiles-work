<#
.SYNOPSIS
  Install (or remove) the scheduled Obsidian vault backup on Windows.

.DESCRIPTION
  Copies the backup script to %USERPROFILE%\.vault-backup and registers a task
  that runs it every 30 minutes while you are signed in. A run missed because
  the PC was off or asleep happens at the next chance. Safe to re-run.
  Needs no administrator rights.

  Install this on one machine only.

.EXAMPLE
  .\install-vault-backup.ps1 -VaultDir C:\Vaults\Command
.EXAMPLE
  .\install-vault-backup.ps1 -Uninstall
#>
[CmdletBinding()]
param(
  [string]$VaultDir = 'C:\Vaults\Command',
  [string]$TaskName = 'Obsidian vault backup',
  [switch]$Uninstall
)

$ErrorActionPreference = 'Stop'

if ($Uninstall) {
  Unregister-ScheduledTask -TaskName $TaskName -Confirm:$false
  Write-Host "Removed the scheduled task '$TaskName'."
  return
}

if (-not (Test-Path -LiteralPath (Join-Path $VaultDir '.git'))) { throw "$VaultDir is not a git repository." }
$VaultDir = (Resolve-Path -LiteralPath $VaultDir).ProviderPath.TrimEnd('\')

# Not under AppData: what a packaged app (such as Claude) writes there can be hidden
# from Task Scheduler.
$installDir = Join-Path $HOME '.vault-backup'
$script = Join-Path $installDir 'vault-backup.ps1'
New-Item -ItemType Directory -Force -Path $installDir | Out-Null
$launcher = Join-Path $installDir 'run-hidden.js'
Copy-Item -LiteralPath (Join-Path $PSScriptRoot 'vault-backup.ps1') -Destination $script -Force
Copy-Item -LiteralPath (Join-Path $PSScriptRoot 'run-hidden.js') -Destination $launcher -Force

$action = New-ScheduledTaskAction -Execute "$env:SystemRoot\System32\wscript.exe" -Argument (
  '//B //Nologo //E:JScript "{0}" "{1}" "{2}"' -f $launcher, $script, $VaultDir)
$trigger = New-ScheduledTaskTrigger -Once -At (Get-Date).Date -RepetitionInterval (New-TimeSpan -Minutes 30)
# Interactive logon lets git use the GitHub sign-in stored for your account.
$principal = New-ScheduledTaskPrincipal -UserId "$env:USERDOMAIN\$env:USERNAME" -LogonType Interactive -RunLevel Limited
$settings = New-ScheduledTaskSettingsSet -StartWhenAvailable -MultipleInstances IgnoreNew `
  -AllowStartIfOnBatteries -DontStopIfGoingOnBatteries -ExecutionTimeLimit (New-TimeSpan -Minutes 10)

Register-ScheduledTask -TaskName $TaskName -Action $action -Trigger $trigger -Principal $principal -Settings $settings `
  -Description 'Commits the Obsidian vault and pushes it to GitHub every 30 minutes.' -Force | Out-Null

Write-Host "Installed '$TaskName': every 30 minutes for $VaultDir."
Write-Host "Log: $(Join-Path $installDir 'vault-backup.log')"
