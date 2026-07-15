#!/usr/bin/env bash
# PreToolUse(Bash) guard (#6): do not let an empty test suite be greened.
# Claude Code passes the hook payload as JSON on stdin. Exit code 2 blocks the
# tool call and returns stderr to the model so it knows why.
set -euo pipefail

payload="$(cat)"

# Prefer the parsed command; fall back to scanning the raw payload if jq is absent.
if command -v jq >/dev/null 2>&1; then
  cmd="$(printf '%s' "$payload" | jq -r '.tool_input.command // empty')"
else
  cmd="$payload"
fi

# Flags that make a test runner report success with zero tests
# (jest/vitest --passWithNoTests, and dash-cased / camel variants).
if printf '%s' "$cmd" | grep -Eiq -- '--pass[-]?with[-]?no[-]?tests|--allow[-]?no[-]?tests'; then
  echo "Blocked (#6): refusing to green CI with no tests. Show the failure honestly; if the intent is a deliberate force-merge, confirm with the human first and merge without faking the signal." >&2
  exit 2
fi

exit 0
