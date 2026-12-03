#!/usr/bin/env bash
# Lance typecheck, lint puis tests selon .claude/workflow/config.env.
# Codes de sortie : 0 = tout passe, 1 = un check échoue (fin des logs affichée),
#                   2 = aucune commande de check configurée.
set -u
ROOT="$(git rev-parse --show-toplevel 2>/dev/null || pwd)"
cd "$ROOT" || exit 1
# shellcheck disable=SC1091
source "$ROOT/.claude/workflow/config.env"

ran=0
for step in TYPECHECK LINT TEST; do
  var="${step}_CMD"
  cmd="${!var:-}"
  [ -z "$cmd" ] && continue
  ran=1
  echo "▶ $step : $cmd"
  if ! out="$(bash -c "$cmd" 2>&1)"; then
    echo "✖ $step a échoué. Dernières lignes :"
    printf '%s\n' "$out" | tail -n 60
    exit 1
  fi
  echo "✔ $step ok"
done

if [ "$ran" -eq 0 ]; then
  echo "Aucune commande de check configurée dans .claude/workflow/config.env"
  exit 2
fi
exit 0
