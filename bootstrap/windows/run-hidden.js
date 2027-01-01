// Runs vault-backup.ps1 with no window and passes its exit code to Task Scheduler.
// "conhost --headless" also hides the window, but always reports success.
// Usage: wscript //B //E:JScript run-hidden.js <script.ps1> <vault folder>
var command = 'powershell.exe -NoProfile -NonInteractive -ExecutionPolicy Bypass' +
  ' -File "' + WScript.Arguments(0) + '" -VaultDir "' + WScript.Arguments(1) + '"';
WScript.Quit(new ActiveXObject('WScript.Shell').Run(command, 0, true));
