#!/usr/bin/env bash
# Restart the current Pi session with a fresh sandbox profile.
# The replacement is created by the Rex server (outside Pi's sandbox), then
# the old block is closed so the old Pi process exits.
set -euo pipefail

dry_run=false
if [ "${1:-}" = "--dry-run" ]; then
  dry_run=true
elif [ "${1:-}" = "-h" ] || [ "${1:-}" = "--help" ]; then
  echo "Usage: restart-pi.sh [--dry-run]"
  exit 0
fi

# Prefer the CLI bundled with Rex; fall back to PATH.
if [ -n "${REX_BIN_DIR:-}" ] && [ -x "$REX_BIN_DIR/rex" ]; then
  rex="$REX_BIN_DIR/rex"
elif command -v rex >/dev/null 2>&1; then
  rex="$(command -v rex)"
else
  echo "restart-pi: rex CLI not found" >&2
  exit 1
fi

# Identify the current Rex block.
block="${REX_BLOCK:-}"
if [ -z "$block" ]; then
  block="$("$rex" whoami --json | jq -er '.block_id')"
fi

# Find the Pi session ID: inherited env first, then Pi's resume record.
session_id="${PI_SESSION_ID:-}"
if [ -z "$session_id" ]; then
  session_id="$("$rex" block call -b "$block" program_resume_records \
    | jq -er '.records[] | select(.chosen == true) | .command as $cmd
              | ($cmd | index("--session")) as $i
              | select($i != null) | $cmd[$i + 1]')"
fi
if [ -z "$session_id" ]; then
  echo "restart-pi: could not determine Pi session ID" >&2
  exit 1
fi

# Preserve the current working directory and block label.
cwd="$("$rex" block call -b "$block" process \
  | jq -r '.child.cwd // .foreground.cwd // empty')"
cwd="${cwd:-$PWD}"
label="$("$rex" block inspect "$block" --json | jq -r '.block.label // "pi"')"

if $dry_run; then
  printf 'block=%s\nsession=%s\ncwd=%s\nlabel=%s\n' \
    "$block" "$session_id" "$cwd" "$label"
  printf 'command=%q\n' "$rex"
  printf 'args=split -b %q --split=right --ratio 50 --focus --cwd %q --label %q --json -- pi --session %q\n' \
    "$block" "$cwd" "$label" "$session_id"
  exit 0
fi

# Create the replacement beside the current block (same window/layer).
created="$("$rex" split -b "$block" --split=right --ratio 50 --focus \
  --cwd "$cwd" --label "$label" --json -- pi --session "$session_id")"
new_block="$(printf '%s' "$created" | jq -er '.block_ids[0]')"
if [ -z "$new_block" ]; then
  echo "restart-pi: failed to create replacement Pi block" >&2
  exit 1
fi

# Closing the old block kills the old Pi process (and this script).
"$rex" block close "$block" >/dev/null
