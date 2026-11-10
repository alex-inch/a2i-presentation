#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"

usage() {
  cat <<'EOF'
Usage: ./compile.sh <presentation-name|directory|file.typ> [html|pdf] [--no-export]

Examples:
  ./compile.sh supervision-meetings
  ./compile.sh supervision-meetings/nov_4.typ
  ./compile.sh personal-starter pdf
  ./compile.sh presentations/starter/starter.typ

HTML is the default. Builds go to output/<format>/ and work with either theme.
Master supervision builds also copy the HTML to the website at /supes/.
Use --no-export for a local build without updating the website checkout.
EOF
}

if [[ $# -eq 1 && ( "$1" == "--help" || "$1" == "-h" ) ]]; then
  usage
  exit 0
fi
if [[ $# -lt 1 ]]; then
  usage >&2
  exit 2
fi

SOURCE_PATH="$1"
shift
FORMAT=html
EXPORT_WEBSITE=true
for ARGUMENT in "$@"; do
  case "$ARGUMENT" in
    html|pdf) FORMAT="$ARGUMENT" ;;
    --no-export) EXPORT_WEBSITE=false ;;
    *) printf 'Unsupported option: %s\n' "$ARGUMENT" >&2; usage >&2; exit 2 ;;
  esac
done
case "$FORMAT" in
  html) COMPILER=touying ;;
  pdf) COMPILER=typst ;;
esac

if [[ ! -e "$SOURCE_PATH" ]]; then
  if [[ -e "$ROOT_DIR/presentations/$SOURCE_PATH" ]]; then
    SOURCE_PATH="$ROOT_DIR/presentations/$SOURCE_PATH"
  elif [[ -e "$ROOT_DIR/$SOURCE_PATH" ]]; then
    SOURCE_PATH="$ROOT_DIR/$SOURCE_PATH"
  else
    printf 'Presentation not found: %s\n' "$SOURCE_PATH" >&2
    exit 2
  fi
fi

if [[ -d "$SOURCE_PATH" ]]; then
  if [[ -f "$SOURCE_PATH/master.typ" ]]; then
    SOURCE_PATH="$SOURCE_PATH/master.typ"
  elif [[ -f "$SOURCE_PATH/starter.typ" ]]; then
    SOURCE_PATH="$SOURCE_PATH/starter.typ"
  else
    shopt -s nullglob
    SOURCES=("$SOURCE_PATH"/*.typ)
    if [[ ${#SOURCES[@]} -ne 1 ]]; then
      printf 'Specify a .typ file; %s contains %s candidates.\n' "$SOURCE_PATH" "${#SOURCES[@]}" >&2
      exit 2
    fi
    SOURCE_PATH="${SOURCES[0]}"
  fi
fi
if [[ ! -f "$SOURCE_PATH" || "$SOURCE_PATH" != *.typ ]]; then
  printf 'Expected a .typ file: %s\n' "$SOURCE_PATH" >&2
  exit 2
fi

SOURCE_DIR="$(cd -- "$(dirname -- "$SOURCE_PATH")" && pwd)"
SOURCE_FILE="$(basename -- "$SOURCE_PATH")"
SOURCE_PATH="$SOURCE_DIR/$SOURCE_FILE"
NAME="${SOURCE_FILE%.typ}"
if [[ "$NAME" == "master" || "$NAME" == "starter" ]]; then
  NAME="$(basename -- "$SOURCE_DIR")"
fi
OUTPUT_PATH="$ROOT_DIR/output/$FORMAT/$NAME.$FORMAT"
COMPILER_OPTIONS=(--root "$ROOT_DIR")

# Apply the shared theme when compiling an individual supervision meeting.
if [[ "$SOURCE_DIR" == "$ROOT_DIR/presentations/supervision-meetings" && "$SOURCE_FILE" != "master.typ" ]]; then
  SOURCE_PATH="$SOURCE_DIR/master.typ"
  if [[ "$FORMAT" == "html" ]]; then
    SYS_INPUTS="$(python3 -c 'import json, sys; print(json.dumps({"meeting": sys.argv[1]}))' "$SOURCE_FILE")"
    COMPILER_OPTIONS+=(--sys-inputs "$SYS_INPUTS")
  else
    COMPILER_OPTIONS+=(--input "meeting=$SOURCE_FILE")
  fi
fi

if ! command -v "$COMPILER" >/dev/null 2>&1; then
  printf 'Required command not found: %s\n' "$COMPILER" >&2
  exit 1
fi

mkdir -p -- "$(dirname -- "$OUTPUT_PATH")"
case "$FORMAT" in
  html)
    touying compile "$SOURCE_PATH" --output "$OUTPUT_PATH" "${COMPILER_OPTIONS[@]}"
    ;;
  pdf)
    typst compile "${COMPILER_OPTIONS[@]}" "$SOURCE_PATH" "$OUTPUT_PATH"
    ;;
esac
printf 'Built %s\n' "$OUTPUT_PATH"

if [[ "$EXPORT_WEBSITE" == true && "$SOURCE_DIR" == "$ROOT_DIR/presentations/supervision-meetings" && "$SOURCE_FILE" == "master.typ" ]]; then
  # The website always needs fresh HTML, including when the requested output is PDF.
  if [[ "$FORMAT" == "pdf" ]]; then
    HTML_OUTPUT="$ROOT_DIR/output/html/supervision-meetings.html"
    mkdir -p -- "$(dirname -- "$HTML_OUTPUT")"
    touying compile "$SOURCE_PATH" --root "$ROOT_DIR" --output "$HTML_OUTPUT"
    printf 'Built %s\n' "$HTML_OUTPUT"
  fi
  python3 "$ROOT_DIR/scripts/share.py"
fi
