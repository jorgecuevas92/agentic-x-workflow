# X-Workflow installer — PowerShell
# Usage: .\install.ps1 [-Mode global|project] [-Target <dir>] [-PackageRoot <dir>] [-Edit cursor|zed|both] [-CleanOtherMode]
[CmdletBinding()]
param(
    [ValidateSet('global', 'project')]
    [string]$Mode = 'global',

    [string]$Target = '',

    [string]$PackageRoot = '',

    [ValidateSet('cursor', 'zed', 'both')]
    [string]$Edit = 'cursor',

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

$wantCursor = $Edit -in @('cursor', 'both')
$wantZed = $Edit -in @('zed', 'both')

if ($Mode -eq 'global') {
    $CursorRoot = Join-Path $env:USERPROFILE '.cursor'
    $OtherCursorRoot = Join-Path $Target '.cursor'
    $ZedRoot = Join-Path $env:USERPROFILE '.agents'
    $OtherZedRoot = Join-Path $Target '.agents'
} else {
    $CursorRoot = Join-Path $Target '.cursor'
    $OtherCursorRoot = Join-Path $env:USERPROFILE '.cursor'
    $ZedRoot = Join-Path $Target '.agents'
    $OtherZedRoot = Join-Path $env:USERPROFILE '.agents'
}

$ScaffoldRoot = Join-Path $Target 'workflows\x-workflow'
$Manifest = Join-Path $PackageRoot 'payload\manifest.txt'
$PayloadCursor = Join-Path $PackageRoot 'payload\cursor'
$PayloadZed = Join-Path $PackageRoot 'payload\zed'
$PayloadScaffold = Join-Path $PackageRoot 'payload\workflows\x-workflow'

if (-not (Test-Path -LiteralPath $Manifest -PathType Leaf)) { Die "missing package file: $Manifest" }
if (-not (Test-Path -LiteralPath $PayloadScaffold -PathType Container)) { Die "missing package directory: $PayloadScaffold" }
if ($wantCursor) {
    if (-not (Test-Path -LiteralPath $PayloadCursor -PathType Container)) { Die "missing package directory: $PayloadCursor" }
    if (-not (Test-Path -LiteralPath (Join-Path $PayloadCursor 'agents') -PathType Container)) { Die "missing package directory: agents" }
    if (-not (Test-Path -LiteralPath (Join-Path $PayloadCursor 'commands') -PathType Container)) { Die "missing package directory: commands" }
    if (-not (Test-Path -LiteralPath (Join-Path $PayloadCursor 'rules') -PathType Container)) { Die "missing package directory: rules" }
    if (-not (Test-Path -LiteralPath (Join-Path $PayloadCursor 'skills\x-workflow') -PathType Container)) { Die "missing package directory: skills/x-workflow" }
}
if ($wantZed) {
    if (-not (Test-Path -LiteralPath $PayloadZed -PathType Container)) { Die "missing package directory: $PayloadZed" }
    if (-not (Test-Path -LiteralPath (Join-Path $PayloadZed 'AGENTS.md') -PathType Leaf)) { Die "missing package file: AGENTS.md" }
    if (-not (Test-Path -LiteralPath (Join-Path $PayloadZed 'agents') -PathType Container)) { Die "missing package directory: agents" }
    if (-not (Test-Path -LiteralPath (Join-Path $PayloadZed 'commands') -PathType Container)) { Die "missing package directory: commands" }
    if (-not (Test-Path -LiteralPath (Join-Path $PayloadZed 'skills') -PathType Container)) { Die "missing package directory: skills" }
}
if (-not (Test-Path -LiteralPath (Join-Path $PayloadScaffold 'templates') -PathType Container)) { Die "missing package directory: templates" }
if (-not (Test-Path -LiteralPath (Join-Path $PayloadScaffold 'bootstrap-task.sh') -PathType Leaf)) { Die "missing package file: bootstrap-task.sh" }
if (-not (Test-Path -LiteralPath (Join-Path $PayloadScaffold 'bootstrap-task.ps1') -PathType Leaf)) { Die "missing package file: bootstrap-task.ps1" }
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

function Clear-Owned([string]$Scope, [string]$Root) {
    foreach ($rec in Get-ManifestRecords) {
        if ($rec.Scope -ne $Scope) { continue }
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

$cursorCount = 0
$zedCount = 0
$scaffoldCount = 0

if ($CleanOtherMode) {
    if ($wantCursor -and (Test-Path -LiteralPath $OtherCursorRoot -PathType Container)) {
        Clear-Owned 'cursor' $OtherCursorRoot
    }
    if ($wantZed -and (Test-Path -LiteralPath $OtherZedRoot -PathType Container)) {
        Clear-Owned 'zed' $OtherZedRoot
    }
}

if ($wantCursor) {
    if (-not (Test-Path -LiteralPath $CursorRoot)) {
        New-Item -ItemType Directory -Path $CursorRoot -Force | Out-Null
    }
    Clear-Owned 'cursor' $CursorRoot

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
}

if ($wantZed) {
    if (-not (Test-Path -LiteralPath $ZedRoot)) {
        New-Item -ItemType Directory -Path $ZedRoot -Force | Out-Null
    }
    Clear-Owned 'zed' $ZedRoot

    foreach ($rec in Get-ManifestRecords) {
        if ($rec.Scope -ne 'zed') { continue }
        $src = Join-Path $PayloadZed $rec.Path
        $dest = Join-Path $ZedRoot $rec.Path
        if ($rec.Kind -eq 'file') {
            Install-OwnedFile $src $dest
        } elseif ($rec.Kind -eq 'tree') {
            Install-OwnedTree $src $dest
        } else {
            Die "invalid kind in manifest: $($rec.Kind)"
        }
        $zedCount++
    }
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
if ($wantCursor) { Write-Output "  cursor root:   $CursorRoot" }
if ($wantZed) { Write-Output "  zed root:     $ZedRoot" }
Write-Output "  scaffold:      $ScaffoldRoot"
if ($wantCursor) { Write-Output "  cursor items:  $cursorCount" }
if ($wantZed) { Write-Output "  zed items:    $zedCount" }
Write-Output "  scaffold items:$scaffoldCount"
if ($CleanOtherMode) {
    if ($wantCursor) { Write-Output "  cleaned other: $OtherCursorRoot (owned files only)" }
    if ($wantZed) { Write-Output "  cleaned other: $OtherZedRoot (owned files only)" }
}
if ($wantCursor) {
    Write-Output 'Reload Cursor to pick up agents, skills, commands, and rules.'
}
if ($wantZed) {
    Write-Output 'Zed picks up new skills on the next conversation — no reload needed.'
}
exit 0
