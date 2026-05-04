<#
.SYNOPSIS
    Locates altool.exe (shipped with the AL Language extension), optionally adds it
    to the user PATH, and optionally registers it as an MCP server for Claude Code
    or Cursor.

.DESCRIPTION
    The script searches the typical extension roots used by VS Code, VS Code Insiders,
    VS Code Server, and Cursor for the AL Language extension folder
    (ms-dynamics-smb.al-*). It picks the highest installed version, then walks the
    user through three idempotent steps:

      1. Show the discovered altool.exe path.
      2. Ask before appending its directory to the user PATH (skipped if already present).
      3. Ask before registering an MCP server entry; merges into an existing
         mcpServers block instead of overwriting it.

    Re-running the script is safe: each step detects existing state and leaves it
    untouched.
#>

[CmdletBinding()]
param()

$ErrorActionPreference = 'Stop'

$ExtensionRoots = @(
    Join-Path $env:USERPROFILE '.vscode\extensions'
    Join-Path $env:USERPROFILE '.vscode-insiders\extensions'
    Join-Path $env:USERPROFILE '.vscode-server\extensions'
    Join-Path $env:USERPROFILE '.cursor\extensions'
    Join-Path $env:USERPROFILE '.cursor-server\extensions'
)

function Read-YesNo {
    param(
        [Parameter(Mandatory)] [string] $Prompt,
        [bool] $Default = $false
    )
    $suffix = if ($Default) { '[Y/n]' } else { '[y/N]' }
    while ($true) {
        $answer = Read-Host "$Prompt $suffix"
        if ([string]::IsNullOrWhiteSpace($answer)) { return $Default }
        switch ($answer.Trim().ToLowerInvariant()) {
            'y'   { return $true }
            'yes' { return $true }
            'n'   { return $false }
            'no'  { return $false }
        }
    }
}

function Find-ALTool {
    $candidates = foreach ($root in $ExtensionRoots) {
        if (-not (Test-Path -LiteralPath $root)) { continue }
        Get-ChildItem -LiteralPath $root -Directory -Filter 'ms-dynamics-smb.al-*' -ErrorAction SilentlyContinue
    }

    if (-not $candidates) { return $null }

    $ranked = $candidates | ForEach-Object {
        $version = $null
        if ($_.Name -match '^ms-dynamics-smb\.al-(.+)$') {
            try { $version = [version]$matches[1] } catch { $version = $null }
        }
        [pscustomobject]@{
            Dir     = $_
            Version = $version
        }
    } | Sort-Object -Property @{ Expression = 'Version'; Descending = $true },
                              @{ Expression = { $_.Dir.LastWriteTime }; Descending = $true }

    foreach ($entry in $ranked) {
        $altool = Get-ChildItem -LiteralPath $entry.Dir.FullName -Filter 'altool.exe' -Recurse -ErrorAction SilentlyContinue |
            Select-Object -First 1
        if ($altool) { return $altool.FullName }
    }
    return $null
}

