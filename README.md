# Ticket2PR

Méthode + outillage pour accompagner chaque dev (y compris un nouvel arrivant) **du ticket jusqu'à la PR**, au bon format, avec des agents IA qui proposent et un dev qui décide.

- **Source de vérité des tickets** : Jira
- **Code et PR** : GitHub
- **Agents** : Claude Code (skills et hooks versionnés dans `.claude/`), règles lisibles par tout agent via `AGENTS.md`

## Setup (projet pilote)

```bash
# 1. Copier le kit dans le projet cible
cp -r .claude AGENTS.md CLAUDE.md standards hooks scripts .github /chemin/du/projet/

# 2. Installer le hook git (refuse un commit sans n° de ticket)
cd /chemin/du/projet && ./scripts/install-hooks.sh

# 3. Configurer l'accès Jira (jamais dans le repo)
export JIRA_BASE_URL="https://votre-instance.atlassian.net"
export JIRA_EMAIL="vous@exemple.fr"
export JIRA_API_TOKEN="..."   # token personnel, droits minimaux
```

## Contenu

| Dossier | Rôle |
|---|---|
| `AGENTS.md` / `CLAUDE.md` | Règles communes pour tous les agents IA |
| `standards/` | Conventions, grille de review, templates (ticket, plan, ADR) |
| `hooks/commit-msg` | Hook git : n° de ticket obligatoire dans chaque commit |
| `scripts/checks.sh` | Checks auto : tests, lint, typecheck, `npm audit`, gitleaks |
| `.claude/settings.json` | Hook Stop (checks, max 3 essais) + permissions `deny` |
| `.claude/skills/` | Skills du workflow (`/read-ticket` pour commencer) |
| `docs/adr/` | Décisions d'architecture (ADR) |
| `.github/pull_request_template.md` | Format de PR |

## Feuille de route

1. ✅ Socle déterministe : hook commit-msg, checks, permissions, template de PR
2. ✅ Contenu : standards, templates, AGENTS.md, premier ADR
3. ⬜ Accès Jira : tester le serveur MCP officiel Atlassian, sinon petit MCP maison (`get_ticket`, `update_status`, `comment`)
4. ⬜ Skills du flux principal : `/read-ticket` → `/plan` → `/pr` → agent de review → `/create-ticket`, `/adr-create`
5. ⬜ Skills à la demande : `/where-ticket`, `/save-ticket`, `/incident`, `/onboarding`, `/setup`
6. ⬜ Pilote sur 3 à 5 vrais tickets (S, M, L), mesures, ajustements
7. ⬜ Phase 2 : notifications (Slack / Teams)

Le workflow complet est sur le tableau « Ticket2PR : workflow IA du ticket à la PR ».
