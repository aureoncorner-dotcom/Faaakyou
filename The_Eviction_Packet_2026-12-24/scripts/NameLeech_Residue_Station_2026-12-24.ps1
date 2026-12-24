# NameLeech RESIDUE PULL - Station (MATURBATIONPC) - 2026-12-24
# Removes the inert name-husks the completed station sweeps found:
#   1. ProgramData\Microsoft\Windows\WindowsApps\OpenAI.Codex_* staging folders
#   2. Program Files\WindowsApps\Deleted\OpenAI.Codex_* holding-pen folders
#   3. WER ReportArchive AppHang_OpenAI.Codex_* folders (copied to custody first)
#   4. The Codex extension folder inside Edge, and the chatgpt.com IndexedDB
#      site-data folders in Edge and Chrome (browsers are closed first)
# System-owned folders: takes ownership, grants Administrators, then deletes.
# Every target logs its own result. Run ELEVATED (admin), PowerShell 5.1:
#   powershell -ExecutionPolicy Bypass -File "$env:USERPROFILE\Downloads\NameLeech_Residue_Station_2026-12-24.ps1"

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

Say "`n-- 1. ProgramData AppX staging husks --"
Get-ChildItem 'C:\ProgramData\Microsoft\Windows\WindowsApps' -Directory -ErrorAction SilentlyContinue |
  Where-Object { $_.Name -like 'OpenAI.*' } | ForEach-Object { Pull-Folder $_.FullName }

Say "`n-- 2. WindowsApps\Deleted holding pen --"
Get-ChildItem 'C:\Program Files\WindowsApps\Deleted' -Directory -ErrorAction SilentlyContinue |
  Where-Object { $_.Name -like 'OpenAI.*' } | ForEach-Object { Pull-Folder $_.FullName }

Say "`n-- 3. WER hang reports (custody copy first) --"
Get-ChildItem 'C:\ProgramData\Microsoft\Windows\WER\ReportArchive' -Directory -ErrorAction SilentlyContinue |
  Where-Object { $_.Name -like 'AppHang_OpenAI.*' -or $_.Name -like 'AppCrash_OpenAI.*' } | ForEach-Object {
    robocopy $_.FullName (Join-Path $custody $_.Name) /E /R:1 /W:1 /NFL /NDL /NJH /NJS | Out-Null
    Pull-Folder $_.FullName
  }

Say "`n-- 4. Browsers: Codex extension (Edge) + chatgpt.com site data --"
Get-Process msedge, chrome -ErrorAction SilentlyContinue | Stop-Process -Force -ErrorAction SilentlyContinue
Start-Sleep -Seconds 2
$edgeExt = "$env:LOCALAPPDATA\Microsoft\Edge\User Data\Default\Extensions\hehggadaopoacecdllhhajmbjkdcmajg"
Pull-Folder $edgeExt
Pull-Folder "$env:LOCALAPPDATA\Microsoft\Edge\User Data\Default\IndexedDB\https_chatgpt.com_0.indexeddb.leveldb"
Pull-Folder "$env:LOCALAPPDATA\Google\Chrome\User Data\Default\IndexedDB\https_chatgpt.com_0.indexeddb.leveldb"
Say "NOTE: if Edge still lists the Codex extension on next launch, remove it at edge://extensions - the folder it pointed at is gone."

Say "`n-- VERIFY (remaining husk count) --"
$n = 0
$n += @(Get-ChildItem 'C:\ProgramData\Microsoft\Windows\WindowsApps' -Directory -ErrorAction SilentlyContinue | Where-Object { $_.Name -like 'OpenAI.*' }).Count
$n += @(Get-ChildItem 'C:\Program Files\WindowsApps\Deleted' -Directory -ErrorAction SilentlyContinue | Where-Object { $_.Name -like 'OpenAI.*' }).Count
$n += @(Get-ChildItem 'C:\ProgramData\Microsoft\Windows\WER\ReportArchive' -Directory -ErrorAction SilentlyContinue | Where-Object { $_.Name -like '*OpenAI.*' }).Count
Say ("system husks remaining: {0}" -f $n)
Say ("Edge extension folder exists: {0}" -f (Test-Path -LiteralPath $edgeExt))
Say "`n== RESIDUE PULL END == Log: $log"
Write-Host "`nDone. Residue log written to: $log"
