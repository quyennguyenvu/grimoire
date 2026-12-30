#!/bin/sh
# Checks the result, not the tool call, so it works however the file was written. Headings only, once per turn.
input=$(cat)
[ "$(printf %s "$input" | jq -r '.stop_hook_active')" = true ] && exit 0
root=$(git -C "$(printf %s "$input" | jq -r .cwd)" rev-parse --show-toplevel 2>/dev/null) || exit 0
cd "$root" || exit 0

# New files only: docs already in git may predate the templates. -z keeps names with spaces unquoted.
bad=$(git status --porcelain -z -uall -- docs/api docs/superpowers/plans | tr '\0' '\n' | sed -nE 's/^(\?\?|A.) //p' | while IFS= read -r f; do
  # The leading parentheses are required: macOS sh can't parse a bare `pattern)` inside $(...).
  case "$f" in
    (docs/api/*.md) need='^## Fundamentals' skill='grimoire:codex-rest or grimoire:codex-grpc' ;;
    (docs/superpowers/plans/*.md) need='^## Global Constraints' skill='superpowers:writing-plans' ;;
    (*) continue ;;
  esac
  [ -f "$f" ] && ! grep -q "$need" "$f" && echo "- $f: $skill"
done)

[ -z "$bad" ] || jq -n --arg r "grimoire litmus: these new docs lack their template's headings. Load the skill named for each and rewrite it to the template. Leave a file alone if you didn't write it in this session, or if the user asked for another format.
$bad" '{decision: "block", reason: $r}'
