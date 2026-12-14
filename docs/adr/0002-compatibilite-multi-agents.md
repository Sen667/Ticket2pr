# ADR-0002 : Compatibilité multi-agents (Claude Code, Codex, Cursor, GitHub Copilot)

- **Statut** : superseded by 0004
- **Date** : 2026-12-03
- **Auteurs** : Mat
- **Lié à** : issue GitHub #2, ADR-0001

## Contexte
L'ADR-0001 a retenu Claude Code pour les skills, en gardant `AGENTS.md` portable. L'équipe utilise aussi Codex, Cursor et GitHub Copilot. Chaque dev doit pouvoir suivre le même workflow avec son agent habituel, sans dupliquer les procédures ni affaiblir la validation humaine.

## Décision
1. **Source unique des procédures : `.agents/skills/<nom>/SKILL.md`**, au format ouvert Agent Skills (`name` + `description` + instructions). Codex et GitHub Copilot (VS Code agent mode, CLI, cloud agent) lisent ce dossier nativement.
2. **Adaptateurs minces, sans logique** :
   - Claude Code : `.claude/skills/<nom>/SKILL.md` renvoie vers la procédure commune (la commande `/read-ticket` reste inchangée pour le dev) ;
   - Cursor : `.cursor/commands/<nom>.md` (commande `/<nom>`) renvoie vers la procédure commune ;
   - Copilot : `.github/copilot-instructions.md` renvoie vers `AGENTS.md`.
3. **Règles communes dans `AGENTS.md`**, y compris le tableau des validations humaines obligatoires, valable pour tous les agents.
4. **Accès Jira par le même serveur** : MCP officiel Atlassian (OAuth, aucun secret versionné), déclaré pour chaque agent dans son fichier de projet : `.cursor/mcp.json`, `.vscode/mcp.json`, `.codex/config.toml` ; plugin ou `claude mcp add` pour Claude Code.
5. **Échec d'accès Jira** : chaque procédure le signale explicitement avec sa cause, n'invente rien et propose un mode manuel (contenu du ticket collé par le dev).
6. **Checks** : le hook git `commit-msg` s'applique à tous. Le hook Stop n'existe que pour Claude Code ; pour les autres agents, `AGENTS.md` impose de lancer `./scripts/checks.sh` avant de rendre la main (étape manuelle, documentée comme telle).

## Alternatives écartées
- **Dupliquer chaque procédure dans le format de chaque agent** : écarté, les copies divergeraient.
- **Un serveur MCP Ticket2PR qui embarque les procédures** : écarté pour l'instant (hors scope de l'issue #2 et plus lourd à maintenir) ; reste possible si les adaptateurs ne suffisent pas.
- **Intégration native complète pour chaque agent (hooks, agents dédiés)** : hors scope de l'issue #2.

## Conséquences
- ✅ Une seule procédure à maintenir par commande.
- ✅ Validation humaine identique quel que soit l'agent.
- ⚠️ Copilot lit à la fois `.claude/skills/` et `.agents/skills/` : les deux entrées apparaissent, mais l'adaptateur Claude renvoie vers la même procédure.
- ⚠️ La vérification automatique des checks reste propre à Claude Code ; ailleurs, elle repose sur la consigne de `AGENTS.md`.
- ⚠️ Le support de chaque agent doit être vérifié sur un ticket fictif (`docs/tests/multi-agents.md`) avant d'être annoncé comme « vérifié » dans le README.
