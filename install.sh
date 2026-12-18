#!/usr/bin/env bash
# Install istack: adds one import line for the standing rules to ~/.claude/CLAUDE.md. Safe to run again.
set -euo pipefail

HERE=$(cd "$(dirname "$0")" && pwd)
EXPECTED="$HOME/.claude/skills/istack"
if [ "$HERE" != "$EXPECTED" ]; then
  echo "istack must live at $EXPECTED (it is at $HERE)."
  exit 1
fi

MEM="$HOME/.claude/CLAUDE.md"
IMPORT="@~/.claude/skills/istack/rules/istack.md"
mkdir -p "$HOME/.claude"
touch "$MEM"
if grep -qxF "$IMPORT" "$MEM"; then
  echo "ok    rules already imported in $MEM"
else
  if [ -s "$MEM" ] && [ -n "$(tail -c1 "$MEM")" ]; then printf '\n' >> "$MEM"; fi
  printf '%s\n' "$IMPORT" >> "$MEM"
  echo "done  added rules import to $MEM"
fi

chmod +x "$HERE"/scripts/*.sh
for tool in git rg trivy glab gh; do
  command -v "$tool" >/dev/null 2>&1 && echo "ok    $tool" || echo "miss  $tool (steps that use it will be skipped)"
done
echo "Start a new Claude Code session, or run /reload-plugins."
