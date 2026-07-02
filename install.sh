#!/usr/bin/env bash
# Deploy (or restore) the custom Claude Code statusline.
# Usage: bash install.sh [--restore]
set -euo pipefail

SRC_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
HOOKS_DIR="$HOME/.claude/hooks"
SETTINGS="$HOME/.claude/settings.json"
CCSL_DIR="$HOME/.config/ccstatusline"

if [ "${1:-}" = "--restore" ]; then
    echo "Restoring from backups..."
    [ -f "$HOOKS_DIR/statusline.sh.bak" ] && mv "$HOOKS_DIR/statusline.sh.bak" "$HOOKS_DIR/statusline.sh" && echo "  restored statusline.sh"
    [ -f "$SETTINGS.bak" ]               && mv "$SETTINGS.bak" "$SETTINGS"               && echo "  restored settings.json"
    [ -f "$CCSL_DIR/settings.json.bak" ] && mv "$CCSL_DIR/settings.json.bak" "$CCSL_DIR/settings.json" && echo "  restored ccstatusline settings.json"
    echo "Done. Restart Claude Code."
    exit 0
fi

command -v jq >/dev/null || { echo "jq is required" >&2; exit 1; }

echo "Deploying statusline.sh -> $HOOKS_DIR"
mkdir -p "$HOOKS_DIR"
[ -f "$HOOKS_DIR/statusline.sh" ] && cp "$HOOKS_DIR/statusline.sh" "$HOOKS_DIR/statusline.sh.bak"
cp "$SRC_DIR/hooks/statusline.sh" "$HOOKS_DIR/statusline.sh"
chmod +x "$HOOKS_DIR/statusline.sh"

echo "Merging statusLine into $SETTINGS"
SL=$(jq '.statusLine' "$SRC_DIR/claude-settings.statusLine.json")
if [ -f "$SETTINGS" ]; then
    jq empty "$SETTINGS" 2>/dev/null || { echo "  settings.json is not valid JSON — skipping merge" >&2; exit 1; }
    cp "$SETTINGS" "$SETTINGS.bak"
    tmp=$(mktemp)
    jq --argjson sl "$SL" '.statusLine = $sl' "$SETTINGS" > "$tmp" && mv "$tmp" "$SETTINGS"
else
    mkdir -p "$(dirname "$SETTINGS")"
    jq -n --argjson sl "$SL" '{statusLine: $sl}' > "$SETTINGS"
fi

echo "Deploying ccstatusline config -> $CCSL_DIR (optional alternative)"
mkdir -p "$CCSL_DIR"
[ -f "$CCSL_DIR/settings.json" ] && cp "$CCSL_DIR/settings.json" "$CCSL_DIR/settings.json.bak"
cp "$SRC_DIR/ccstatusline/settings.json" "$CCSL_DIR/settings.json"

echo "Done. Restart Claude Code to see the status line."
