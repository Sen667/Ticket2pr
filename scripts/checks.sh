#!/usr/bin/env bash
# Checks Ticket2PR : typecheck, lint, tests (.ticket2pr/config.env), puis npm audit et gitleaks s'ils sont disponibles.
# Lancé par le hook Stop de Claude Code, par les autres agents (AGENTS.md), à la main ou en CI.
# Sortie : 0 tout passe | 1 un check échoue (fin des logs affichée) | 2 aucun check configuré.
set -u
ROOT="$(git rev-parse --show-toplevel 2>/dev/null || pwd)"
cd "$ROOT" || exit 1
# shellcheck disable=SC1091
source .ticket2pr/config.env 2>/dev/null

npm_script() { [ -f package.json ] && node -e "process.exit(require('./package.json').scripts?.['$1']?0:1)" 2>/dev/null; }

# Repli sur npm si rien n'est configuré.
if [ -z "${TYPECHECK_CMD:-}${LINT_CMD:-}${TEST_CMD:-}" ]; then
  npm_script typecheck && TYPECHECK_CMD="npm run --silent typecheck"
  npm_script lint && LINT_CMD="npm run --silent lint"
  npm_script test && TEST_CMD="npm run --silent test"
fi

ran=0
step() { # nom, commande ; les 3 premiers (typecheck, lint, test) comptent comme « check configuré »
  local out
  [ -z "$2" ] && return 0
  case "$1" in typecheck|lint|test) ran=1 ;; esac
  echo "▶ $1 : $2"
  if ! out="$(bash -c "$2" 2>&1)"; then
    echo "✖ $1 a échoué. Dernières lignes :"
    printf '%s\n' "$out" | tail -n 60
    exit 1
  fi
  echo "✔ $1 ok"
}

step typecheck "${TYPECHECK_CMD:-}"
step lint "${LINT_CMD:-}"
step test "${TEST_CMD:-}"
[ -f package.json ] && step "npm audit (high+)" "npm audit --audit-level=high"
[ -x scripts/sync-adapters.sh ] && step "adaptateurs à jour" "bash scripts/sync-adapters.sh --check"
if command -v gitleaks >/dev/null 2>&1; then
  step "gitleaks (secrets)" "gitleaks detect --no-banner --redact --source ."
else
  echo "ℹ gitleaks non installé : scan des secrets ignoré."
fi

if [ "$ran" -eq 0 ]; then
  echo "⚠ Aucun typecheck, lint ni test configuré : renseigne TYPECHECK_CMD / LINT_CMD / TEST_CMD dans .ticket2pr/config.env"
  exit 2
fi
echo "✔ Tous les checks passent."
