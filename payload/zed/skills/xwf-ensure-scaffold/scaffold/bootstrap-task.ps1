# Bootstrap a new X-Workflow task directory with initial state.json and approvals folder.
# PowerShell — no runtime dependencies beyond PowerShell itself.
#
# Usage:
#   .\workflows\x-workflow\bootstrap-task.ps1 <task-slug> [problem-hint]
#
# Example:
#   .\workflows\x-workflow\bootstrap-task.ps1 playback-skips-at-140bpm "skips notes above 140 BPM"

[CmdletBinding()]
param(
    [Parameter(Position = 0, Mandatory)]
    [string]$TaskSlug,

    [Parameter(Position = 1, ValueFromRemainingArguments)]
    [string[]]$HintParts
)

$ErrorActionPreference = 'Stop'

function Die([string]$Message) {
    Write-Error "error: $Message"
    exit 1
}

# Mirror the schema pattern ^[a-z0-9]+(-[a-z0-9]+)*$ and reject hyphen edges/doubles.
if ($TaskSlug -notmatch '^[a-z0-9]+(-[a-z0-9]+)*$') {
    Die "task-slug must be kebab-case (lowercase letters, digits, single hyphens): $TaskSlug"
}

$ProblemHint = ''
if ($HintParts) {
    $ProblemHint = ($HintParts -join ' ').Trim()
}

$ScriptDir = Split-Path -Parent $MyInvocation.MyCommand.Path
$TasksDir = Join-Path $ScriptDir 'tasks'
$TaskDir = Join-Path $TasksDir $TaskSlug
$ApprovalsDir = Join-Path $TaskDir 'approvals'

if (Test-Path -LiteralPath $TaskDir) {
    Die "task already exists: workflows/x-workflow/tasks/$TaskSlug/"
}

$Now = [DateTime]::UtcNow.ToString('yyyy-MM-ddTHH:mm:ssZ')

$pipelineSpecs = @(
    @{ id = '01'; agent = 'observer';           artifact = '01-observation.md'; type = 'agent' },
    @{ id = '02'; agent = 'data-gatherer';      artifact = '02-evidence.md';    type = 'agent' },
    @{ id = '03'; agent = 'analyst';            artifact = '03-analysis.md';    type = 'agent' },
    @{ id = '04'; agent = 'hypothesizer';       artifact = '04-hypotheses.md';  type = 'agent' },
    @{ id = '05'; agent = 'experiment-designer';artifact = '05-experiments.md'; type = 'agent' },
    @{ id = '06'; agent = 'problem-definer';    artifact = '06-problem.md';     type = 'agent' },
    @{ id = '07'; agent = 'researcher';         artifact = '07-research.md';    type = 'agent' },
    @{ id = '08'; agent = 'brainstormer';       artifact = '08-ideas.md';       type = 'agent' },
    @{ id = '09'; agent = 'modeler';            artifact = '09-model.md';       type = 'agent' },
    @{ id = '10'; agent = 'prototyper';         artifact = '10-prototype.md';   type = 'agent'; skipIf = '!prototypeRequired' },
    @{ id = '11'; agent = 'spec-author';        artifact = '11-spec.md';        type = 'agent' },
    @{ id = '12'; agent = 'implementer';        artifact = '12-journal.md';     type = 'agent' },
    @{ id = '13'; agent = 'validate-results';   artifact = '13-validation.md';  type = 'skill' },
    @{ id = '14'; agent = 'write-retrospective';artifact = '14-retrospective.md'; type = 'skill' }
)

$pipeline = foreach ($spec in $pipelineSpecs) {
    $entry = [ordered]@{
        id         = $spec.id
        agent      = $spec.agent
        artifact   = $spec.artifact
        type       = $spec.type
    }
    if ($spec.ContainsKey('skipIf')) {
        $entry['skipIf'] = $spec.skipIf
    }
    # Entry 01 starts running; the rest are pending.
    $entry['status'] = $(if ($spec.id -eq '01') { 'running' } else { 'pending' })
    $entry['approved'] = $false
    $entry['approvedAt'] = $null
    $entry['approvedBy'] = $null
    [PSCustomObject]$entry
}

$historyEntry = [ordered]@{
    at     = $Now
    agent  = 'conductor'
    action = 'task_created'
}
if ($ProblemHint) {
    $historyEntry['note'] = $ProblemHint
}

$state = [ordered]@{
    taskId             = $TaskSlug
    taskSlug           = $TaskSlug
    threadId           = "chat-$TaskSlug"
    createdAt          = $Now
    updatedAt          = $Now
    status             = 'active'
    currentAgent       = 'observer'
    nextAgent          = 'data-gatherer'
    problemHint        = $(if ($ProblemHint) { $ProblemHint } else { $null })
    prototypeRequired  = $null
    prototypeReason    = $null
    pipeline           = @($pipeline)
    regressions        = @()
    history            = @(
        [PSCustomObject]$historyEntry,
        [PSCustomObject]@{ at = $Now; agent = 'observer'; action = 'agent_started' }
    )
}

New-Item -ItemType Directory -Path $ApprovalsDir -Force | Out-Null

$json = $state | ConvertTo-Json -Depth 10
Set-Content -LiteralPath (Join-Path $TaskDir 'state.json') -Value $json -Encoding UTF8 -NoNewline

Write-Output "Created task: workflows/x-workflow/tasks/$TaskSlug/"
Write-Output '  state.json initialized'
Write-Output '  approvals/ created'
Write-Output '  First agent: observer (01)'
if ($ProblemHint) {
    Write-Output "  Problem hint: $ProblemHint"
}
exit 0