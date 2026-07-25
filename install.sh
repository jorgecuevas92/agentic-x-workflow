#!/bin/sh
# X-Workflow installer — POSIX.1-2017 Shell Command Language
# Invoke as: sh ./install.sh [--mode global|project] [--target <dir>] ...
set -eu

usage() {
  printf '%s\n' "Usage: sh ./install.sh [options]" >&2
  printf '%s\n' "  --mode global|project   Cursor install mode (default: global)" >&2
  printf '%s\n' "  --target <dir>          Project directory for scaffold / project .cursor (default: cwd)" >&2
  printf '%s\n' "  --package-root <dir>    Packaging repo root (default: this script's directory)" >&2
  printf '%s\n' "  --clean-other-mode      Also remove owned Cursor files from the unused root" >&2
  printf '%s\n' "  -h, --help              Show this help" >&2
}

die() {
  printf '%s\n' "error: $*" >&2
  exit 1
}

# Resolve absolute path of an existing directory (no readlink -f).
abs_dir() {
  _d=$1
  [ -d "$_d" ] || die "not a directory: $_d"
  (CDPATH= cd -- "$_d" && pwd)
}

# Parent directory of a path (POSIX dirname).
parent_of() {
  dirname -- "$1"
}

MODE=global
TARGET=
PACKAGE_ROOT=
CLEAN_OTHER=0

while [ $# -gt 0 ]; do
  case $1 in
    --mode)
      [ $# -ge 2 ] || die "--mode requires an argument"
      MODE=$2
      shift 2
      ;;
    --target)
      [ $# -ge 2 ] || die "--target requires an argument"
      TARGET=$2
      shift 2
      ;;
    --package-root)
      [ $# -ge 2 ] || die "--package-root requires an argument"
      PACKAGE_ROOT=$2
      shift 2
      ;;
    --clean-other-mode)
      CLEAN_OTHER=1
      shift
      ;;
    -h|--help)
      usage
      exit 0
      ;;
    *)
      usage
      die "unknown option: $1"
      ;;
  esac
done

case $MODE in
  global|project) ;;
  *) die "invalid --mode '$MODE' (expected global or project)" ;;
esac

SCRIPT_DIR=$(abs_dir "$(dirname -- "$0")")
if [ -z "$PACKAGE_ROOT" ]; then
  PACKAGE_ROOT=$SCRIPT_DIR
else
  PACKAGE_ROOT=$(abs_dir "$PACKAGE_ROOT")
fi

if [ -z "$TARGET" ]; then
  TARGET=$(pwd)
else
  TARGET=$(abs_dir "$TARGET")
fi

case $MODE in
  global)
    CURSOR_ROOT=$HOME/.cursor
    OTHER_CURSOR_ROOT=$TARGET/.cursor
    ;;
  project)
    CURSOR_ROOT=$TARGET/.cursor
    OTHER_CURSOR_ROOT=$HOME/.cursor
    ;;
esac

SCAFFOLD_ROOT=$TARGET/workflows/x-workflow
MANIFEST=$PACKAGE_ROOT/payload/manifest.txt
PAYLOAD_CURSOR=$PACKAGE_ROOT/payload/cursor
PAYLOAD_SCAFFOLD=$PACKAGE_ROOT/payload/workflows/x-workflow

# Validate package layout before any writes.
[ -f "$MANIFEST" ] || die "missing package file: $MANIFEST"
[ -d "$PAYLOAD_CURSOR" ] || die "missing package directory: $PAYLOAD_CURSOR"
[ -d "$PAYLOAD_SCAFFOLD" ] || die "missing package directory: $PAYLOAD_SCAFFOLD"
[ -d "$PAYLOAD_CURSOR/agents" ] || die "missing package directory: $PAYLOAD_CURSOR/agents"
[ -d "$PAYLOAD_CURSOR/commands" ] || die "missing package directory: $PAYLOAD_CURSOR/commands"
[ -d "$PAYLOAD_CURSOR/rules" ] || die "missing package directory: $PAYLOAD_CURSOR/rules"
[ -d "$PAYLOAD_CURSOR/skills/x-workflow" ] || die "missing package directory: $PAYLOAD_CURSOR/skills/x-workflow"
[ -d "$PAYLOAD_SCAFFOLD/templates" ] || die "missing package directory: $PAYLOAD_SCAFFOLD/templates"
[ -f "$PAYLOAD_SCAFFOLD/bootstrap-task.mjs" ] || die "missing package file: $PAYLOAD_SCAFFOLD/bootstrap-task.mjs"
[ -f "$PAYLOAD_SCAFFOLD/state.schema.json" ] || die "missing package file: $PAYLOAD_SCAFFOLD/state.schema.json"

