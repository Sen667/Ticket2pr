#!/usr/bin/env bash
# Ticket2PR — checks automatiques (appelés par le hook Stop de Claude Code, utilisables à la main ou en CI).
# Lance uniquement ce qui existe dans le projet : scripts npm test / lint / typecheck, npm audit, gitleaks.
# Code de sortie : 0 si tout passe, 1 sinon (détail sur stderr).

set -uo pipefail

root="$(git rev-parse --show-toplevel 2>/dev/null || pwd)"
cd "$root"

failed=()

run() {
  local name="$1"; shift
  local out
  if ! out="$("$@" 2>&1)"; then
    failed+=("$name")
    echo "── ❌ $name ──" >&2
    echo "$out" | tail -n 40 >&2
  fi
}

has_npm_script() {
  [[ -f package.json ]] && node -e "process.exit(require('./package.json').scripts?.['$1'] ? 0 : 1)" 2>/dev/null
}

if [[ -f package.json ]]; then
  for s in lint typecheck test; do
    if has_npm_script "$s"; then run "npm run $s" npm run --silent "$s"; fi
  done
  run "npm audit (high+)" npm audit --audit-level=high
fi

if command -v gitleaks >/dev/null 2>&1; then
  run "gitleaks (secrets)" gitleaks detect --no-banner --redact --source .
else
  echo "ℹ️  gitleaks non installé : scan des secrets ignoré." >&2
fi

if (( ${#failed[@]} )); then
  echo "Checks en échec : ${failed[*]}" >&2
  exit 1
fi
echo "✅ Tous les checks passent."
