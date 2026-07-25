# X-Workflow installer — PowerShell
# Usage: .\install.ps1 [-Mode global|project] [-Target <dir>] [-PackageRoot <dir>] [-CleanOtherMode]
[CmdletBinding()]
param(
    [ValidateSet('global', 'project')]
    [string]$Mode = 'global',

    [string]$Target = '',

    [string]$PackageRoot = '',

    [switch]$CleanOtherMode
)

$ErrorActionPreference = 'Stop'

function Die([string]$Message) {
    Write-Error "error: $Message"
    exit 1
}

function Resolve-AbsDir([string]$Path) {
    if (-not (Test-Path -LiteralPath $Path -PathType Container)) {
        Die "not a directory: $Path"
    }
    return (Resolve-Path -LiteralPath $Path).Path
}

if ([string]::IsNullOrWhiteSpace($PackageRoot)) {
    $PackageRoot = Split-Path -Parent $MyInvocation.MyCommand.Path
} else {
    $PackageRoot = Resolve-AbsDir $PackageRoot
}

if ([string]::IsNullOrWhiteSpace($Target)) {
    $Target = (Get-Location).Path
} else {
    $Target = Resolve-AbsDir $Target
}

if ($Mode -eq 'global') {
    $CursorRoot = Join-Path $env:USERPROFILE '.cursor'
    $OtherCursorRoot = Join-Path $Target '.cursor'
} else {
    $CursorRoot = Join-Path $Target '.cursor'
    $OtherCursorRoot = Join-Path $env:USERPROFILE '.cursor'
}

$ScaffoldRoot = Join-Path $Target 'workflows\x-workflow'
$Manifest = Join-Path $PackageRoot 'payload\manifest.txt'
$PayloadCursor = Join-Path $PackageRoot 'payload\cursor'
$PayloadScaffold = Join-Path $PackageRoot 'payload\workflows\x-workflow'

if (-not (Test-Path -LiteralPath $Manifest -PathType Leaf)) { Die "missing package file: $Manifest" }
if (-not (Test-Path -LiteralPath $PayloadCursor -PathType Container)) { Die "missing package directory: $PayloadCursor" }
if (-not (Test-Path -LiteralPath $PayloadScaffold -PathType Container)) { Die "missing package directory: $PayloadScaffold" }
if (-not (Test-Path -LiteralPath (Join-Path $PayloadCursor 'agents') -PathType Container)) { Die "missing package directory: agents" }
if (-not (Test-Path -LiteralPath (Join-Path $PayloadCursor 'commands') -PathType Container)) { Die "missing package directory: commands" }
if (-not (Test-Path -LiteralPath (Join-Path $PayloadCursor 'rules') -PathType Container)) { Die "missing package directory: rules" }
if (-not (Test-Path -LiteralPath (Join-Path $PayloadCursor 'skills\x-workflow') -PathType Container)) { Die "missing package directory: skills/x-workflow" }
if (-not (Test-Path -LiteralPath (Join-Path $PayloadScaffold 'templates') -PathType Container)) { Die "missing package directory: templates" }
if (-not (Test-Path -LiteralPath (Join-Path $PayloadScaffold 'bootstrap-task.mjs') -PathType Leaf)) { Die "missing package file: bootstrap-task.mjs" }
if (-not (Test-Path -LiteralPath (Join-Path $PayloadScaffold 'state.schema.json') -PathType Leaf)) { Die "missing package file: state.schema.json" }

if (-not (Test-Path -LiteralPath $Target -PathType Container)) { Die "target directory missing: $Target" }

function Remove-OwnedPath([string]$Kind, [string]$Dest) {
    if (Test-Path -LiteralPath $Dest) {
        if ($Kind -eq 'file') {
            Remove-Item -LiteralPath $Dest -Force
        } elseif ($Kind -eq 'tree') {
            Remove-Item -LiteralPath $Dest -Recurse -Force
        } else {
            Die "invalid kind: $Kind"
        }
    }
}

