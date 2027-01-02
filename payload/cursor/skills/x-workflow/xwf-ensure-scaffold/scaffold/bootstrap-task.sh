#!/bin/sh
# Bootstrap a new X-Workflow task directory with initial state.json and approvals folder.
# POSIX.1-2017 Shell Command Language — no runtime dependencies beyond /bin/sh, mkdir, date, sed.
#
# Usage:
#   sh workflows/x-workflow/bootstrap-task.sh <task-slug> [problem-hint]
#
# Example:
#   sh workflows/x-workflow/bootstrap-task.sh playback-skips-at-140bpm "skips notes above 140 BPM"

set -eu

usage() {
  printf '%s\n' "Usage: sh bootstrap-task.sh <task-slug> [problem-hint]" >&2
  printf '%s\n' "  task-slug must be kebab-case, e.g. playback-skips-at-140bpm" >&2
}

die() {
  printf '%s\n' "error: $*" >&2
  exit 1
}

# RFC 3339 UTC timestamp. GNU date supports -u; BSD/macOS does not, so fall back
# to the TZ=UTC prefix form which both accept.
now_iso() {
  _ts=$(date -u +%Y-%m-%dT%H:%M:%SZ 2>/dev/null) || _ts=''
  if [ -z "$_ts" ]; then
    _ts=$(TZ=UTC date +%Y-%m-%dT%H:%M:%SZ 2>/dev/null) || _ts=''
  fi
  [ -n "$_ts" ] || die "could not determine current UTC time"
  printf '%s' "$_ts"
}

# Emit a JSON string literal including quotes, or the bare null when input is empty.
json_string_or_null() {
  if [ -z "$1" ]; then
    printf 'null'
  else
    # Escape backslash first, then double quote; wrap in quotes.
    printf '"%s"' "$(printf '%s' "$1" | sed -e 's/\\/\\\\/g' -e 's/"/\\"/g')"
  fi
}

SCRIPT_DIR=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
TASKS_DIR=$SCRIPT_DIR/tasks

SLUG=${1-}
if [ -z "$SLUG" ]; then
  usage
  exit 1
fi
shift

# Validate against the schema pattern ^[a-z0-9]+(-[a-z0-9]+)*$ using POSIX
# character classes — [!a-z0-9] is locale-dependent and would reject hyphens.
case $SLUG in
  *[![:lower:][:digit:]-]*)
    usage
    die "task-slug must be kebab-case (lowercase letters, digits, single hyphens): $SLUG"
    ;;
esac

# Reject leading, trailing, and consecutive hyphens without relying on regex extensions.
_first=$(printf '%s' "$SLUG" | cut -c1)
_last=$(printf '%s' "$SLUG" | rev | cut -c1)
[ "$_first" != '-' ] || { usage; die "task-slug must not start with a hyphen: $SLUG"; }
[ "$_last" != '-' ] || { usage; die "task-slug must not end with a hyphen: $SLUG"; }
case $SLUG in *--*) { usage; die "task-slug must not contain consecutive hyphens: $SLUG"; } ;; esac

TASK_DIR=$TASKS_DIR/$SLUG
APPROVALS_DIR=$TASK_DIR/approvals

[ -e "$TASK_DIR" ] && die "task already exists: workflows/x-workflow/tasks/$SLUG/"

NOW=$(now_iso)
HINT_JSON=null
NOTE_FIELD=
PROBLEM_HINT=
for _arg in "$@"; do
  if [ -z "$PROBLEM_HINT" ]; then
    PROBLEM_HINT=$_arg
  else
    PROBLEM_HINT="$PROBLEM_HINT $_arg"
  fi
done

if [ -n "$PROBLEM_HINT" ]; then
  HINT_JSON=$(json_string_or_null "$PROBLEM_HINT")
  NOTE_FIELD=", \"note\": $HINT_JSON"
fi

mkdir -p -- "$APPROVALS_DIR" || die "could not create: $APPROVALS_DIR"

# Pipeline entries 01-12 are agents; 13-14 are skills. Entry 10 is conditional on prototypeRequired.
cat > "$TASK_DIR/state.json" <<EOF
{
  "taskId": "$SLUG",
  "taskSlug": "$SLUG",
  "threadId": "chat-$SLUG",
  "createdAt": "$NOW",
  "updatedAt": "$NOW",
  "status": "active",
  "currentAgent": "observer",
  "nextAgent": "data-gatherer",
  "problemHint": $HINT_JSON,
  "prototypeRequired": null,
  "prototypeReason": null,
  "pipeline": [
    { "id": "01", "agent": "observer", "artifact": "01-observation.md", "type": "agent", "status": "running", "approved": false, "approvedAt": null, "approvedBy": null },
    { "id": "02", "agent": "data-gatherer", "artifact": "02-evidence.md", "type": "agent", "status": "pending", "approved": false, "approvedAt": null, "approvedBy": null },
    { "id": "03", "agent": "analyst", "artifact": "03-analysis.md", "type": "agent", "status": "pending", "approved": false, "approvedAt": null, "approvedBy": null },
    { "id": "04", "agent": "hypothesizer", "artifact": "04-hypotheses.md", "type": "agent", "status": "pending", "approved": false, "approvedAt": null, "approvedBy": null },
    { "id": "05", "agent": "experiment-designer", "artifact": "05-experiments.md", "type": "agent", "status": "pending", "approved": false, "approvedAt": null, "approvedBy": null },
    { "id": "06", "agent": "problem-definer", "artifact": "06-problem.md", "type": "agent", "status": "pending", "approved": false, "approvedAt": null, "approvedBy": null },
    { "id": "07", "agent": "researcher", "artifact": "07-research.md", "type": "agent", "status": "pending", "approved": false, "approvedAt": null, "approvedBy": null },
    { "id": "08", "agent": "brainstormer", "artifact": "08-ideas.md", "type": "agent", "status": "pending", "approved": false, "approvedAt": null, "approvedBy": null },
    { "id": "09", "agent": "modeler", "artifact": "09-model.md", "type": "agent", "status": "pending", "approved": false, "approvedAt": null, "approvedBy": null },
    { "id": "10", "agent": "prototyper", "artifact": "10-prototype.md", "type": "agent", "skipIf": "!prototypeRequired", "status": "pending", "approved": false, "approvedAt": null, "approvedBy": null },
    { "id": "11", "agent": "spec-author", "artifact": "11-spec.md", "type": "agent", "status": "pending", "approved": false, "approvedAt": null, "approvedBy": null },
    { "id": "12", "agent": "implementer", "artifact": "12-journal.md", "type": "agent", "status": "pending", "approved": false, "approvedAt": null, "approvedBy": null },
    { "id": "13", "agent": "validate-results", "artifact": "13-validation.md", "type": "skill", "status": "pending", "approved": false, "approvedAt": null, "approvedBy": null },
    { "id": "14", "agent": "write-retrospective", "artifact": "14-retrospective.md", "type": "skill", "status": "pending", "approved": false, "approvedAt": null, "approvedBy": null }
  ],
  "regressions": [],
  "history": [
    { "at": "$NOW", "agent": "conductor", "action": "task_created"$NOTE_FIELD },
    { "at": "$NOW", "agent": "observer", "action": "agent_started" }
  ]
}
EOF

printf '%s\n' "Created task: workflows/x-workflow/tasks/$SLUG/"
printf '%s\n' "  state.json initialized"
printf '%s\n' "  approvals/ created"
printf '%s\n' "  First agent: observer (01)"
if [ -n "$PROBLEM_HINT" ]; then
  printf '%s\n' "  Problem hint: $PROBLEM_HINT"
fi
exit 0