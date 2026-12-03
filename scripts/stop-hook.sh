#!/usr/bin/env bash
# Ticket2PR — hook Stop de Claude Code.
# À chaque fin de tour de l'agent : lance scripts/checks.sh.
#  - checks OK            → laisse l'agent s'arrêter, remet le compteur à zéro
#  - checks KO, < MAX     → bloque l'arrêt (exit 2) et renvoie l'erreur à l'agent pour correction
#  - checks KO, MAX atteint → laisse l'agent s'arrêter et rend la main au dev
# MAX configurable via T2P_MAX_ATTEMPTS (défaut : 3).

set -uo pipefail

root="$(git rev-parse --show-toplevel 2>/dev/null || pwd)"
counter="$root/.claude/.t2p-stop-attempts"
max="${T2P_MAX_ATTEMPTS:-3}"

# Rien à vérifier si aucun fichier n'a changé
if git -C "$root" diff --quiet HEAD 2>/dev/null && [[ -z "$(git -C "$root" ls-files --others --exclude-standard)" ]]; then
  rm -f "$counter"
  exit 0
fi

if output="$("$root/scripts/checks.sh" 2>&1)"; then
  rm -f "$counter"
  exit 0
fi

attempts=$(( $(cat "$counter" 2>/dev/null || echo 0) + 1 ))
echo "$attempts" > "$counter"

if (( attempts >= max )); then
  rm -f "$counter"
  echo "⚠️ Checks toujours en échec après $max essais : je rends la main au dev." >&2
  echo "$output" >&2
  exit 0
fi

echo "Checks en échec (essai $attempts/$max). Corrige avant de terminer :" >&2
echo "$output" >&2
exit 2
