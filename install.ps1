$ErrorActionPreference = "Stop"

$wrapperDir = "$env:USERPROFILE\.claude\claude-wrapper"
$wrapperExe = Join-Path $wrapperDir "claude-wrapper.exe"

if (-not (Test-Path $wrapperExe)) {
    throw "Wrapper not built. Run: go build -o `"$wrapperExe`" `"$wrapperDir\main.go`""
}

$codeRoot = "$env:APPDATA\Claude\claude-code"
if (-not (Test-Path $codeRoot)) {
    throw "Desktop app claude-code dir not found: $codeRoot"
}

$versionDirs = Get-ChildItem $codeRoot -Directory | Sort-Object Name -Descending
if ($versionDirs.Count -eq 0) {
    throw "No versioned dirs under $codeRoot"
}

foreach ($dir in $versionDirs) {
    $target = Join-Path $dir.FullName "claude.exe"
    $real   = Join-Path $dir.FullName "claude-real.exe"

    if (-not (Test-Path $target) -and -not (Test-Path $real)) { continue }

    if (-not (Test-Path $real)) {
        Write-Host "Renaming $target -> claude-real.exe"
        Rename-Item -Path $target -NewName "claude-real.exe"
    } else {
        Write-Host "claude-real.exe already present in $($dir.Name); overwriting wrapper"
        if (Test-Path $target) { Remove-Item $target -Force }
    }

    Write-Host "Installing wrapper to $target"
    Copy-Item $wrapperExe $target -Force
}

Write-Host "Done."
