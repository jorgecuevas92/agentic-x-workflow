#!/bin/sh
# X-Workflow installer — POSIX.1-2017 Shell Command Language
# Invoke as: sh ./install.sh [--mode global|project] [--target <dir>] ...
set -eu

usage() {
  printf '%s\n' "Usage: sh ./install.sh [options]" >&2
  printf '%s\n' "  --mode global|project   Install mode (default: global)" >&2
  printf '%s\n' "                          global = editor assets to HOME; no project scaffold" >&2
  printf '%s\n' "                          project = editor assets + scaffold into target" >&2
  printf '%s\n' "  --target <dir>          Project directory (default: cwd in project mode)" >&2
  printf '%s\n' "                          In global mode it is optional; omit it and the scaffold" >&2
  printf '%s\n' "                          is created on first use by the workflow itself." >&2
  printf '%s\n' "                          (xwf-ensure-scaffold copies its bundled payload.)" >&2
  printf '%s\n' "  --with-scaffold         Global mode: also install scaffold into target" >&2
  printf '%s\n' "  --package-root <dir>    Packaging repo root (default: this script's directory)" >&2
  printf '%s\n' "  --editors cursor|zed|both Targets to install (default: cursor)" >&2
  printf '%s\n' "  --clean-other-mode      Also remove owned files from the unused root" >&2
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
TARGET_SET=0
PACKAGE_ROOT=
EDITORS=cursor
CLEAN_OTHER=0
WITH_SCAFFOLD=0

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
      TARGET_SET=1
      shift 2
      ;;
    --package-root)
      [ $# -ge 2 ] || die "--package-root requires an argument"
      PACKAGE_ROOT=$2
      shift 2
      ;;
    --editors)
      [ $# -ge 2 ] || die "--editors requires an argument"
      EDITORS=$2
      shift 2
      ;;
    --with-scaffold)
      WITH_SCAFFOLD=1
      shift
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

case $EDITORS in
  cursor|zed|both) ;;
  *) die "invalid --editors '$EDITORS' (expected cursor, zed, or both)" ;;
esac

WANT_CURSOR=0
WANT_ZED=0
case $EDITORS in
  cursor) WANT_CURSOR=1 ;;
  zed)    WANT_ZED=1 ;;
  both)   WANT_CURSOR=1; WANT_ZED=1 ;;
esac

SCRIPT_DIR=$(abs_dir "$(dirname -- "$0")")
if [ -z "$PACKAGE_ROOT" ]; then
  PACKAGE_ROOT=$SCRIPT_DIR
else
  PACKAGE_ROOT=$(abs_dir "$PACKAGE_ROOT")
fi

# In global mode the target is optional: the scaffold is created lazily by the
# workflow on first use, so installing from the packaging repo is safe.
if [ "$TARGET_SET" -eq 1 ]; then
  TARGET=$(abs_dir "$TARGET")
else
  TARGET=
fi

# Project mode always needs a target; default it to cwd there.
if [ "$MODE" = project ] && [ -z "$TARGET" ]; then
  TARGET=$(pwd)
fi

case $MODE in
  global)
    CURSOR_ROOT=$HOME/.cursor
    if [ -n "$TARGET" ]; then OTHER_CURSOR_ROOT=$TARGET/.cursor; else OTHER_CURSOR_ROOT=; fi
    ;;
  project)
    CURSOR_ROOT=$TARGET/.cursor
    OTHER_CURSOR_ROOT=$HOME/.cursor
    ;;
esac

ZED_ROOT=
OTHER_ZED_ROOT=
if [ "$WANT_ZED" -eq 1 ]; then
  case $MODE in
    global)
      ZED_ROOT=$HOME/.agents
      if [ -n "$TARGET" ]; then OTHER_ZED_ROOT=$TARGET/.agents; else OTHER_ZED_ROOT=; fi
      ;;
    project)
      ZED_ROOT=$TARGET/.agents
      OTHER_ZED_ROOT=$HOME/.agents
      ;;
  esac
fi

# Scaffold is installed only when a target is known. In global mode without
# --target it is deferred to first use, where the xwf-ensure-scaffold skill
# creates it by copying the payload bundled inside its own directory.
INSTALL_SCAFFOLD=0
if [ "$MODE" = project ]; then
  INSTALL_SCAFFOLD=1
