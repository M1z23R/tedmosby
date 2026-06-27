#!/usr/bin/env bash
set -uo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
fail=0
err() { echo "FAIL: $*" >&2; fail=1; }

mkdir -p "$ROOT/skills/using-tedmosby"
[ -f "$ROOT/skills/using-tedmosby/SKILL.md" ] || \
  printf -- "---\nname: using-tedmosby\ndescription: stub\n---\nORIENTATION_MARKER\n" \
    > "$ROOT/skills/using-tedmosby/SKILL.md"

out="$(CLAUDE_PLUGIN_ROOT="$ROOT" bash "$ROOT/hooks/session-start" </dev/null)"
echo "$out" | python3 -m json.tool >/dev/null 2>&1 || err "hook output is not valid JSON"
echo "$out" | grep -q "using-tedmosby" || err "context missing using-tedmosby content"

work="$(mktemp -d)"
printf "STATUS_MARKER: phase=discovery\n" > "$work/_status.md"
out2="$(CLAUDE_PLUGIN_ROOT="$ROOT" CLAUDE_PROJECT_DIR="$work" bash "$ROOT/hooks/session-start" </dev/null)"
echo "$out2" | python3 -m json.tool >/dev/null 2>&1 || err "workspace hook output is not valid JSON"
echo "$out2" | grep -q "STATUS_MARKER" || err "workspace context missing _status.md contents"
rm -rf "$work"

if [ "$fail" -eq 0 ]; then echo "test-session-start: OK"; fi
exit "$fail"
