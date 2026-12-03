#!/usr/bin/env bash
# Installe Ticket2PR dans le dépôt courant. À lancer une fois par clone.
set -e
cd "$(git rev-parse --show-toplevel)"

chmod +x scripts/*.sh .claude/hooks/*.sh .agents/skills/*/scripts/*.sh 2>/dev/null || true
grep -qx '.workflow/' .gitignore 2>/dev/null || echo '.workflow/' >> .gitignore

command -v gh >/dev/null 2>&1 || echo "⚠ gh introuvable : /pr en a besoin"
command -v gitleaks >/dev/null 2>&1 || echo "ℹ gitleaks recommandé pour le scan des secrets"
grep -Eq '^(TYPECHECK|LINT|TEST)_CMD="[^"]+"' .ticket2pr/config.env \
  || echo "ℹ Aucune commande de check dans .ticket2pr/config.env : repli sur les scripts npm"

bash scripts/sync-adapters.sh
echo "Terminé. Connecte Jira (README, section « Agents »), puis lance ton agent."