elif [ -n "$TARGET" ] && [ "$WITH_SCAFFOLD" -eq 1 ]; then
  INSTALL_SCAFFOLD=1
fi

SCAFFOLD_ROOT=
if [ "$INSTALL_SCAFFOLD" -eq 1 ]; then
  SCAFFOLD_ROOT=$TARGET/workflows/x-workflow
fi

MANIFEST=$PACKAGE_ROOT/payload/manifest.txt
PAYLOAD_CURSOR=$PACKAGE_ROOT/payload/cursor
PAYLOAD_ZED=$PACKAGE_ROOT/payload/zed
PAYLOAD_SCAFFOLD=$PACKAGE_ROOT/payload/workflows/x-workflow

# Validate package layout before any writes.
[ -f "$MANIFEST" ] || die "missing package file: $MANIFEST"
[ -d "$PAYLOAD_SCAFFOLD" ] || die "missing package directory: $PAYLOAD_SCAFFOLD"
if [ "$WANT_CURSOR" -eq 1 ]; then
  [ -d "$PAYLOAD_CURSOR" ] || die "missing package directory: $PAYLOAD_CURSOR"
  [ -d "$PAYLOAD_CURSOR/agents" ] || die "missing package directory: $PAYLOAD_CURSOR/agents"
  [ -d "$PAYLOAD_CURSOR/commands" ] || die "missing package directory: $PAYLOAD_CURSOR/commands"
  [ -d "$PAYLOAD_CURSOR/rules" ] || die "missing package directory: $PAYLOAD_CURSOR/rules"
  [ -d "$PAYLOAD_CURSOR/skills/x-workflow" ] || die "missing package directory: $PAYLOAD_CURSOR/skills/x-workflow"
fi
if [ "$WANT_ZED" -eq 1 ]; then
  [ -d "$PAYLOAD_ZED" ] || die "missing package directory: $PAYLOAD_ZED"
  [ -f "$PAYLOAD_ZED/AGENTS.md" ] || die "missing package file: $PAYLOAD_ZED/AGENTS.md"
  [ -d "$PAYLOAD_ZED/agents" ] || die "missing package directory: $PAYLOAD_ZED/agents"
  [ -d "$PAYLOAD_ZED/commands" ] || die "missing package directory: $PAYLOAD_ZED/commands"
  [ -d "$PAYLOAD_ZED/skills" ] || die "missing package directory: $PAYLOAD_ZED/skills"
fi
[ -d "$PAYLOAD_SCAFFOLD/templates" ] || die "missing package directory: $PAYLOAD_SCAFFOLD/templates"
[ -f "$PAYLOAD_SCAFFOLD/bootstrap-task.sh" ] || die "missing package file: $PAYLOAD_SCAFFOLD/bootstrap-task.sh"
[ -f "$PAYLOAD_SCAFFOLD/bootstrap-task.ps1" ] || die "missing package file: $PAYLOAD_SCAFFOLD/bootstrap-task.ps1"
[ -f "$PAYLOAD_SCAFFOLD/state.schema.json" ] || die "missing package file: $PAYLOAD_SCAFFOLD/state.schema.json"

# Writability checks before destructive clean.
if [ "$INSTALL_SCAFFOLD" -eq 1 ]; then
  [ -d "$TARGET" ] || die "target directory missing: $TARGET"
  [ -w "$TARGET" ] || die "target directory not writable: $TARGET"
fi
if [ "$WANT_CURSOR" -eq 1 ]; then
  if [ -e "$CURSOR_ROOT" ]; then
    [ -w "$CURSOR_ROOT" ] || die "cursor root not writable: $CURSOR_ROOT"
  else
    _cursor_parent=$(parent_of "$CURSOR_ROOT")
    [ -w "$_cursor_parent" ] || die "cannot create cursor root under: $_cursor_parent"
  fi
fi
if [ "$WANT_ZED" -eq 1 ]; then
  if [ -e "$ZED_ROOT" ]; then
    [ -w "$ZED_ROOT" ] || die "zed root not writable: $ZED_ROOT"
  else
    _zed_parent=$(parent_of "$ZED_ROOT")
    [ -w "$_zed_parent" ] || die "cannot create zed root under: $_zed_parent"
  fi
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

