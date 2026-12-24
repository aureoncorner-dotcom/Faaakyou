# NameLeech PULL - Frequency1109 - 2026-12-24
# Removes the OpenAI presence the sweep found on 1109:
#   5 AppX packages, the running process tree, .codex, AppData\Local\OpenAI,
#   package-data leftovers, and HKLM/HKCU Software\OpenAI.
# .codex and Local\OpenAI are first copied to a neutral-named custody folder
# on the Desktop, then the originals are deleted. Installers in Downloads
# are REPORTED, not deleted (they sit in Drew's archive territory).
# Run ELEVATED (admin) in Windows PowerShell 5.1:
#   powershell -ExecutionPolicy Bypass -File "$env:USERPROFILE\Downloads\NameLeech_Pull_1109_2026-12-24.ps1"

$ErrorActionPreference = 'Continue'
$stamp   = Get-Date -Format 'yyyyMMdd_HHmmss'
$host_   = $env:COMPUTERNAME
$desktop = [Environment]::GetFolderPath('Desktop')
$log     = Join-Path $desktop ("NameLeech_PULL_{0}_{1}.txt" -f $host_, $stamp)
$custody = Join-Path $desktop ("NameLeech_Custody_{0}" -f $stamp)

function Say($m) { $m | Tee-Object -FilePath $log -Append }

Say "== NAMELEECH PULL - $host_ - $stamp =="
New-Item -ItemType Directory -Path $custody -Force | Out-Null
Say "Custody folder: $custody"

# 1. Stop the process tree (path-matched to the OpenAI packages only)
Say "`n-- stopping processes --"
Get-Process | ForEach-Object {
  try {
    if ($_.Path -and ($_.Path -like '*\WindowsApps\OpenAI.*' -or $_.Path -like '*\Local\OpenAI\*')) {
      Say ("stop {0} PID {1}" -f $_.ProcessName, $_.Id)
      Stop-Process -Id $_.Id -Force -ErrorAction SilentlyContinue
    }
  } catch {}
}
Start-Sleep -Seconds 3

# 2. Back up then delete the two home folders
Say "`n-- folders --"
foreach ($p in @("$env:USERPROFILE\.codex", "$env:LOCALAPPDATA\OpenAI")) {
  if (Test-Path -LiteralPath $p) {
    $leaf = Split-Path $p -Leaf
    robocopy $p (Join-Path $custody $leaf) /E /R:1 /W:1 /NFL /NDL /NJH /NJS | Out-Null
    Remove-Item -LiteralPath $p -Recurse -Force -ErrorAction SilentlyContinue
    Say ("{0} : backed up, original exists now: {1}" -f $p, (Test-Path -LiteralPath $p))
  } else {
    Say ("{0} : not present" -f $p)
  }
}

# 3. Remove AppX packages (installed + provisioned)
Say "`n-- appx packages --"
Get-AppxPackage -AllUsers | Where-Object { $_.Name -like 'OpenAI.*' } | ForEach-Object {
  Say ("remove installed {0}" -f $_.PackageFullName)
  Remove-AppxPackage -Package $_.PackageFullName -AllUsers -ErrorAction SilentlyContinue
}
Get-AppxProvisionedPackage -Online | Where-Object { $_.DisplayName -like 'OpenAI.*' } | ForEach-Object {
  Say ("remove provisioned {0}" -f $_.DisplayName)
  Remove-AppxProvisionedPackage -Online -PackageName $_.PackageName -ErrorAction SilentlyContinue | Out-Null
}

# 4. Package-data leftovers under Packages\
Get-ChildItem "$env:LOCALAPPDATA\Packages" -Directory -ErrorAction SilentlyContinue |
  Where-Object { $_.Name -like 'OpenAI.*' } | ForEach-Object {
    Say ("remove package data {0}" -f $_.FullName)
    Remove-Item -LiteralPath $_.FullName -Recurse -Force -ErrorAction SilentlyContinue
  }

# 5. Registry keys
Say "`n-- registry --"
foreach ($k in @('HKLM:\Software\OpenAI', 'HKCU:\Software\OpenAI')) {
  if (Test-Path $k) { Remove-Item $k -Recurse -Force -ErrorAction SilentlyContinue; Say ("{0} removed, exists now: {1}" -f $k, (Test-Path $k)) }
  else { Say ("{0} : not present" -f $k) }
}

# 6. Report-only: installers in Downloads
Say "`n-- installers in Downloads (reported, NOT deleted) --"
Get-ChildItem "$env:USERPROFILE\Downloads" -File -ErrorAction SilentlyContinue |
  Where-Object { $_.Name -match 'ChatGPT|OpenAI|Codex' } | ForEach-Object { Say $_.FullName }

# 7. Verify
Say "`n-- VERIFY --"
$pkgs = @(Get-AppxPackage -AllUsers | Where-Object { $_.Name -like 'OpenAI.*' })
Say ("AppX packages remaining: {0}" -f $pkgs.Count)
$procs = @(Get-Process | Where-Object { try { $_.Path -and $_.Path -like '*\WindowsApps\OpenAI.*' } catch { $false } })
Say ("OpenAI processes running: {0}" -f $procs.Count)
Say (".codex exists: {0}" -f (Test-Path -LiteralPath "$env:USERPROFILE\.codex"))
Say ("Local\OpenAI exists: {0}" -f (Test-Path -LiteralPath "$env:LOCALAPPDATA\OpenAI"))
Say ("HKLM\Software\OpenAI exists: {0}" -f (Test-Path 'HKLM:\Software\OpenAI'))
Say "`n== PULL END == Log: $log"
Write-Host "`nDone. Pull log written to: $log"