function Get-ManifestRecords {
    Get-Content -LiteralPath $Manifest | ForEach-Object {
        $line = $_.Trim()
        if ([string]::IsNullOrWhiteSpace($line)) { return }
        if ($line.StartsWith('#')) { return }
        $parts = $line -split '\s+', 3
        if ($parts.Count -lt 3) { Die "invalid manifest line: $line" }
        [PSCustomObject]@{
            Scope = $parts[0]
            Kind  = $parts[1]
            Path  = ($parts[2] -replace '/', '\')
        }
    }
}

function Clear-CursorOwned([string]$Root) {
    foreach ($rec in Get-ManifestRecords) {
        if ($rec.Scope -ne 'cursor') { continue }
        $dest = Join-Path $Root $rec.Path
        Remove-OwnedPath $rec.Kind $dest
    }
}

function Install-OwnedFile([string]$Src, [string]$Dest) {
    if (-not (Test-Path -LiteralPath $Src -PathType Leaf)) { Die "missing payload file: $Src" }
    $parent = Split-Path -Parent $Dest
    if (-not (Test-Path -LiteralPath $parent)) {
        New-Item -ItemType Directory -Path $parent -Force | Out-Null
    }
    Copy-Item -LiteralPath $Src -Destination $Dest -Force
}

function Install-OwnedTree([string]$Src, [string]$Dest) {
    if (-not (Test-Path -LiteralPath $Src -PathType Container)) { Die "missing payload directory: $Src" }
    $parent = Split-Path -Parent $Dest
    if (-not (Test-Path -LiteralPath $parent)) {
        New-Item -ItemType Directory -Path $parent -Force | Out-Null
    }
    Copy-Item -LiteralPath $Src -Destination $Dest -Recurse -Force
}

if ($CleanOtherMode) {
    if (Test-Path -LiteralPath $OtherCursorRoot -PathType Container) {
        Clear-CursorOwned $OtherCursorRoot
    }
}

if (-not (Test-Path -LiteralPath $CursorRoot)) {
    New-Item -ItemType Directory -Path $CursorRoot -Force | Out-Null
}
Clear-CursorOwned $CursorRoot

$cursorCount = 0
$scaffoldCount = 0

foreach ($rec in Get-ManifestRecords) {
    if ($rec.Scope -ne 'cursor') { continue }
    $src = Join-Path $PayloadCursor $rec.Path
    $dest = Join-Path $CursorRoot $rec.Path
    if ($rec.Kind -eq 'file') {
        Install-OwnedFile $src $dest
    } elseif ($rec.Kind -eq 'tree') {
        Install-OwnedTree $src $dest
    } else {
        Die "invalid kind in manifest: $($rec.Kind)"
    }
    $cursorCount++
}

if (-not (Test-Path -LiteralPath $ScaffoldRoot)) {
    New-Item -ItemType Directory -Path $ScaffoldRoot -Force | Out-Null
}

foreach ($rec in Get-ManifestRecords) {
    if ($rec.Scope -ne 'scaffold') { continue }
    if ($rec.Path -eq 'tasks' -or $rec.Path.StartsWith('tasks\')) {
        Die "manifest must not reference tasks/: $($rec.Path)"
    }
    $src = Join-Path $PayloadScaffold $rec.Path
    $dest = Join-Path $ScaffoldRoot $rec.Path
    Remove-OwnedPath $rec.Kind $dest
    if ($rec.Kind -eq 'file') {
        Install-OwnedFile $src $dest
    } elseif ($rec.Kind -eq 'tree') {
        Install-OwnedTree $src $dest
    } else {
        Die "invalid kind in manifest: $($rec.Kind)"
    }
    $scaffoldCount++
}

Write-Output 'X-Workflow install complete'
Write-Output "  mode:          $Mode"
Write-Output "  cursor root:   $CursorRoot"
Write-Output "  scaffold:      $ScaffoldRoot"
Write-Output "  cursor items:  $cursorCount"
Write-Output "  scaffold items:$scaffoldCount"
if ($CleanOtherMode) {
    Write-Output "  cleaned other: $OtherCursorRoot (owned files only)"
}
Write-Output 'Reload Cursor to pick up agents, skills, commands, and rules.'
exit 0
