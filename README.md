<div align="center">

<img src="assets/logo.svg" alt="Ticket2PR" width="260">

# Ticket2PR

**Du ticket à la PR avec un agent IA, sans se perdre en route.**

</div>

Un kit à copier dans un projet : des procédures pour agents de code (Claude Code, Codex, Cursor, Copilot), des hooks et des scripts qui vérifient ce que l'IA ne doit pas décider seule. **L'IA propose, le dev décide** : rien n'est créé dans Jira ou GitHub sans accord explicite.

## Le flux

```text
create-ticket → read-ticket → plan-ticket → implement-ticket → pr → review humaine → merge
   ticket        DoR ok ?      plan validé     code + checks      PR
                                              + review agent
```

| Commande | Ce qu'elle fait | Agents |
|:--|:--|:--|
| `create-ticket` | Rédige un ticket (AC testables), le crée dans Jira **après votre « oui »** | tous |
| `read-ticket KEY` | Lit le ticket en direct, vérifie la Definition of Ready | tous |
| `plan-ticket KEY` | Explore le code, itère un plan avec vous (ADR, taille S/M/L, choix du modèle d'implémentation et de review) | Claude Code |
| `implement-ticket KEY [--model X] [--review-model Y]` | Branche, agent d'implémentation (modèle du plan ou surchargé), checks (3 essais max), review à contexte vierge (2 tours max) | Claude Code |
| `pr KEY` | Push, PR au bon format, une seule mise à jour du ticket | Claude Code |
| `adr-create` · `adr-search` | Tracer / retrouver une décision d'architecture | tous |
| `questions` · `environnement` · `onboarding` · `incident` · `visual-design` | Répondent depuis `docs/kb/` et `docs/adr/` | tous |
| `where-ticket KEY` · `save-ticket KEY` | Environnements d'un ticket (script) · journal de travail local | tous |
| `setup [projet]` | Installe et configure Ticket2PR dans un projet (copie, config, Jira, `docs/kb`, vérification) | tous |

Lancement : `/read-ticket KAN-1` (Claude Code, Cursor), `$read-ticket KAN-1` (Codex), « read-ticket KAN-1 » (Copilot).

## Installer

Depuis ce dépôt, avec votre agent : `setup /chemin/du/projet`. Il copie le kit sans rien écraser, configure Jira et les checks, vous fait connecter Jira, prépare `docs/kb/` et vérifie le tout.

Sans agent :

```bash
./scripts/install.sh /chemin/du/projet     # copie le kit (sans écraser) et prépare le dépôt
```

Puis, dans le projet :
1. Éditez `.ticket2pr/config.env` : `JIRA_PROJECT_KEY`, types Jira, `TEST_CMD` / `LINT_CMD` / `TYPECHECK_CMD`, `BASE_BRANCH`. Sans commande de check, `scripts/checks.sh` se rabat sur les scripts npm.
2. Fusionnez les fichiers signalés « déjà présents et différents » (souvent `.claude/settings.json`).
3. Remplissez `docs/kb/` (propriétaire et date en tête de chaque fichier) et adaptez `REVIEW.md`.
4. Connectez Jira (ci-dessous). Prérequis : Git, `gh` authentifié, [gitleaks](https://github.com/gitleaks/gitleaks) recommandé.

## Agents

Toutes les procédures sont dans `.agents/skills/` et toutes les règles dans `AGENTS.md` : même chemin, mêmes validations pour tous. Jira passe par le **MCP officiel Atlassian** (connexion par votre compte, aucun token dans le repo).

| Agent | Brancher Jira | Checks avant de rendre la main |
|:--|:--|:--|
| **Claude Code** | Plugin Atlassian activé dans `.claude/settings.json` : `/mcp` puis se connecter (ou `claude mcp add --transport http atlassian <URL>`) | Automatiques (hook Stop) |
| **Codex** | `.codex/config.toml` déjà présent, puis `codex mcp login atlassian` | L'agent lance `./scripts/checks.sh` |
| **Cursor** | `.cursor/mcp.json` déjà présent : activer le serveur dans les réglages MCP | idem |
| **Copilot** (VS Code, mode agent) | `.vscode/mcp.json` déjà présent : démarrer le serveur | idem |
| **Autre** | URL `https://mcp.atlassian.com/v1/mcp/authv2` ; lui faire lire `AGENTS.md` | idem |

Jira inaccessible : l'agent le dit avec la cause, n'invente rien et propose le **mode manuel** (vous collez le ticket). Statut des tests de compatibilité : [`docs/tests/multi-agents.md`](docs/tests/multi-agents.md).

## Tickets d'une API HTTP (à côté de Jira)

`read-ticket` et `create-ticket` lisent et créent aussi les tickets d'un logiciel qui expose une API HTTP (login, lecture, création en JSON) : le skill choisit la source d'après le préfixe de la clé (`KAN-12` → Jira, `INN-269` → l'API). Accès par `.agents/skills/_shared/ticket-api.sh` ([ADR-0003](docs/adr/0003-source-tickets-api-http.md)). Définir dans votre shell (jamais dans le repo, ni dans la conversation) :

```bash
export TICKET_API_URL=http://localhost:4000/api/   # dev ; la prod demande un compte dédié
export TICKET_API_MAIL=...                         # compte sans 2FA
export TICKET_API_PASSWORD=...
```

Par défaut le script parle à l'API innodev. Pour un autre logiciel, régler (voir l'en-tête de `ticket-api.sh`) : `TICKET_API_KEY_PREFIX`, `TICKET_API_LOGIN_PATH`, `TICKET_API_LOGIN_USER_FIELD`, `TICKET_API_TOKEN_JQ`, `TICKET_API_READ_PATH` (avec `{ref}`), `TICKET_API_CREATE_PATH`, `TICKET_API_CREATE_REQUIRED`. Limite : login par identifiant + mot de passe, jeton `Bearer`. Prérequis : `curl` et `jq`. Tests, sur une API simulée : `bash .agents/skills/_shared/test/ticket-api.test.sh`.

## Garde-fous

| Règle | Imposée par |
|:--|:--|
| Pas de code cassé en review | `scripts/checks.sh` : typecheck, lint, tests, `npm audit`, gitleaks (hook Stop pendant `implement-ticket`, appel manuel ailleurs) |
| Pas d'auto-validation | Review à contexte vierge (`REVIEW.md`), puis review humaine obligatoire |
| Pas de décision d'archi cachée | L'agent s'arrête et remonte ; l'ADR se décide au plan |
| Pas de secret, pas de manœuvre destructive | Permissions `deny` (`.claude/settings.json`) : `.env`, clés, `push --force`, `reset --hard`, push sur `main`/`master` |
| Pas de merge sans humain | Branch protection GitHub |

## Où est quoi

```text
AGENTS.md  CLAUDE.md  REVIEW.md   Règles communes · renvoi Claude · principes de review
.agents/skills/                   Procédures : source unique
.claude/  .cursor/                Adaptateurs générés (scripts/sync-adapters.sh) · agents et hooks Claude Code
.ticket2pr/config.env             Seule config : Jira, checks, branche de base
scripts/                          install.sh · checks.sh · where-ticket.sh · sync-adapters.sh
standards/                        Conventions, grille de review, templates (ticket, plan, ADR)
docs/                             adr/ décisions · kb/ connaissances du projet · tests/ compatibilité
```

Ajouter une procédure : créer `.agents/skills/<nom>/SKILL.md`, puis `bash scripts/sync-adapters.sh`. Ticket2PR s'applique à lui-même : un ticket, une branche `type/KEY-slug`, une PR au format du [template](.github/pull_request_template.md). Conventions : [`standards/conventions.md`](standards/conventions.md).

<div align="center"><sub>Fait chez Innodev Solutions · L'IA propose, le dev décide.</sub></div>
