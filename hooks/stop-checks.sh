#!/usr/bin/env bash
# Stop / SubagentStop hook: while the "implement" phase is active, the agent cannot finish with failing checks.
# Exit 2 = stderr is sent back to the agent, which keeps working.
# Installed globally by the plugin: outside a git repo, or without phase "implement" in this repo's state
# (ticket2pr-state), it does nothing, so normal conversations in every other repo are untouched.
set -u
here="$(cd "$(dirname "$0")/.." && pwd)"
# shellcheck source=../lib/common.sh
source "$here/lib/common.sh"
INPUT="$(cat || true)"

ROOT="${CLAUDE_PROJECT_DIR:-}"
[ -n "$ROOT" ] || ROOT="$(t2p_root)" || exit 0
cd "$ROOT" 2>/dev/null || exit 0
git rev-parse --show-toplevel >/dev/null 2>&1 || exit 0

STATE="$(t2p_state_dir)" || exit 0
[ "$(cat "$STATE/.phase" 2>/dev/null)" = "implement" ] || exit 0

# SubagentStop: only the implementer is gated. Plugin agents may be reported as "ticket2pr:implementer".
agent="$(printf '%s' "$INPUT" | grep -o '"agent_type"[[:space:]]*:[[:space:]]*"[^"]*"' | head -n1 | sed 's/.*:[[:space:]]*"\(.*\)"/\1/')"
case "$agent" in ""|implementer|*:implementer) ;; *) exit 0 ;; esac

t2p_load_config
base="$BASE_BRANCH"

# Nothing to check without local changes or commits ahead of the base branch.
dirty="$(git status --porcelain 2>/dev/null)"
ahead="$(git rev-list --count "origin/${base}..HEAD" 2>/dev/null || git rev-list --count "${base}..HEAD" 2>/dev/null || echo 0)"
if [ -z "$dirty" ] && [ "${ahead:-0}" -eq 0 ]; then exit 0; fi

n=$(( $(cat "$STATE/.checks-attempts" 2>/dev/null || echo 0) + 1 ))
echo "$n" > "$STATE/.checks-attempts"
max="$CHECKS_MAX_ATTEMPTS"

out="$(bash "$here/bin/ticket2pr-checks" 2>&1)"
rc=$?

if [ "$rc" -eq 0 ]; then
  rm -f "$STATE/.checks-attempts" "$STATE/checks-failed.log"
  exit 0
fi

if [ "$rc" -eq 2 ]; then
  # Checks not configured: do not block (it would loop forever), just warn.
  echo "$out" >&2
  exit 0
fi

if [ "$n" -ge "$max" ]; then
  printf '%s\n' "$out" > "$STATE/checks-failed.log"
  echo "Checks toujours en échec après $max essais. L'agent s'arrête : humain requis (voir $STATE/checks-failed.log)." >&2
  exit 0
fi

{
  echo "Les checks échouent (essai $n/$max). Corrige la cause. Ne désactive, ne saute et ne contourne aucun test."
  printf '%s\n' "$out"
} >&2
exit 2
