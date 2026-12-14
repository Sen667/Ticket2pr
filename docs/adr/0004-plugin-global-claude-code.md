# ADR-0004 : Plugin Claude Code global, API de tickets seule

- **Statut** : accepted
- **Date** : 2026-12-14
- **Remplace** : ADR-0002 (compatibilité multi-agents)

## Contexte
Ticket2PR était un kit copié dans chaque projet (`scripts/install.sh`) : config, scripts, hooks, état (`.workflow/`) et procédures vivaient dans le repo cible. Chaque nouveau repo demandait une installation, chaque mise à jour une recopie, et les adaptateurs Codex / Cursor / Copilot doublaient la maintenance. L'équipe n'utilise que Claude Code (CLI et app Desktop) et n'utilise pas Jira : les tickets viennent de l'API HTTP de l'outil interne.

## Options considérées
1. **Garder le kit par repo** : aucune réécriture, mais installation et mises à jour répétées dans chaque repo, fichiers étrangers dans chaque historique git.
2. **Skills et hooks dans `~/.claude/` copiés par un script** : global, mais sans version ni mise à jour propre, et mélangé avec la config personnelle.
3. **Plugin Claude Code installé au niveau utilisateur** : une installation par machine, actif dans tous les repos, versionné, mis à jour par `/plugin`. Limite : un plugin ne peut pas embarquer d'interdictions (`permissions.deny`).

## Décision
Option 3. Le repo est à la fois le catalogue et le plugin (`.claude-plugin/marketplace.json` + `plugin.json`). Les scripts sont dans `bin/` (ajouté au PATH du Bash tool), le hook Stop / SubagentStop dans `hooks/hooks.json`. Configuration en trois niveaux : `~/.config/ticket2pr/config.env`, puis `.ticket2pr/config.env` du repo (optionnel), puis détection automatique. L'état du circuit est hors du repo (`~/.local/state/ticket2pr/<repo>-<hash>/`). Jira, `TICKET_PROVIDER` et les adaptateurs multi-agents sont supprimés.

## Conséquences
- Plus facile : rien à installer par repo, aucun fichier du plugin dans les historiques git, une seule source par skill.
- Plus difficile : les interdictions de sécurité sont posées par `/ticket2pr:setup` dans `~/.claude/settings.json`, avec accord ; un dev qui refuse ne les a pas.
- À surveiller : le hook tourne dans toutes les sessions de la machine. Il doit rester inactif hors de la phase `implement` (test `tests/stop-hook.test.sh`). Le nom d'agent reçu par SubagentStop pour un agent de plugin (`implementer` ou `ticket2pr:implementer`) : les deux sont acceptés.
- Non disponible : sessions cloud claude.ai/code (pas de plugins locaux).
