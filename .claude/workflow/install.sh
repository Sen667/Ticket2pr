#!/usr/bin/env bash
# Installation du workflow IA dans le dépôt courant. À lancer une fois (puis par chaque membre de l'équipe).
set -e
ROOT="$(git rev-parse --show-toplevel)"
cd "$ROOT"

chmod +x .githooks/* .claude/hooks/*.sh .claude/scripts/*.sh .claude/workflow/install.sh \
  .claude/skills/adr-create/scripts/*.sh

# Hooks git partagés (commit-msg, prepare-commit-msg) : actifs pour humains et agents.
git config core.hooksPath .githooks

# État local du workflow (plans, reviews, phase) : jamais versionné.
grep -qx '.workflow/' .gitignore 2>/dev/null || echo '.workflow/' >> .gitignore

echo "✔ core.hooksPath = .githooks"
echo "✔ .workflow/ ajouté à .gitignore"

command -v gh >/dev/null 2>&1 || echo "⚠ gh (GitHub CLI) introuvable : /pr en a besoin"
command -v git >/dev/null 2>&1 || true

if ! grep -Eq '^(TYPECHECK|LINT|TEST)_CMD="[^"]+"' .claude/workflow/config.env; then
  echo "⚠ Aucune commande de check dans .claude/workflow/config.env : renseigne-la avant /implement-ticket"
fi
echo "Terminé. Lis .claude/workflow/README.md pour la suite."
