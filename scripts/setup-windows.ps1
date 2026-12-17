<#
.SYNOPSIS
  Sets up the Garmin MCP server for the AI cycling coach on Windows.

.DESCRIPTION
  1. Creates a Python 3.12 virtual environment (default: %USERPROFILE%\garmin-mcp)
  2. Installs garmin_mcp (https://github.com/Taxuspt/garmin_mcp) into it
  3. Runs the one-time Garmin sign-in. Your password is not stored, only a token in
     %USERPROFILE%\.garminconnect (valid for about 6 months)
  4. Creates athlete\ files from templates\ if they don't exist yet
  5. With -ConfigureClaudeDesktop: adds the "garmin" server to claude_desktop_config.json
     (a backup is made first)

  Uses a venv + python.exe rather than uvx, because Windows Smart App Control can block uvx.

.EXAMPLE
  powershell -ExecutionPolicy Bypass -File .\scripts\setup-windows.ps1 -ConfigureClaudeDesktop

.EXAMPLE
  # Update garmin_mcp later
  powershell -ExecutionPolicy Bypass -File .\scripts\setup-windows.ps1 -SkipAuth
#>
[CmdletBinding()]
param(
    [string]$VenvPath = (Join-Path $env:USERPROFILE 'garmin-mcp'),
    [switch]$ConfigureClaudeDesktop,
    [switch]$SkipAuth,
    [string]$TimeZone = 'America/Los_Angeles'
)

$ErrorActionPreference = 'Stop'
$RepoRoot = Split-Path -Parent $PSScriptRoot
$GarminMcpSource = 'git+https://github.com/Taxuspt/garmin_mcp'

function Write-Step($msg) { Write-Host "`n==> $msg" -ForegroundColor Cyan }

# --- 1. Python 3.10+ (3.12 preferred) ----------------------------------------
# garmin_mcp needs Python 3.10 or newer. Prefer 3.12, else take the newest 3.x
# the launcher knows (e.g. a machine with only 3.14 from the Python install manager).
Write-Step 'Looking for Python 3.10 or newer'
$py = Get-Command py -ErrorAction SilentlyContinue
if (-not $py) {
    throw "Python launcher 'py' not found. Install Python 3.12 first:`n  winget install -e --id Python.Python.3.12`nthen open a new PowerShell window and re-run this script."
}
$PyVersion = $null
# Windows PowerShell 5.1 turns a native command's stderr into a terminating error
# under 'Stop', and py prints "No suitable Python runtime found" for a missing
# version. Probe with 'Continue' so a missing 3.12 falls through to the next try.
$prevEap = $ErrorActionPreference
$ErrorActionPreference = 'Continue'
try {
    foreach ($v in @('-3.12', '-3')) {
        $out = & py $v -c "import sys; print('%d.%d' % sys.version_info[:2]) if sys.version_info >= (3, 10) else sys.exit(1)" 2>$null
        if ($LASTEXITCODE -eq 0 -and $out) { $PyVersion = $v; break }
    }
} finally {
    $ErrorActionPreference = $prevEap
}
if (-not $PyVersion) {
    throw "Python 3.10 or newer not found. Install it with:`n  winget install -e --id Python.Python.3.12"
}
& py $PyVersion -c "import sys; print(sys.version)"

# --- 2. venv + garmin_mcp ---------------------------------------------------
$VenvPython = Join-Path $VenvPath 'Scripts\python.exe'
if (-not (Test-Path $VenvPython)) {
    Write-Step "Creating virtual environment in $VenvPath"
    & py $PyVersion -m venv $VenvPath
    if ($LASTEXITCODE -ne 0) { throw 'Failed to create the virtual environment.' }
}

Write-Step 'Installing / updating garmin_mcp'
& $VenvPython -m pip install --upgrade pip --quiet
& $VenvPython -m pip install --upgrade $GarminMcpSource
if ($LASTEXITCODE -ne 0) { throw 'pip install of garmin_mcp failed. Is git installed? (winget install -e --id Git.Git)' }

# --- 3. Garmin sign-in ------------------------------------------------------
$TokenDir = Join-Path $env:USERPROFILE '.garminconnect'
if ($SkipAuth) {
    Write-Step 'Skipping Garmin sign-in (-SkipAuth)'
} elseif (Test-Path $TokenDir) {
    Write-Step "Garmin token found in $TokenDir. Verifying it"
    & $VenvPython -m garmin_mcp.auth_cli --verify
    if ($LASTEXITCODE -ne 0) {
        Write-Host 'Token invalid or expired. Signing in again.' -ForegroundColor Yellow
        & $VenvPython -m garmin_mcp.auth_cli --force-reauth
        if ($LASTEXITCODE -ne 0) { throw 'Garmin sign-in failed. Re-run the script to try again.' }
    }
} else {
    Write-Step 'Signing in to Garmin Connect (email, password, and the MFA code if asked)'
    Write-Host "A '429 rate limited' message is OK if 'Authentication successful' follows." -ForegroundColor DarkGray
    & $VenvPython -m garmin_mcp.auth_cli
    if ($LASTEXITCODE -ne 0) { throw 'Garmin sign-in failed. Re-run the script to try again.' }
}

# --- 4. athlete files -------------------------------------------------------
Write-Step 'Preparing athlete\ files'
$AthleteDir = Join-Path $RepoRoot 'athlete'
New-Item -ItemType Directory -Force -Path $AthleteDir | Out-Null
Get-ChildItem (Join-Path $RepoRoot 'templates') -Filter *.md | ForEach-Object {
    $target = Join-Path $AthleteDir $_.Name
    if (-not (Test-Path $target)) {
        Copy-Item $_.FullName $target
        Write-Host "  created athlete\$($_.Name)"
    } else {
        Write-Host "  kept existing athlete\$($_.Name)"
    }
}

# --- 5. Claude Desktop config -----------------------------------------------
if ($ConfigureClaudeDesktop) {
    Write-Step 'Configuring Claude Desktop'
    $candidates = @(
        (Join-Path $env:APPDATA 'Claude\claude_desktop_config.json')
    )
    # Microsoft Store install keeps its config in a package folder
    $storePkg = Get-ChildItem (Join-Path $env:LOCALAPPDATA 'Packages') -Directory -Filter 'Claude_*' -ErrorAction SilentlyContinue | Select-Object -First 1
    if ($storePkg) {
        $candidates = @((Join-Path $storePkg.FullName 'LocalCache\Roaming\Claude\claude_desktop_config.json')) + $candidates
    }
    $ConfigPath = $candidates | Where-Object { Test-Path $_ } | Select-Object -First 1
    if (-not $ConfigPath) { $ConfigPath = $candidates[-1] }

    if (Get-Process -Name 'Claude' -ErrorAction SilentlyContinue) {
        Write-Host 'Claude Desktop is running. Quit it fully (tray icon > Quit) before continuing.' -ForegroundColor Yellow
        Read-Host 'Press Enter when Claude is closed'
    }

    New-Item -ItemType Directory -Force -Path (Split-Path $ConfigPath) | Out-Null
    if (Test-Path $ConfigPath) {
        $backup = "$ConfigPath.bak-$(Get-Date -Format yyyyMMdd-HHmmss)"
        Copy-Item $ConfigPath $backup
        Write-Host "  backup: $backup"
        $raw = Get-Content $ConfigPath -Raw
        if ([string]::IsNullOrWhiteSpace($raw)) { $raw = '{}' }
        $config = $raw | ConvertFrom-Json
    } else {
        $config = New-Object PSObject
    }

    if (-not ($config.PSObject.Properties.Name -contains 'mcpServers')) {
        $config | Add-Member -MemberType NoteProperty -Name mcpServers -Value (New-Object PSObject)
    }
    $server = [PSCustomObject]@{
        command = $VenvPython
        args    = @('-m', 'garmin_mcp')
        env     = [PSCustomObject]@{ GARMIN_TZ = $TimeZone }
    }
    if ($config.mcpServers.PSObject.Properties.Name -contains 'garmin') {
        $config.mcpServers.garmin = $server
        Write-Host '  updated existing "garmin" server'
    } else {
        $config.mcpServers | Add-Member -MemberType NoteProperty -Name garmin -Value $server
        Write-Host '  added "garmin" server'
    }
    $json = $config | ConvertTo-Json -Depth 20
    # Write UTF-8 without BOM (Windows PowerShell 5.1 adds a BOM with -Encoding UTF8)
    [System.IO.File]::WriteAllText($ConfigPath, $json, (New-Object System.Text.UTF8Encoding $false))
    Write-Host "  wrote $ConfigPath"
}

Write-Step 'Done'
Write-Host @"
Next steps:
  Claude Code : open this folder in a terminal, run 'claude', approve the 'garmin' MCP server,
                then type /setup-coach
  Claude Desktop: restart Claude, create a Project 'Cycling coach', paste
                docs\claude-desktop-project.md into its instructions, then paste prompts\setup.md
                into a new chat.
  Test        : ask "Show my latest Garmin ride".
"@