# Remove owned paths for one manifest scope under a root.
clean_scope_owned() {
  _scope=$1
  _root=$2
  while IFS=' ' read -r scope kind path; do
    # Skip blanks and comments
    case $scope in
      ''|\#*) continue ;;
    esac
    [ "$scope" = "$_scope" ] || continue
    case $kind in
      file|tree) ;;
      *) die "invalid kind in manifest: $kind" ;;
    esac
    [ -n "$path" ] || die "missing path in manifest $_scope record"
    remove_path "$kind" "$_root/$path"
  done < "$MANIFEST"
}

CURSOR_COUNT=0
ZED_COUNT=0
SCAFFOLD_COUNT=0

# Optional: clean owned files from the unused root only.
if [ "$CLEAN_OTHER" -eq 1 ]; then
  if [ "$WANT_CURSOR" -eq 1 ] && [ -d "$OTHER_CURSOR_ROOT" ]; then
    clean_scope_owned cursor "$OTHER_CURSOR_ROOT"
  fi
  if [ "$WANT_ZED" -eq 1 ] && [ -d "$OTHER_ZED_ROOT" ]; then
    clean_scope_owned zed "$OTHER_ZED_ROOT"
  fi
fi

if [ "$WANT_CURSOR" -eq 1 ]; then
  # Clean owned Cursor paths at the selected root, then install.
  mkdir -p -- "$CURSOR_ROOT"
  clean_scope_owned cursor "$CURSOR_ROOT"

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
fi

if [ "$WANT_ZED" -eq 1 ]; then
  # Clean owned Zed paths at the selected root, then install.
  mkdir -p -- "$ZED_ROOT"
  clean_scope_owned zed "$ZED_ROOT"

  while IFS=' ' read -r scope kind path; do
    case $scope in
      ''|\#*) continue ;;
    esac
    [ "$scope" = zed ] || continue
    case $kind in
      file)
        install_file "$PAYLOAD_ZED/$path" "$ZED_ROOT/$path"
        ZED_COUNT=$((ZED_COUNT + 1))
        ;;
      tree)
        install_tree "$PAYLOAD_ZED/$path" "$ZED_ROOT/$path"
        ZED_COUNT=$((ZED_COUNT + 1))
        ;;
      *)
        die "invalid kind in manifest: $kind"
        ;;
    esac
  done < "$MANIFEST"
fi

# Scaffold: clean owned paths then install. Never touch tasks/.
if [ "$INSTALL_SCAFFOLD" -eq 1 ]; then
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
fi

printf '%s\n' "X-Workflow install complete"
printf '%s\n' "  mode:          $MODE"
if [ "$WANT_CURSOR" -eq 1 ]; then
  printf '%s\n' "  cursor root:   $CURSOR_ROOT"
fi
if [ "$WANT_ZED" -eq 1 ]; then
  printf '%s\n' "  zed root:     $ZED_ROOT"
fi
if [ "$INSTALL_SCAFFOLD" -eq 1 ]; then
  printf '%s\n' "  scaffold:      $SCAFFOLD_ROOT"
else
  printf '%s\n' "  scaffold:      deferred (created on first use in your project)"
fi
if [ "$WANT_CURSOR" -eq 1 ]; then
  printf '%s\n' "  cursor items:  $CURSOR_COUNT"
fi
if [ "$WANT_ZED" -eq 1 ]; then
  printf '%s\n' "  zed items:    $ZED_COUNT"
fi
printf '%s\n' "  scaffold items:$SCAFFOLD_COUNT"
if [ "$CLEAN_OTHER" -eq 1 ]; then
  if [ "$WANT_CURSOR" -eq 1 ]; then
    printf '%s\n' "  cleaned other: $OTHER_CURSOR_ROOT (owned files only)"
  fi
  if [ "$WANT_ZED" -eq 1 ]; then
    printf '%s\n' "  cleaned other: $OTHER_ZED_ROOT (owned files only)"
  fi
fi
if [ "$WANT_CURSOR" -eq 1 ]; then
  printf '%s\n' "Reload Cursor to pick up agents, skills, commands, and rules."
fi
if [ "$WANT_ZED" -eq 1 ]; then
  printf '%s\n' "Zed picks up new skills on the next conversation — no reload needed."
fi
exit 0
