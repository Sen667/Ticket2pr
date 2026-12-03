#!/usr/bin/env bash
# Hook Stop / SubagentStop : tant que la phase « implement » est active, l'agent ne peut pas
# terminer si les checks échouent. Exit 2 = la sortie d'erreur est renvoyée à l'agent, qui continue.
# Sans fichier .workflow/.phase = "implement", ce hook ne fait rien (conversations normales intactes).
set -u
ROOT="${CLAUDE_PROJECT_DIR:-$(git rev-parse --show-toplevel 2>/dev/null || pwd)}"
cd "$ROOT" || exit 0
INPUT="$(cat || true)"

PHASE_FILE=".workflow/.phase"
[ -f "$PHASE_FILE" ] || exit 0
[ "$(cat "$PHASE_FILE")" = "implement" ] || exit 0

# Si le hook SubagentStop fournit le type d'agent, ne cibler que l'implementer.
agent="$(printf '%s' "$INPUT" | grep -o '"agent_type"[[:space:]]*:[[:space:]]*"[^"]*"' | head -n1 | sed 's/.*:[[:space:]]*"\(.*\)"/\1/')"
if [ -n "$agent" ] && [ "$agent" != "implementer" ]; then exit 0; fi

# shellcheck disable=SC1091
source .claude/workflow/config.env 2>/dev/null
base="${BASE_BRANCH:-main}"

# Rien à vérifier s'il n'y a ni changement local ni commit en avance sur la base.
dirty="$(git status --porcelain -- . ':(exclude).workflow' 2>/dev/null)"
ahead="$(git rev-list --count "origin/${base}..HEAD" 2>/dev/null || git rev-list --count "${base}..HEAD" 2>/dev/null || echo 0)"
if [ -z "$dirty" ] && [ "${ahead:-0}" -eq 0 ]; then exit 0; fi

mkdir -p .workflow
n=$(( $(cat .workflow/.checks-attempts 2>/dev/null || echo 0) + 1 ))
echo "$n" > .workflow/.checks-attempts
max="${CHECKS_MAX_ATTEMPTS:-3}"

out="$(bash .claude/hooks/run-checks.sh 2>&1)"
rc=$?

if [ "$rc" -eq 0 ]; then
  rm -f .workflow/.checks-attempts .workflow/checks-failed.log
  exit 0
fi

if [ "$rc" -eq 2 ]; then
  # Checks non configurés : on ne bloque pas (sinon boucle sans issue), on prévient.
  echo "$out" >&2
  exit 0
fi

if [ "$n" -ge "$max" ]; then
  printf '%s\n' "$out" > .workflow/checks-failed.log
  echo "Checks toujours en échec après $max essais. L'agent s'arrête : humain requis (voir .workflow/checks-failed.log)." >&2
  exit 0
fi

{
  echo "Les checks échouent (essai $n/$max). Corrige la cause. Ne désactive, ne saute et ne contourne aucun test."
  printf '%s\n' "$out"
} >&2
exit 2