# Writability checks before destructive clean.
[ -d "$TARGET" ] || die "target directory missing: $TARGET"
[ -w "$TARGET" ] || die "target directory not writable: $TARGET"
if [ -e "$CURSOR_ROOT" ]; then
  [ -w "$CURSOR_ROOT" ] || die "cursor root not writable: $CURSOR_ROOT"
else
  _cursor_parent=$(parent_of "$CURSOR_ROOT")
  [ -w "$_cursor_parent" ] || die "cannot create cursor root under: $_cursor_parent"
fi

remove_path() {
  _kind=$1
  _dest=$2
  if [ -e "$_dest" ] || [ -L "$_dest" ]; then
    case $_kind in
      file) rm -f -- "$_dest" ;;
      tree) rm -rf -- "$_dest" ;;
      *) die "invalid kind: $_kind" ;;
    esac
  fi
}

install_file() {
  _src=$1
  _dest=$2
  [ -f "$_src" ] || die "missing payload file: $_src"
  mkdir -p -- "$(parent_of "$_dest")"
  cp -p -- "$_src" "$_dest"
}

install_tree() {
  _src=$1
  _dest=$2
  [ -d "$_src" ] || die "missing payload directory: $_src"
  mkdir -p -- "$(parent_of "$_dest")"
  cp -R -- "$_src" "$_dest"
}

clean_cursor_owned() {
  _root=$1
  while IFS=' ' read -r scope kind path; do
    # Skip blanks and comments
    case $scope in
      ''|\#*) continue ;;
    esac
    [ "$scope" = cursor ] || continue
    case $kind in
      file|tree) ;;
      *) die "invalid kind in manifest: $kind" ;;
    esac
    [ -n "$path" ] || die "missing path in manifest cursor record"
    remove_path "$kind" "$_root/$path"
  done < "$MANIFEST"
}

CURSOR_COUNT=0
SCAFFOLD_COUNT=0

# Optional: clean owned files from the unused Cursor root only.
if [ "$CLEAN_OTHER" -eq 1 ]; then
  if [ -d "$OTHER_CURSOR_ROOT" ]; then
    clean_cursor_owned "$OTHER_CURSOR_ROOT"
  fi
fi

# Clean owned Cursor paths at the selected root, then install.
mkdir -p -- "$CURSOR_ROOT"
clean_cursor_owned "$CURSOR_ROOT"

while IFS=' ' read -r scope kind path; do
  case $scope in
    ''|\#*) continue ;;
  esac
  [ "$scope" = cursor ] || continue
  case $kind in
    file)
      install_file "$PAYLOAD_CURSOR/$path" "$CURSOR_ROOT/$path"
      CURSOR_COUNT=$((CURSOR_COUNT + 1))
      ;;
    tree)
      install_tree "$PAYLOAD_CURSOR/$path" "$CURSOR_ROOT/$path"
      CURSOR_COUNT=$((CURSOR_COUNT + 1))
      ;;
    *)
      die "invalid kind in manifest: $kind"
      ;;
  esac
done < "$MANIFEST"

# Scaffold: clean owned paths then install. Never touch tasks/.
mkdir -p -- "$SCAFFOLD_ROOT"

while IFS=' ' read -r scope kind path; do
  case $scope in
    ''|\#*) continue ;;
  esac
  [ "$scope" = scaffold ] || continue
  case $path in
    tasks|tasks/*) die "manifest must not reference tasks/: $path" ;;
  esac
  case $kind in
    file)
      remove_path file "$SCAFFOLD_ROOT/$path"
      install_file "$PAYLOAD_SCAFFOLD/$path" "$SCAFFOLD_ROOT/$path"
      SCAFFOLD_COUNT=$((SCAFFOLD_COUNT + 1))
      ;;
    tree)
      remove_path tree "$SCAFFOLD_ROOT/$path"
      install_tree "$PAYLOAD_SCAFFOLD/$path" "$SCAFFOLD_ROOT/$path"
      SCAFFOLD_COUNT=$((SCAFFOLD_COUNT + 1))
      ;;
    *)
      die "invalid kind in manifest: $kind"
      ;;
  esac
done < "$MANIFEST"

printf '%s\n' "X-Workflow install complete"
printf '%s\n' "  mode:          $MODE"
printf '%s\n' "  cursor root:   $CURSOR_ROOT"
printf '%s\n' "  scaffold:      $SCAFFOLD_ROOT"
printf '%s\n' "  cursor items:  $CURSOR_COUNT"
printf '%s\n' "  scaffold items:$SCAFFOLD_COUNT"
if [ "$CLEAN_OTHER" -eq 1 ]; then
  printf '%s\n' "  cleaned other: $OTHER_CURSOR_ROOT (owned files only)"
fi
printf '%s\n' "Reload Cursor to pick up agents, skills, commands, and rules."
exit 0
