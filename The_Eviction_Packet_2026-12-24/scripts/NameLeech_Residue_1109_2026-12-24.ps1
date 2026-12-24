# NameLeech RESIDUE PULL - Frequency1109 - 2026-12-24
# Removes the inert name-husks the post-pull 1109 sweep (145927) found:
#   1. C:\ProgramData\OpenAI
#   2. ProgramData\Microsoft\Windows\WindowsApps\OpenAI.Codex_* staging folders (37)
#   3. Program Files\WindowsApps\Deleted\OpenAI.Codex_* holding-pen folders (6)
#   4. WER ReportArchive folders for OpenAI/ChatGPT (12, custody copy first)
#   5. Start Menu\Programs\OpenAI folder (profile)
#   6. Codex extension folder in Edge + chatgpt.com IndexedDB in Edge and
#      in Chrome Default / Profile 1 / Profile 2 (browsers closed first)
# NOT touched: Drew's evidence captures (Documents/Desktop trees), the
# SquirrelTemp Copilot SDK folders (an "openai" library name inside
# Microsoft's own SDK temp - not OpenAI's app), Recent .lnk pointers.
# Run ELEVATED (admin), PowerShell 5.1:
#   powershell -ExecutionPolicy Bypass -File "$env:USERPROFILE\Downloads\NameLeech_Residue_1109_2026-12-24.ps1"

$ErrorActionPreference = 'Continue'
$stamp   = Get-Date -Format 'yyyyMMdd_HHmmss'
$host_   = $env:COMPUTERNAME
$desktop = [Environment]::GetFolderPath('Desktop')
$log     = Join-Path $desktop ("NameLeech_RESIDUE_{0}_{1}.txt" -f $host_, $stamp)
$custody = Join-Path $desktop ("NameLeech_Custody_Residue_{0}" -f $stamp)

function Say($m) { $m | Tee-Object -FilePath $log -Append }

function Pull-Folder($path) {
  if (-not (Test-Path -LiteralPath $path)) { Say ("not present: {0}" -f $path); return }
  Remove-Item -LiteralPath $path -Recurse -Force -ErrorAction SilentlyContinue
  if (Test-Path -LiteralPath $path) {
    takeown /F "$path" /R /D Y | Out-Null
    icacls "$path" /grant Administrators:F /T /Q | Out-Null
    Remove-Item -LiteralPath $path -Recurse -Force -ErrorAction SilentlyContinue
  }
  Say ("{0} -> exists now: {1}" -f $path, (Test-Path -LiteralPath $path))
}

Say "== NAMELEECH RESIDUE PULL - $host_ - $stamp =="
New-Item -ItemType Directory -Path $custody -Force | Out-Null

Say "`n-- 1. ProgramData\OpenAI --"
Pull-Folder 'C:\ProgramData\OpenAI'

Say "`n-- 2. ProgramData AppX staging husks --"
Get-ChildItem 'C:\ProgramData\Microsoft\Windows\WindowsApps' -Directory -ErrorAction SilentlyContinue |
  Where-Object { $_.Name -like 'OpenAI.*' } | ForEach-Object { Pull-Folder $_.FullName }

Say "`n-- 3. WindowsApps\Deleted holding pen --"
Get-ChildItem 'C:\Program Files\WindowsApps\Deleted' -Directory -ErrorAction SilentlyContinue |
  Where-Object { $_.Name -like 'OpenAI.*' } | ForEach-Object { Pull-Folder $_.FullName }

Say "`n-- 4. WER reports (custody copy first) --"
Get-ChildItem 'C:\ProgramData\Microsoft\Windows\WER\ReportArchive' -Directory -ErrorAction SilentlyContinue |
  Where-Object { $_.Name -like '*OpenAI.*' -or $_.Name -like '*ChatGPT*' } | ForEach-Object {
    robocopy $_.FullName (Join-Path $custody $_.Name) /E /R:1 /W:1 /NFL /NDL /NJH /NJS | Out-Null
    Pull-Folder $_.FullName
  }

Say "`n-- 5. Start Menu folder --"
Pull-Folder "$env:APPDATA\Microsoft\Windows\Start Menu\Programs\OpenAI"

Say "`n-- 6. Browsers: Codex extension (Edge) + chatgpt.com site data --"
Get-Process msedge, chrome -ErrorAction SilentlyContinue | Stop-Process -Force -ErrorAction SilentlyContinue
Start-Sleep -Seconds 2
$edgeExt = "$env:LOCALAPPDATA\Microsoft\Edge\User Data\Default\Extensions\hehggadaopoacecdllhhajmbjkdcmajg"
Pull-Folder $edgeExt
Pull-Folder "$env:LOCALAPPDATA\Microsoft\Edge\User Data\Default\IndexedDB\https_chatgpt.com_0.indexeddb.leveldb"
foreach ($prof in @('Default', 'Profile 1', 'Profile 2')) {
  Pull-Folder "$env:LOCALAPPDATA\Google\Chrome\User Data\$prof\IndexedDB\https_chatgpt.com_0.indexeddb.leveldb"
  Pull-Folder "$env:LOCALAPPDATA\Google\Chrome\User Data\$prof\IndexedDB\https_chatgpt.com_0.indexeddb.blob"
}
Say "NOTE: if Edge still lists the Codex extension on next launch, remove it at edge://extensions - the folder it pointed at is gone."

Say "`n-- VERIFY (remaining husk count) --"
$n = 0
if (Test-Path 'C:\ProgramData\OpenAI') { $n++ }
$n += @(Get-ChildItem 'C:\ProgramData\Microsoft\Windows\WindowsApps' -Directory -ErrorAction SilentlyContinue | Where-Object { $_.Name -like 'OpenAI.*' }).Count
$n += @(Get-ChildItem 'C:\Program Files\WindowsApps\Deleted' -Directory -ErrorAction SilentlyContinue | Where-Object { $_.Name -like 'OpenAI.*' }).Count
$n += @(Get-ChildItem 'C:\ProgramData\Microsoft\Windows\WER\ReportArchive' -Directory -ErrorAction SilentlyContinue | Where-Object { $_.Name -like '*OpenAI.*' -or $_.Name -like '*ChatGPT*' }).Count
Say ("system husks remaining: {0}" -f $n)
Say ("Edge extension folder exists: {0}" -f (Test-Path -LiteralPath $edgeExt))
Say "`n== RESIDUE PULL END == Log: $log"
Write-Host "`nDone. Residue log written to: $log"