function Add-DirectoryToUserPath {
    param([Parameter(Mandatory)] [string] $Directory)

    $userPath = [Environment]::GetEnvironmentVariable('Path', 'User')
    $parts = if ($userPath) { $userPath -split ';' | Where-Object { $_ } } else { @() }

    $normalized = $Directory.TrimEnd('\')
    $alreadyPresent = $parts | Where-Object { $_.TrimEnd('\') -ieq $normalized }
    if ($alreadyPresent) {
        Write-Host "  '$Directory' is already in the user PATH. No change." -ForegroundColor DarkGray
        return
    }

    if (-not (Read-YesNo "Add '$Directory' to your user PATH?")) {
        Write-Host "  Skipped PATH update." -ForegroundColor DarkGray
        return
    }

    $newPath = if ($userPath) { "$userPath;$Directory" } else { $Directory }
    [Environment]::SetEnvironmentVariable('Path', $newPath, 'User')
    $env:Path = "$env:Path;$Directory"
    Write-Host "  Added to user PATH (open a new shell to pick it up everywhere)." -ForegroundColor Green
}

function Get-McpConfigPath {
    param([Parameter(Mandatory)] [ValidateSet('Claude', 'Cursor')] [string] $Agent)

    switch ($Agent) {
        'Claude' { Join-Path (Get-Location) '.mcp.json' }
        'Cursor' { Join-Path (Get-Location) '.cursor\mcp.json' }
    }
}

function Merge-AlMcpServer {
    param([Parameter(Mandatory)] [string] $ConfigPath)

    $parent = Split-Path -Parent $ConfigPath
    if ($parent -and -not (Test-Path -LiteralPath $parent)) {
        New-Item -ItemType Directory -Path $parent -Force | Out-Null
    }

    $config = if (Test-Path -LiteralPath $ConfigPath) {
        $raw = Get-Content -LiteralPath $ConfigPath -Raw
        if ([string]::IsNullOrWhiteSpace($raw)) {
            [pscustomobject]@{}
        }
        else {
            try {
                $raw | ConvertFrom-Json
            }
            catch {
                throw "Cannot parse '$ConfigPath' as JSON: $($_.Exception.Message). Refusing to overwrite -- please fix or remove the file and re-run."
            }
        }
    }
    else {
        [pscustomobject]@{}
    }

    $hasMcp = $config.PSObject.Properties.Name -contains 'mcpServers'
    if (-not $hasMcp -or $null -eq $config.mcpServers) {
        $config | Add-Member -NotePropertyName 'mcpServers' -NotePropertyValue ([pscustomobject]@{}) -Force
    }

    if ($config.mcpServers.PSObject.Properties.Name -contains 'al') {
        Write-Host "  An 'al' MCP server entry already exists in '$ConfigPath'. Leaving it untouched." -ForegroundColor DarkGray
        return
    }

    $alEntry = [pscustomobject]@{
        command = 'altool'
        args    = @('launchmcpserver', '--transport', 'stdio')
    }
    $config.mcpServers | Add-Member -NotePropertyName 'al' -NotePropertyValue $alEntry -Force

    $json = $config | ConvertTo-Json -Depth 20
    Set-Content -LiteralPath $ConfigPath -Value $json -Encoding UTF8
    Write-Host "  Registered 'al' MCP server in '$ConfigPath'." -ForegroundColor Green
}

# ---- 1. Locate altool ------------------------------------------------------
Write-Host "Searching for altool.exe in installed AL Language extensions..."
$altoolPath = Find-ALTool
if (-not $altoolPath) {
    Write-Host "altool.exe was not found under any of:" -ForegroundColor Red
    $ExtensionRoots | ForEach-Object { Write-Host "  $_" -ForegroundColor Red }
    Write-Host "Install the AL Language extension (17.0+) and re-run." -ForegroundColor Red
    exit 1
}

Write-Host "Found: $altoolPath" -ForegroundColor Green
$altoolDir = Split-Path -Parent $altoolPath

# ---- 2. PATH ---------------------------------------------------------------
Add-DirectoryToUserPath -Directory $altoolDir

# ---- 3. MCP server ---------------------------------------------------------
if (-not (Read-YesNo "Configure an MCP server entry for AL?")) {
    Write-Host "Done." -ForegroundColor DarkGray
    exit 0
}

Write-Host ""
Write-Host "Which agent should be configured?"
Write-Host "  [1] Claude Code  -> .mcp.json in the current directory"
Write-Host "  [2] Cursor       -> .cursor\mcp.json in the current directory"
$agent = $null
while (-not $agent) {
    $choice = (Read-Host "Choose 1 or 2").Trim()
    switch ($choice) {
        '1' { $agent = 'Claude' }
        '2' { $agent = 'Cursor' }
        default { Write-Host "  Enter 1 or 2." -ForegroundColor Yellow }
    }
}

$configPath = Get-McpConfigPath -Agent $agent
Merge-AlMcpServer -ConfigPath $configPath

Write-Host "Done." -ForegroundColor Green
