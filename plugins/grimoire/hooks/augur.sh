#!/bin/sh
# Deny-only by design: a plugin must never approve tool calls on the user's behalf (see docs/permission-hooks.md).
# Why each skill wins: docs/skill-routing.md
name=$(jq -r '.tool_input.skill // .tool_input.subagent_type // empty')

case "$name" in
  mattpocock-skills:tdd | tdd) use="superpowers:test-driven-development" ;;
  mattpocock-skills:diagnosing-bugs | diagnosing-bugs) use="superpowers:systematic-debugging" ;;
  mattpocock-skills:code-review) use="code-review (built-in), ponytail:ponytail-review, or the grimoire:warden agent" ;;
  superpowers:writing-skills | writing-skills) use="anthropic-skills:skill-creator" ;;
  mattpocock-skills:research | research) use="anthropic-skills:deep-research" ;;
  security-review) use="security-audit" ;;
  *) exit 0 ;;
esac

jq -n --arg r "grimoire augur routes this task elsewhere: use $use instead of $name." \
  '{hookSpecificOutput: {hookEventName: "PreToolUse", permissionDecision: "deny", permissionDecisionReason: $r}}'
