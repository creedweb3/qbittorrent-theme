# Rice Mono theme for qBittorrent - installer for Windows.
#
# Run in PowerShell:
#   irm https://raw.githubusercontent.com/creedweb3/qbittorrent-theme/v1.0.0/install.ps1 | iex
#
# What it does:
#   1. Waits until qBittorrent is fully closed (tray icon > Exit), because qBittorrent
#      rewrites its settings file when it exits.
#   2. Downloads this repository's theme folder from GitHub.
#   3. Copies it to %APPDATA%\qBittorrent\themes\rice (an existing copy is kept as a backup).
#   4. Backs up qBittorrent.ini and switches the custom UI theme on.
# Only the default settings location (%APPDATA%\qBittorrent) is supported.
#
# Everything runs inside a script block so no variables, functions or preferences
# are left behind in your PowerShell session.

& {
    $ErrorActionPreference = 'Stop'
    $ProgressPreference = 'SilentlyContinue'   # the progress bar makes downloads very slow in PowerShell 5.1
    $OldProtocol = [Net.ServicePointManager]::SecurityProtocol
    [Net.ServicePointManager]::SecurityProtocol = $OldProtocol -bor [Net.SecurityProtocolType]::Tls12

    $Repo      = 'creedweb3/qbittorrent-theme'
    $Release   = 'v1.0.0'   # pinned: users always get exactly this release
    $ConfigDir = Join-Path $env:APPDATA 'qBittorrent'
    $ThemesDir = Join-Path $ConfigDir 'themes'
    $ThemeDir  = Join-Path $ThemesDir 'rice'
    $IniPath   = Join-Path $ConfigDir 'qBittorrent.ini'
    $Stamp     = Get-Date -Format 'yyyyMMdd-HHmmss'
    $Utf8      = New-Object Text.UTF8Encoding($false, $true)   # no BOM, and fail on bytes that are not valid UTF-8

    function Write-Step($Text) { Write-Host "==> $Text" -ForegroundColor Cyan }

    function Wait-QbittorrentClosed {
        while (Get-Process -Name qbittorrent -ErrorAction SilentlyContinue) {
            Write-Host 'qBittorrent is running. Right-click its tray icon and choose Exit, then press Enter.' -ForegroundColor Yellow
            Write-Host '(Type S and press Enter to install the files without switching the theme on.)' -ForegroundColor DarkGray
            if ((Read-Host) -match '^[sS]') { return $false }
        }
        return $true
    }

    function Set-IniValue([string[]]$Lines, [string]$Section, [string]$Key, [string]$Value) {
        $header = "[$Section]"
        $start = [Array]::IndexOf($Lines, $header)
        if ($start -lt 0) { return $Lines + @('', $header, "$Key=$Value") }

        $end = $Lines.Count
        for ($i = $start + 1; $i -lt $Lines.Count; $i++) {
            if ($Lines[$i] -match '^\[.+\]$') { $end = $i; break }
        }
        for ($i = $start + 1; $i -lt $end; $i++) {
            if ($Lines[$i] -like "$Key=*") { $Lines[$i] = "$Key=$Value"; return $Lines }
        }
        $before = $Lines[0..$start]
        $after = if ($start + 1 -lt $Lines.Count) { $Lines[($start + 1)..($Lines.Count - 1)] } else { @() }
        return $before + @("$Key=$Value") + $after
    }

    # 1. qBittorrent must be closed before files or settings change
    $canEnable = Wait-QbittorrentClosed

    # 2. Download
    Write-Step "Downloading the theme from github.com/$Repo"
    $work = Join-Path ([IO.Path]::GetTempPath()) "qbt-rice-$Stamp"
    New-Item -ItemType Directory -Path $work | Out-Null
    try {
        $zip = Join-Path $work 'theme.zip'
        Invoke-WebRequest -UseBasicParsing -Uri "https://github.com/$Repo/archive/refs/tags/$Release.zip" -OutFile $zip
        Expand-Archive -LiteralPath $zip -DestinationPath $work
        $source = Get-ChildItem -LiteralPath $work -Directory |
            Where-Object { Test-Path -LiteralPath (Join-Path $_.FullName 'theme\config.json') } |
            Select-Object -First 1
        if (-not $source) { throw 'The download did not contain a theme folder.' }

        # 3. Install the files
        Write-Step "Installing to $ThemeDir"
        New-Item -ItemType Directory -Force -Path $ThemesDir | Out-Null
        $backup = $null
        if (Test-Path -LiteralPath $ThemeDir) {
            $backup = "$ThemeDir.backup-$Stamp"
            Move-Item -LiteralPath $ThemeDir -Destination $backup
            Write-Host "    Existing theme kept as $backup"
        }
        try {
            Copy-Item -LiteralPath (Join-Path $source.FullName 'theme') -Destination $ThemeDir -Recurse
        }
        catch {
            # put the previous theme back so a failed copy never leaves things half-installed
            Remove-Item -LiteralPath $ThemeDir -Recurse -Force -ErrorAction SilentlyContinue
            if ($backup) { Move-Item -LiteralPath $backup -Destination $ThemeDir }
            throw
        }
    }
    finally {
        Remove-Item -LiteralPath $work -Recurse -Force -ErrorAction SilentlyContinue
        [Net.ServicePointManager]::SecurityProtocol = $OldProtocol
    }

    # 4. Turn it on
    $configPath = (Join-Path $ThemeDir 'config.json') -replace '\\', '/'
    if ($canEnable -and -not (Get-Process -Name qbittorrent -ErrorAction SilentlyContinue)) {
        Write-Step 'Turning the theme on in qBittorrent settings'
        $lines = @()
        if (Test-Path -LiteralPath $IniPath) {
            Copy-Item -LiteralPath $IniPath -Destination "$IniPath.backup-$Stamp"
            Write-Host "    Settings backed up to $IniPath.backup-$Stamp"
            try {
                $lines = [IO.File]::ReadAllLines($IniPath, $Utf8)
            }
            catch {
                Write-Host 'Your qBittorrent.ini is not plain UTF-8, so it was left untouched.' -ForegroundColor Yellow
                Write-Host "Switch the theme on by hand: Tools > Options > Behavior > Use custom UI theme > $configPath"
                return
            }
        } else {
            New-Item -ItemType Directory -Force -Path $ConfigDir | Out-Null
        }
        $lines = Set-IniValue $lines 'Preferences' 'General\UseCustomUITheme' 'true'
        $lines = Set-IniValue $lines 'Preferences' 'General\CustomUIThemePath' $configPath
        $tmp = "$IniPath.tmp"
        [IO.File]::WriteAllLines($tmp, $lines, $Utf8)   # write a temp file first so a crash can't leave a half-written ini
        Move-Item -LiteralPath $tmp -Destination $IniPath -Force
        Write-Host ''
        Write-Host 'Done. Start qBittorrent to see the Rice Mono theme.' -ForegroundColor Green
    } else {
        Write-Host ''
        Write-Host 'Theme files are installed but not switched on yet. To switch on:' -ForegroundColor Yellow
        Write-Host "  qBittorrent > Tools > Options > Behavior > Use custom UI theme > $configPath"
        Write-Host '  then restart qBittorrent.'
    }

    $fontFound = $false
    foreach ($dir in @("$env:WINDIR\Fonts", "$env:LOCALAPPDATA\Microsoft\Windows\Fonts")) {
        if ([IO.Directory]::Exists($dir) -and [IO.Directory]::GetFiles($dir, 'JetBrainsMonoNerdFont*').Count -gt 0) { $fontFound = $true }
    }
    if (-not $fontFound) {
        Write-Host ''
        Write-Host 'Tip: the theme looks best with JetBrainsMono Nerd Font. Install it with:' -ForegroundColor DarkGray
        Write-Host '  winget install --id DEVCOM.JetBrainsMonoNerdFont -e' -ForegroundColor DarkGray
    }
}
