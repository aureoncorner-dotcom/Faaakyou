# NameLeech Sweep - 2026-12-24
# READ-ONLY. Finds and lists every remaining trace of three names -
# OpenAI, ChatGPT, Codex - on this machine: file and folder names,
# AppX packages, services, scheduled tasks, processes, startup entries,
# and registry keys. Deletes nothing, changes nothing.
# Run once on EACH machine (station + Frequency1109). PS 5.1 safe.

$ErrorActionPreference = 'SilentlyContinue'
$names = 'OpenAI', 'ChatGPT', 'Codex'
$host_ = $env:COMPUTERNAME
$stamp = Get-Date -Format 'yyyyMMdd_HHmmss'
$out = Join-Path ([Environment]::GetFolderPath('Desktop')) "NameLeech_${host_}_${stamp}.txt"

function Add-Line($s) { $s | Out-File -FilePath $out -Append -Encoding UTF8 }
function Matches-Name($s) {
    foreach ($n in $names) { if ($s -match [regex]::Escape($n)) { return $true } }
    return $false
}

"NameLeech Sweep - $host_ - $(Get-Date -Format 'yyyy-MM-dd HH:mm:ss') - user $env:USERNAME" | Out-File -FilePath $out -Encoding UTF8
Add-Line "Names: $($names -join ', ') | Mode: LIST ONLY"

# --- 1. File and folder names (reparse-safe walk) ---
Add-Line ""
Add-Line "== FILE AND FOLDER NAMES =="
$roots = @(
    $env:USERPROFILE,
    "$env:SystemDrive\ProgramData",
    "$env:SystemDrive\Program Files",
    "$env:SystemDrive\Program Files (x86)"
)
$found = 0
foreach ($root in $roots) {
    if (-not (Test-Path $root)) { continue }
    $stack = New-Object System.Collections.Stack
    $stack.Push($root)
    while ($stack.Count -gt 0) {
        $dir = $stack.Pop()
        $entries = @()
        try { $entries = [System.IO.Directory]::GetFileSystemEntries($dir) } catch { continue }
        foreach ($e in $entries) {
            $leaf = Split-Path $e -Leaf
            if (Matches-Name $leaf) { Add-Line $e; $found++ }
            try {
                $attr = [System.IO.File]::GetAttributes($e)
                if (($attr -band [System.IO.FileAttributes]::Directory) -ne 0 -and
                    ($attr -band [System.IO.FileAttributes]::ReparsePoint) -eq 0) {
                    $stack.Push($e)
                }
            } catch { }
        }
    }
}
Add-Line "-- file/folder name hits: $found"

# --- 2. AppX packages (current user + all users) ---
Add-Line ""
Add-Line "== APPX PACKAGES =="
foreach ($pkg in (Get-AppxPackage -AllUsers)) {
    if (Matches-Name $pkg.Name) { Add-Line "$($pkg.Name) | $($pkg.PackageFullName) | $($pkg.InstallLocation)" }
}

# --- 3. Services ---
Add-Line ""
Add-Line "== SERVICES =="
foreach ($svc in (Get-CimInstance Win32_Service)) {
    if ((Matches-Name $svc.Name) -or (Matches-Name $svc.DisplayName) -or (Matches-Name $svc.PathName)) {
        Add-Line "$($svc.Name) | $($svc.DisplayName) | State=$($svc.State) | $($svc.PathName)"
    }
}

# --- 4. Scheduled tasks ---
Add-Line ""
Add-Line "== SCHEDULED TASKS =="
foreach ($t in (Get-ScheduledTask)) {
    $acts = ($t.Actions | ForEach-Object { $_.Execute }) -join ' '
    if ((Matches-Name $t.TaskName) -or (Matches-Name $acts)) {
        Add-Line "$($t.TaskPath)$($t.TaskName) | $acts"
    }
}

# --- 5. Running processes ---
Add-Line ""
Add-Line "== RUNNING PROCESSES =="
foreach ($p in (Get-Process)) {
    if ((Matches-Name $p.ProcessName) -or (Matches-Name $p.Path)) {
        Add-Line "$($p.ProcessName) | PID $($p.Id) | $($p.Path)"
    }
}

# --- 6. Startup entries (Run keys) ---
Add-Line ""
Add-Line "== STARTUP RUN KEYS =="
$runKeys = @(
    'HKCU:\Software\Microsoft\Windows\CurrentVersion\Run',
    'HKLM:\Software\Microsoft\Windows\CurrentVersion\Run',
    'HKLM:\Software\WOW6432Node\Microsoft\Windows\CurrentVersion\Run'
)
foreach ($rk in $runKeys) {
    if (Test-Path $rk) {
        $props = Get-ItemProperty $rk
        foreach ($prop in $props.PSObject.Properties) {
            if ((Matches-Name $prop.Name) -or (Matches-Name ([string]$prop.Value))) {
                Add-Line "$rk :: $($prop.Name) = $($prop.Value)"
            }
        }
    }
}

# --- 7. Uninstall registry entries ---
Add-Line ""
Add-Line "== UNINSTALL ENTRIES =="
$uninst = @(
    'HKCU:\Software\Microsoft\Windows\CurrentVersion\Uninstall\*',
    'HKLM:\Software\Microsoft\Windows\CurrentVersion\Uninstall\*',
    'HKLM:\Software\WOW6432Node\Microsoft\Windows\CurrentVersion\Uninstall\*'
)
foreach ($u in (Get-ItemProperty $uninst)) {
    if ((Matches-Name $u.DisplayName) -or (Matches-Name $u.InstallLocation)) {
        Add-Line "$($u.DisplayName) | $($u.DisplayVersion) | $($u.InstallLocation)"
    }
}

# --- 8. Registry key names under Software (one level + vendor level) ---
Add-Line ""
Add-Line "== REGISTRY KEYS (Software, vendor level) =="
foreach ($base in @('HKCU:\Software', 'HKLM:\Software', 'HKLM:\Software\WOW6432Node')) {
    foreach ($k in (Get-ChildItem $base)) {
        if (Matches-Name $k.PSChildName) { Add-Line $k.Name }
    }
}

Add-Line ""
Add-Line "== END =="
Write-Host ""
Write-Host "Done. List written to: $out"
Write-Host "Send that file back to the desk."
