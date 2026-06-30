<#
.SYNOPSIS
    Re-stamps this solution (app + test) for a single workshop team so that many
    teams can deploy to the SAME Business Central environment without clashing.

.DESCRIPTION
    For the given team number the script:
      * generates brand new app IDs (GUIDs) for app\app.json and test\app.json,
        and re-links the dependency / internalsVisibleTo so the two still match;
      * assigns non-overlapping object ID ranges:
            app  : 60100..60999  (team 1), 61100..61999 (team 2), ...
            test : 80000..80999  (team 1), 81000..81999 (team 2), ...
      * renames the apps to
            "Demo Library Management - Team <N>"
            "Demo Library Management - Tests - Team <N>"
      * renumbers every object ID in the AL source into the new ranges.

    The renumber offset is derived from each app.json's CURRENT idRanges value,
    so the script is safe to re-run (e.g. switch a working copy from team 1 to
    team 2) without double-counting.

.PARAMETER Team
    The team number (1, 2, 3, ...). Must be 1 or greater.

.EXAMPLE
    .\Setup-TeamApp.ps1 -Team 3

.NOTES
    Windows PowerShell 5.1 compatible.
#>
[CmdletBinding()]
param(
    [Parameter(Mandatory = $true)]
    [ValidateRange(1, 10000)]
    [int]$Team
)

$ErrorActionPreference = 'Stop'

# ----------------------------------------------------------------------------
# Configuration
# ----------------------------------------------------------------------------
$AppSeed       = 60100   # first app object ID for team 1
$TestSeed      = 80000   # first test object ID for team 1
$TeamStep      = 1000    # ID gap between consecutive teams
$AppWindow     = 900     # size of the app range  (60100..60999)
$TestWindow    = 1000    # size of the test range (80000..80999)
$VendorPub     = 'Vjeko.com'

$AppName  = "Demo Library Management - Team $Team"
$TestName = "Demo Library Management - Tests - Team $Team"

# Target ranges for this team
$AppFrom  = $AppSeed  + ($Team - 1) * $TeamStep
$AppTo    = $AppFrom  + $AppWindow  - 1
$TestFrom = $TestSeed + ($Team - 1) * $TeamStep
$TestTo   = $TestFrom + $TestWindow - 1

# ----------------------------------------------------------------------------
# Paths
# ----------------------------------------------------------------------------
$root = if ($PSScriptRoot) { $PSScriptRoot } else { (Get-Location).Path }
$appJsonPath  = Join-Path $root 'app\app.json'
$testJsonPath = Join-Path $root 'test\app.json'
$appSrcDir    = Join-Path $root 'app\src'
$testSrcDir   = Join-Path $root 'test\src'

foreach ($p in @($appJsonPath, $testJsonPath, $appSrcDir, $testSrcDir)) {
    if (-not (Test-Path -LiteralPath $p)) {
        throw "Expected path not found: $p. Run the script from the solution root."
    }
}

$utf8NoBom = New-Object System.Text.UTF8Encoding($false)

# ----------------------------------------------------------------------------
# Helpers
# ----------------------------------------------------------------------------
function Read-Json([string]$Path) {
    Get-Content -LiteralPath $Path -Raw | ConvertFrom-Json
}

function Save-Json($Object, [string]$Path) {
    $text = $Object | ConvertTo-Json -Depth 100
    [System.IO.File]::WriteAllText($Path, $text, $utf8NoBom)
}

function Set-ObjectIds([string]$Folder, [int]$Offset) {
    # Matches an AL object declaration (only object types that carry an ID) at
    # the start of a line, e.g. "table 50128 ...". References such as
    # "RunObject = Page ..." never start a line and are left untouched.
    $pattern = '(?m)^(?<i>[ \t]*)(?<t>table|tableextension|page|pageextension|codeunit|enum|enumextension|report|reportextension|query|xmlport|permissionset|permissionsetextension)(?<s>[ \t]+)(?<n>\d+)\b'

    $evaluator = {
        param($m)
        $newId = [int]$m.Groups['n'].Value + $Offset
        "$($m.Groups['i'].Value)$($m.Groups['t'].Value)$($m.Groups['s'].Value)$newId"
    }.GetNewClosure()

    $changed = 0
    Get-ChildItem -LiteralPath $Folder -Recurse -Filter *.al -File | ForEach-Object {
        $text = [System.IO.File]::ReadAllText($_.FullName)
        $new  = [regex]::Replace($text, $pattern, $evaluator)
        if ($new -ne $text) {
            [System.IO.File]::WriteAllText($_.FullName, $new, $utf8NoBom)
            $changed++
        }
    }
    return $changed
}

# ----------------------------------------------------------------------------
# Load current state (the CURRENT idRanges defines the renumber base)
# ----------------------------------------------------------------------------
$appJson  = Read-Json $appJsonPath
$testJson = Read-Json $testJsonPath

$appBase  = [int]$appJson.idRanges[0].from
$testBase = [int]$testJson.idRanges[0].from

$appOffset  = $AppFrom  - $appBase
$testOffset = $TestFrom - $testBase

# ----------------------------------------------------------------------------
# 1) Renumber AL object IDs
# ----------------------------------------------------------------------------
$appChanged  = Set-ObjectIds -Folder $appSrcDir  -Offset $appOffset
$testChanged = Set-ObjectIds -Folder $testSrcDir -Offset $testOffset

# ----------------------------------------------------------------------------
# 2) New GUIDs + 3) names + 4) ranges + relink dependency / internalsVisibleTo
# ----------------------------------------------------------------------------
$appGuid  = [guid]::NewGuid().ToString()
$testGuid = [guid]::NewGuid().ToString()

# app\app.json
$appJson.id                = $appGuid
$appJson.name              = $AppName
$appJson.idRanges[0].from  = $AppFrom
$appJson.idRanges[0].to    = $AppTo
foreach ($ivt in @($appJson.internalsVisibleTo)) {
    if ($ivt.publisher -eq $VendorPub) {
        $ivt.id   = $testGuid
        $ivt.name = $TestName
    }
}
Save-Json $appJson $appJsonPath

# test\app.json
$testJson.id               = $testGuid
$testJson.name             = $TestName
$testJson.idRanges[0].from = $TestFrom
$testJson.idRanges[0].to   = $TestTo
foreach ($dep in @($testJson.dependencies)) {
    if ($dep.publisher -eq $VendorPub) {
        $dep.id   = $appGuid
        $dep.name = $AppName
    }
}
Save-Json $testJson $testJsonPath

# ----------------------------------------------------------------------------
# Summary
# ----------------------------------------------------------------------------
Write-Host ""
Write-Host "Configured solution for Team $Team" -ForegroundColor Green
Write-Host ("  App  : {0}" -f $AppName)
Write-Host ("         id    {0}" -f $appGuid)
Write-Host ("         range {0}..{1}  ({2} file(s) renumbered)" -f $AppFrom, $AppTo, $appChanged)
Write-Host ("  Test : {0}" -f $TestName)
Write-Host ("         id    {0}" -f $testGuid)
Write-Host ("         range {0}..{1}  ({2} file(s) renumbered)" -f $TestFrom, $TestTo, $testChanged)
Write-Host ""
Write-Host "Next: rebuild both apps (old symbols/.app artifacts are now stale)." -ForegroundColor Yellow
