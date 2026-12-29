param([string]$First, [string]$Update, [int]$Expected)
$ErrorActionPreference = 'Stop'

function Show-State($label) {
  Write-Host "`n===== $label ====="
  $script:entries = @(Get-ChildItem 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Uninstall' -ErrorAction SilentlyContinue |
    Get-ItemProperty | Where-Object { $_.MainBinaryName -eq 'tauri-14175-repro.exe' })
  $script:dirs = @('AppA', 'AppB' | ForEach-Object { Join-Path $env:LOCALAPPDATA $_ } |
    Where-Object { Test-Path (Join-Path $_ 'tauri-14175-repro.exe') })
  $links = @([Environment]::GetFolderPath('Programs'), [Environment]::GetFolderPath('Desktop') |
    ForEach-Object { Get-ChildItem $_ -Recurse -Filter 'App*.lnk' -ErrorAction SilentlyContinue })
  $shell = New-Object -ComObject WScript.Shell
  Write-Host 'Uninstall entries:'
  $entries | ForEach-Object { Write-Host "  $($_.PSChildName)  version=$($_.DisplayVersion)  location=$($_.InstallLocation)" }
  Write-Host 'Install directories:'
  $dirs | ForEach-Object { Write-Host "  $_" }
  Write-Host 'Shortcuts:'
  $links | ForEach-Object { Write-Host "  $($_.FullName) -> $($shell.CreateShortcut($_.FullName).TargetPath)" }
}

function Install($exe, $installerArgs) {
  Write-Host "`n> $(Split-Path $exe -Leaf) $installerArgs"
  $p = Start-Process $exe -ArgumentList $installerArgs -Wait -PassThru
  Write-Host "exit code $($p.ExitCode)"
  if ($p.ExitCode -ne 0) { throw 'installer failed' }
}

Install (Resolve-Path $First) @('/S')
Show-State 'after first install'
if ($entries.Count -ne 1 -or $dirs.Count -ne 1) { throw 'first install did not register exactly one app' }

# the updater plugin runs the new installer with /UPDATE
Install (Resolve-Path $Update) @('/S', '/UPDATE')
Show-State 'after update'

Write-Host "`nRESULT: $($entries.Count) uninstall entries, $($dirs.Count) install directories (expected $Expected)"
if ($entries.Count -ne $Expected -or $dirs.Count -ne $Expected) { throw 'unexpected result' }
