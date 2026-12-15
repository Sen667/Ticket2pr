# Développer le plugin Ticket2PR

Ce repo est un plugin Claude Code (et son propre catalogue). Voir `README.md` pour l'usage, `docs/adr/0004-plugin-global-claude-code.md` pour l'architecture.

## Règles
- **Rien n'est écrit dans les repos des utilisateurs** sauf sur demande explicite (`.ticket2pr/config.env`, `docs/kb/` via `/ticket2pr:setup`). L'état va dans `ticket2pr-state dir`.
- Le hook (`hooks/stop-checks.sh`) tourne dans **toutes** les sessions de la machine : il doit sortir en 0, sans rien afficher, hors d'un repo git ou hors de la phase `implement`. Toute modification passe `tests/stop-hook.test.sh`.
- Fichiers du plugin dans un skill ou un agent : `${CLAUDE_PLUGIN_ROOT}/…` (substitué dans le texte). Scripts : appelés par leur nom (`bin/` est dans le PATH du Bash tool), jamais par un chemin relatif au repo.
- Scripts : bash, `set -u`, config via `lib/common.sh` (`t2p_load_config`), aucun secret lu depuis un fichier, aucun secret affiché.
- Toute écriture externe (ticket, push, PR, `~/.claude/settings.json`) demande un « oui » explicite du dev, un accord par action.
- Données fictives uniquement dans les exemples et les tests.
- Langue : procédures et docs en français, code et commentaires des scripts en anglais.

## Vérifier
```bash
brew install pre-commit && pre-commit install   # une fois : contrôles à chaque commit
pre-commit run --all-files                      # shellcheck, gitleaks, JSON/YAML, tests, pas de commit sur main
claude plugin validate .
```
CI (`.github/workflows/precommit.yml`, à chaque push sur `main` et chaque PR) : pre-commit, gitleaks sur tout l'historique, tests sur Ubuntu (macOS en plus après fusion sur `main`, non bloquant), `claude plugin validate`. Release (`release.yml`) : tag `vX.Y.Z` égal à `version` de `plugin.json` → tests → release GitHub.
Tester en local sans publier : `claude --plugin-dir .` depuis un autre repo.
