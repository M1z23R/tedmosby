#!/usr/bin/env bash
set -uo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
fail=0
err() { echo "FAIL: $*" >&2; fail=1; }

check_json() {
  [ -f "$1" ] || { err "missing JSON file $1"; return; }
  python3 -m json.tool "$1" >/dev/null 2>&1 || err "invalid JSON: $1"
}

check_frontmatter() {
  local f="$1" field="$2"
  head -n 10 "$f" | grep -qE "^${field}:" || err "$f missing frontmatter '${field}:'"
}

check_json "$ROOT/.claude-plugin/plugin.json"
check_json "$ROOT/.claude-plugin/marketplace.json"
[ -f "$ROOT/hooks/hooks.json" ] && check_json "$ROOT/hooks/hooks.json"

for skill in "$ROOT"/skills/*/SKILL.md; do
  [ -e "$skill" ] || continue
  check_frontmatter "$skill" "name"
  check_frontmatter "$skill" "description"
  dir="$(basename "$(dirname "$skill")")"
  name="$(head -n 10 "$skill" | grep -E '^name:' | head -n1 | sed -E 's/^name:[[:space:]]*//')"
  [ "$dir" = "$name" ] || err "$skill: name '$name' != dir '$dir'"
done

for cmd in "$ROOT"/commands/*.md; do
  [ -e "$cmd" ] || continue
  check_frontmatter "$cmd" "description"
  case "$(basename "$cmd")" in
    tedmosby-*) ;;
    *) err "command $(basename "$cmd") missing tedmosby- prefix" ;;
  esac
done

for agent in "$ROOT"/agents/*.md; do
  [ -e "$agent" ] || continue
  check_frontmatter "$agent" "name"
  check_frontmatter "$agent" "description"
done

if [ "$fail" -eq 0 ]; then echo "validate-plugin: OK"; fi
exit "$fail"
