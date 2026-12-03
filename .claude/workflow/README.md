# Workflow IA : du ticket à la PR

## Installation (5 minutes)

1. Copie ce pack à la racine du dépôt (fusionne `.claude/` si le dossier existe déjà, notamment `settings.json`).
2. Colle le contenu de `CLAUDE.workflow.snippet.md` dans ton `CLAUDE.md`.
3. Renseigne `.claude/workflow/config.env` : au minimum `TEST_CMD` (et `LINT_CMD`, `TYPECHECK_CMD` si tu en as), `JIRA_PROJECT_KEY`, `BASE_BRANCH`.
4. Lance `bash .claude/workflow/install.sh` (droits d'exécution, `core.hooksPath`, `.workflow/` dans `.gitignore`). Chaque membre de l'équipe le lance une fois après avoir cloné.
5. Remplis les fichiers de `docs/kb/` (propriétaire et date obligatoires) et adapte `REVIEW.md`.
6. Prérequis : connecteur Atlassian (MCP) pour Jira, `gh` authentifié pour GitHub.
7. Redémarre Claude Code, puis vérifie : `/agents` doit lister `ticket-reader`, `code-explorer`, `implementer`, `reviewer`.

## Flux

```
/create-ticket  →  ticket Jira (définition + AC testables)
/plan-ticket KEY
   ticket-reader (Haiku) → DoR ? ──NOT_READY──► retour au PO
   code-explorer (Haiku) + /adr-search + /environnement + /questions
   plan itéré avec toi → ADR si décision d'archi → complexité S/M/L → modèle
   → .workflow/KEY/plan.md + commentaire Jira
/implement-ticket KEY
   branche KEY-slug → implementer (modèle selon le plan)
   hook Stop : typecheck + lint + tests, renvoyés à l'agent si KO (max 3 essais)
   reviewer (contexte vierge) ──CHANGES_REQUESTED──► implementer (max 2 tours)
/pr KEY
   push, PR GitHub, commentaire + transition Jira (une seule mise à jour du ticket)
→ review humaine de la PR
```

À la demande : `/where-ticket`, `/save-ticket`, `/adr-create`, `/adr-search`, `/questions`, `/onboarding`, `/environnement`, `/visual-design`, `/incident`.

## Correspondance avec le board

| Board | Fichier |
|-------|---------|
| Skill /create-ticket | `.claude/skills/create-ticket` |
| Agent /read-ticket (Haiku) | `.claude/agents/ticket-reader.md` |
| Agent d'exploration (Haiku) | `.claude/agents/code-explorer.md` |
| Agent principal : plan + modèle + ADR | `.claude/skills/plan-ticket` |
| Agent d'implémentation | `.claude/agents/implementer.md` + `.claude/skills/implement-ticket` |
| Checks avant review, retry limité | `.claude/hooks/stop-checks.sh`, `run-checks.sh`, `settings.json` |
| Numéro de ticket dans chaque commit | `.githooks/commit-msg`, `prepare-commit-msg` |
| Agent de review | `.claude/agents/reviewer.md`, `REVIEW.md` |
| Skill /pr | `.claude/skills/pr` |
| /where-ticket (déterministe) | `.claude/scripts/where-ticket.sh` |
| ADR, /adr-create, /adr-search | `docs/adr/`, skills du même nom |
| /onboarding, /questions, /environnement, /visual-design, /incident | skills du même nom + `docs/kb/` |
| /save-ticket | `.claude/skills/save-ticket` |

## Fonctionnement des garde-fous

- **Phase** : `.workflow/.phase` vaut `implement` (checks obligatoires), `review`, `paused` ou `none`. Le hook Stop n'agit que sous `implement`, donc une conversation normale n'est jamais bloquée.
- **Modèle par ticket** : `/plan-ticket` fixe `modele` dans `plan.md`, `/implement-ticket` le passe à l'agent au lancement. Ne définis pas `CLAUDE_CODE_SUBAGENT_MODEL` : cette variable écrase le choix.
- **Commits** : le hook git refuse un message sans clé ; `prepare-commit-msg` la préfixe depuis le nom de branche.
- **Garde-fous git** : `settings.json` interdit `git push --force` et le push direct sur `main` ou `master`.

## À vérifier à la première utilisation (je n'ai pas pu les tester sans Claude Code)

1. **Hook SubagentStop** : lance `/implement-ticket` sur un ticket S et provoque un test KO ; l'agent doit être renvoyé corriger. Si rien ne se passe, vérifie la sortie de `/hooks`.
2. **Paramètre `model` de l'outil Agent** : en début de run, le modèle de `implementer` doit correspondre au champ `modele` du plan.
3. **Effort sur Haiku** : la ligne `effort: medium` de `code-explorer.md` est commentée. Décommente-la et vérifie que `/agents` n'affiche pas d'erreur.
4. **Noms des outils Jira** : les agents parlent de `getJiraIssue`, `listJiraIssueComments`, `createJiraIssue`, `addOrEditJiraIssueComment`, `transitionJiraIssue`. Si ton connecteur utilise d'autres noms, adapte les skills `create-ticket`, `plan-ticket`, `pr` et l'agent `ticket-reader`.
5. **Compat Windows** : les scripts sont en bash. Sur Windows, utilise Git Bash ou WSL.

## Décisions prises à ta place (modifiables)

- Haiku garde `/read-ticket`, mais il recopie les AC mot pour mot et `/plan-ticket` relit les tickets courts lui-même, pour limiter la perte d'information.
- Les ADR se décident au plan, jamais par l'agent d'implémentation (il s'arrête et remonte).
- Une seule mise à jour du ticket en fin de flux (`/pr`), plus un commentaire de plan. `/save-ticket` écrit un journal local, pas une seconde source de vérité.
- Grille S/M/L : S et M en `sonnet`, L en `opus`. À ajuster après quelques tickets.
- Boucles : 3 essais de correction automatique sur les checks, 2 tours de review, puis l'humain reprend.
