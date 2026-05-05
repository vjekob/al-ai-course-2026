<#
.SYNOPSIS
    Locates altool.exe (shipped with the AL Language extension) and optionally
    registers it as an MCP server for Claude Code or Cursor using its absolute path.

.DESCRIPTION
    The script searches the typical extension roots used by VS Code, VS Code Insiders,
    VS Code Server, and Cursor for the AL Language extension folder
    (ms-dynamics-smb.al-*). It picks the highest installed version, then walks the
    user through two idempotent steps:

      1. Show the discovered altool.exe path.
      2. Ask before registering an MCP server entry whose `command` is the
         absolute path to that altool.exe; merges into an existing mcpServers
         block instead of overwriting it.

    Re-running the script is safe: each step detects existing state (by comparing
    both the absolute command path and the args, not just the entry key) and
    leaves matching entries untouched.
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

function Get-McpConfigPath {
    param([Parameter(Mandatory)] [ValidateSet('Claude', 'Cursor')] [string] $Agent)

    switch ($Agent) {
        'Claude' { Join-Path (Get-Location) '.mcp.json' }
        'Cursor' { Join-Path (Get-Location) '.cursor\mcp.json' }
    }
}

function Find-AlProjects {
    $cwd = (Get-Location).Path
    if (Test-Path -LiteralPath (Join-Path $cwd 'app.json')) {
        return ,@($cwd)
    }
    $subdirs = Get-ChildItem -LiteralPath $cwd -Directory -ErrorAction SilentlyContinue |
        Where-Object { Test-Path -LiteralPath (Join-Path $_.FullName 'app.json') } |
        Select-Object -ExpandProperty FullName |
        Sort-Object
    return ,@($subdirs)
}

function Test-McpArgsEqual {
    param([object[]] $A, [object[]] $B)
    $left  = if ($null -eq $A) { @() } else { @($A) }
    $right = if ($null -eq $B) { @() } else { @($B) }
    if ($left.Count -ne $right.Count) { return $false }
    for ($i = 0; $i -lt $left.Count; $i++) {
        if ([string]$left[$i] -ne [string]$right[$i]) { return $false }
    }
    return $true
}

function Merge-AlMcpServer {
    param(
        [Parameter(Mandatory)] [string] $ConfigPath,
        [Parameter(Mandatory)] [string] $AltoolPath,
        [Parameter(Mandatory)] [string[]] $ProjectPaths
    )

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

    $desiredCommand = $AltoolPath
    $desiredArgs = @('launchmcpserver', '--transport', 'stdio') + $ProjectPaths

    if ($config.mcpServers.PSObject.Properties.Name -contains 'al') {
        $existing = $config.mcpServers.al
        $existingCommand = if ($existing -and ($existing.PSObject.Properties.Name -contains 'command')) { $existing.command } else { $null }
        $existingArgs = if ($existing -and ($existing.PSObject.Properties.Name -contains 'args')) { @($existing.args) } else { @() }

        $commandsMatch = $null -ne $existingCommand -and ([string]$existingCommand -ieq $desiredCommand)
        if ($commandsMatch -and (Test-McpArgsEqual $existingArgs $desiredArgs)) {
            Write-Host "  'al' MCP server entry in '$ConfigPath' is already up to date. No change." -ForegroundColor DarkGray
            return
        }
        Write-Host "  Existing 'al' MCP server entry in '$ConfigPath' has different command/args. Updating." -ForegroundColor Yellow
    }

    $alEntry = [pscustomobject]@{
        command = $desiredCommand
        args    = $desiredArgs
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

# ---- 2. MCP server ---------------------------------------------------------
if (-not (Read-YesNo "Configure an MCP server entry for AL?")) {
    Write-Host "Done." -ForegroundColor DarkGray
    exit 0
}

$projectPaths = Find-AlProjects
if (-not $projectPaths -or $projectPaths.Count -eq 0) {
    Write-Host "No AL projects (folders containing app.json) found under '$((Get-Location).Path)'." -ForegroundColor Red
    Write-Host "Run this script from a folder that contains app.json or that has subfolders with app.json." -ForegroundColor Red
    exit 1
}
Write-Host ("Detected AL project(s): {0}" -f ($projectPaths -join ', ')) -ForegroundColor Green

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
Merge-AlMcpServer -ConfigPath $configPath -AltoolPath $altoolPath -ProjectPaths $projectPaths

Write-Host "Done." -ForegroundColor Green
