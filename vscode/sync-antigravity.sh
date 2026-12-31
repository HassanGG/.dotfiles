#!/usr/bin/env bash
set -euo pipefail

REPLACE=0
SKIP_EXTENSIONS=0

for arg in "$@"; do
  case "$arg" in
    --replace) REPLACE=1 ;;
    --skip-extensions) SKIP_EXTENSIONS=1 ;;
    -h|--help)
      echo "Usage: $0 [--replace] [--skip-extensions]"
      echo "One-way copies/merges vscode/settings.json into Antigravity IDE's User settings.json"
      echo "without linking, keeping HassanGG/.dotfiles cross-compatible."
      exit 0
      ;;
    *)
      echo "Unknown option: $arg" >&2
      exit 1
      ;;
  esac
done

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
SOURCE_SETTINGS="$SCRIPT_DIR/settings.json"
EXTENSIONS_FILE="$SCRIPT_DIR/extensions.txt"

case "$(uname -s)" in
  Darwin)
    USER_DIR="$HOME/Library/Application Support/Antigravity IDE/User"
    ;;
  Linux)
    USER_DIR="${XDG_CONFIG_HOME:-$HOME/.config}/Antigravity IDE/User"
    ;;
  *)
    echo "Unsupported OS for sync-antigravity.sh; use sync-antigravity.ps1 on Windows." >&2
    exit 1
    ;;
esac

TARGET_SETTINGS="$USER_DIR/settings.json"
CLI_PATH="$(command -v antigravity-ide || true)"

if [[ -z "$CLI_PATH" && ! -d "$USER_DIR" ]]; then
  echo "Skipping Antigravity IDE (not installed)."
  exit 0
fi

echo "==> Syncing VS Code settings to Antigravity IDE (one-way copy)"
mkdir -p "$USER_DIR"

# Unlink if previously symlinked so Antigravity edits never mutate dotfiles/vscode/settings.json.
if [[ -L "$TARGET_SETTINGS" ]]; then
  rm -f "$TARGET_SETTINGS"
fi

if [[ "$REPLACE" -eq 1 || ! -f "$TARGET_SETTINGS" ]]; then
  cp "$SOURCE_SETTINGS" "$TARGET_SETTINGS"
  echo "  Copied $SOURCE_SETTINGS -> $TARGET_SETTINGS (standalone file)"
elif command -v python3 >/dev/null 2>&1; then
  python3 - "$SOURCE_SETTINGS" "$TARGET_SETTINGS" <<'PY'
import json, shutil, sys

src_path, dst_path = sys.argv[1], sys.argv[2]
with open(src_path, "r", encoding="utf-8") as f:
    src_raw = f.read()
src = json.loads(src_raw)

try:
    with open(dst_path, "r", encoding="utf-8") as f:
        dst = json.load(f)
    if not isinstance(dst, dict):
        raise ValueError("Target JSON is not an object")
except Exception:
    backup = dst_path + ".bak"
    shutil.copy2(dst_path, backup)
    with open(dst_path, "w", encoding="utf-8") as f:
        f.write(src_raw)
    print(f"  Existing settings.json was not valid JSON; backed up to {backup} and replaced.")
    sys.exit(0)

merged = dict(src)
preserved = [k for k in dst.keys() if k not in merged]
for k in preserved:
    merged[k] = dst[k]

if not preserved:
    with open(dst_path, "w", encoding="utf-8") as f:
        f.write(src_raw)
    print(f"  Copied {src_path} -> {dst_path} (standalone file)")
else:
    with open(dst_path, "w", encoding="utf-8") as f:
        json.dump(merged, f, indent="\t", ensure_ascii=False)
        f.write("\n")
    print(f"  Merged {src_path} -> {dst_path} (preserved {len(preserved)} Antigravity-specific key(s))")
PY
elif command -v jq >/dev/null 2>&1; then
  tmp_file="$(mktemp)"
  jq -s '.[0] * .[1]' "$TARGET_SETTINGS" "$SOURCE_SETTINGS" > "$tmp_file"
  mv "$tmp_file" "$TARGET_SETTINGS"
  echo "  Merged $SOURCE_SETTINGS -> $TARGET_SETTINGS"
else
  cp "$TARGET_SETTINGS" "$TARGET_SETTINGS.bak"
  cp "$SOURCE_SETTINGS" "$TARGET_SETTINGS"
  echo "  Backed up existing settings to $TARGET_SETTINGS.bak and copied $SOURCE_SETTINGS -> $TARGET_SETTINGS"
fi

if [[ "$SKIP_EXTENSIONS" -eq 0 ]]; then
  if [[ -n "$CLI_PATH" ]]; then
    while IFS= read -r ext; do
      ext="${ext%%#*}"
      ext="$(echo "$ext" | xargs)"
      [[ -z "$ext" ]] && continue
      echo "  Installing extension: $ext"
      "$CLI_PATH" --install-extension "$ext"
    done < "$EXTENSIONS_FILE"
  else
    echo "  CLI not found for Antigravity IDE; skipping extension install."
  fi
fi

echo "Antigravity IDE sync complete."
