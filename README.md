<div align="center">

<img src="assets/logo.svg" alt="Ticket2PR" width="320">

# Ticket2PR

**Du ticket à la PR, sans se perdre en route.**

Une méthode et des agents IA qui accompagnent chaque dev, nouvel arrivant compris,<br>
de la création du ticket jusqu'à une PR propre, testée et documentée.

![Statut](https://img.shields.io/badge/statut-alpha-orange)
![Agents](https://img.shields.io/badge/agents-Claude_Code_·_Codex_·_Cursor_·_Copilot-6366F1)
![Tickets](https://img.shields.io/badge/tickets-Jira_·_API_HTTP-0052CC)
![GitHub](https://img.shields.io/badge/PR-GitHub-181717)

[Pourquoi](#-pourquoi) · [C'est quoi ?](#-cest-quoi-) · [Comment ça marche](#-comment-ça-marche) · [Démarrage rapide](#-démarrage-rapide) · [Agents compatibles](#-agents-compatibles) · [Commandes](#-commandes) · [Garde-fous](#-garde-fous) · [Feuille de route](#-feuille-de-route)

</div>

---

## 🎯 Pourquoi

Chaque dev a sa façon de rédiger un ticket, de nommer sa branche ou d'écrire sa PR. Résultat : des tickets incomplets, des PR difficiles à relire, et des nouveaux arrivants qui découvrent les règles au fil des reviews.

Ticket2PR donne **un chemin commun** :

- ✅ **Des tickets prêts** : l'IA vérifie qu'un ticket a des critères d'acceptation testables avant qu'on code.
- ✅ **Un plan validé** avant d'écrire une ligne, avec un test prévu par critère.
- ✅ **Des checks automatiques** (tests, lint, failles connues, secrets) avant toute review.
- ✅ **Une PR au bon format**, liée au ticket, avec une première relecture par un agent.
- ✅ **Jira toujours à jour**, sans y penser.

> **Principe : l'IA propose, le dev décide.** Rien n'est créé dans Jira ou GitHub sans validation humaine, et toute PR est approuvée par un humain.

## 🧩 C'est quoi ?

Ticket2PR n'est ni une application ni un seul skill : c'est un **kit pour agents de code** (Claude Code, Codex, Cursor, GitHub Copilot) qui assemble quatre briques.

| Brique | Rôle | Dans Ticket2PR |
|:--|:--|:--|
| 📘 **Skills** | Disent à l'agent **quoi faire** et dans quel ordre | `.agents/skills/` : `read-ticket`, `create-ticket`… |
| ⚙️ **Hooks** | Scripts automatiques, **sans IA**, déclenchés au bon moment | `commit-msg` (git), Hook Stop (checks) |
| 📏 **Règles** | Ce que **tous les agents** doivent respecter | `AGENTS.md`, `standards/`, permissions `deny` |
| 🔌 **Accès aux tickets** | Donne à l'agent **les outils** pour lire et créer des tickets | MCP officiel Atlassian pour Jira · script `ticket-api.sh` pour une API HTTP (votre propre logiciel) |

> **En une phrase :** les skills savent *quoi* faire, le MCP ou le script permet de *le faire* dans votre outil de tickets, les hooks et les règles garantissent que c'est *bien fait*.

Deux sources de tickets coexistent : **Jira** (clés comme `KAN-12`) et **n'importe quel logiciel avec une API HTTP** (clés comme `INN-269`, voir [Tickets d'une API HTTP](#tickets-dune-api-http-ex-clés-inn-n)). Le skill choisit la source d'après le préfixe de la clé. Si le MCP officiel d'Atlassian ne couvre pas tous les besoins, Ticket2PR pourra embarquer son propre MCP minimal (`get_ticket`, `update_status`, `comment`).

## 🔄 Comment ça marche

```mermaid
flowchart LR
    subgraph C["① Cadrage"]
        T["/create-ticket<br/>définition + AC"] --> A[Ticket Jira]
        A --> B["/plan-ticket KEY<br/>DoR ok ?"]
        B -. "NOT_READY" .-> T
        B --> D["Exploration du code<br/>+ ADR + plan S/M/L"]
        D --> E{Dev valide}
    end
    subgraph R["② Réalisation"]
        F["/implement-ticket KEY<br/>agent d'implémentation"] --> G["Checks auto<br/>typecheck · lint · tests"]
        G -. "KO (max 3 essais)" .-> F
        G --> I["Review agent<br/>contexte vierge"]
        I -. "écarts (max 2 tours)" .-> F
    end
    subgraph L["③ Livraison"]
        J["/pr KEY"] --> K{"Relecture<br/>humaine"}
        K --> M[Merge]
    end
    E --> F
    I --> J
```

### Les étapes

| Étape | Commande | Ce qui se passe |
|:--|:--|:--|
| **1. Ticket** | `/create-ticket` | Rédige un ticket complet (définition + critères d'acceptation testables), puis le crée dans Jira **après validation** |
| **2. Plan** | `/plan-ticket KEY` | Un agent de lecture vérifie la Definition of Ready (sinon retour au PO), un agent d'exploration repère les fichiers concernés, puis le plan est itéré avec vous : ADR si décision d'architecture, taille **S/M/L**, modèle d'implémentation choisi. Sauvegardé dans `.workflow/KEY/plan.md` + commentaire Jira |
| **3. Implémentation** | `/implement-ticket KEY` | Crée la branche `KEY-slug` et lance l'agent d'implémentation (modèle choisi au plan). Le hook Stop lance typecheck + lint + tests et renvoie l'échec à l'agent (3 essais max). Une review à contexte vierge rend `APPROVE` ou `CHANGES_REQUESTED` (2 tours max) |
| **4. PR** | `/pr KEY` | Push, PR GitHub (titre, effets de bord, tests, résumé du ticket), puis **une seule** mise à jour du ticket Jira. La PR reste relue et mergée par un humain |

Aucune étape ne s'enchaîne seule : chaque commande demande un accord explicite avant d'agir sur Jira ou GitHub.

Le ticket Jira suit le flux :

| Moment | Jira |
|:--|:--|
| Plan validé | Plan en commentaire |
| PR créée | Commentaire avec le lien vers la PR + transition configurée (`JIRA_TRANSITION_AFTER_PR`, ex. **En revue**) |
| PR mergée | **Terminé** |

> **Garde-fou de phase** : le hook Stop n'agit que lorsque `.workflow/.phase` vaut `implement`. Une conversation normale n'est jamais bloquée. L'état local du workflow (`.workflow/`) n'est jamais versionné.
>
> Détail complet, correspondance des fichiers et points à vérifier à la première utilisation : [`.claude/workflow/README.md`](.claude/workflow/README.md).

## 🚀 Démarrage rapide

**Prérequis :** Git, Node.js, un accès Jira **ou** à l'API HTTP de votre outil de tickets (`curl` et `jq` pour ce second cas), et l'un des agents de la section [Agents compatibles](#-agents-compatibles). [gitleaks](https://github.com/gitleaks/gitleaks) est recommandé pour le scan des secrets.

**1. Copier le kit dans votre projet**

```bash
cp -r .agents .claude .cursor .codex .vscode .github AGENTS.md CLAUDE.md standards hooks scripts /chemin/du/projet/
```

**2. Installer le hook git**

```bash
cd /chemin/du/projet
./scripts/install-hooks.sh
```

**3. Brancher votre outil de tickets et lancer votre agent**

- **Jira** : suivez la ligne de votre agent dans [Agents compatibles](#-agents-compatibles), puis indiquez votre projet et vos types de tickets dans [`.claude/ticket2pr.json`](.claude/ticket2pr.json) (fichier lu par tous les agents).
- **Votre propre logiciel (API HTTP)** : définissez les variables `TICKET_API_*` de la section [Tickets d'une API HTTP](#tickets-dune-api-http-ex-clés-inn-n), sans modifier le script.

**4. Activer le workflow complet (Claude Code)**

```bash
cp -r .claude/agents .claude/hooks .claude/scripts .claude/workflow .githooks docs/kb REVIEW.md /chemin/du/projet/   # si pas déjà copiés
cd /chemin/du/projet
bash .claude/workflow/install.sh
```

1. Renseignez [`.claude/workflow/config.env`](.claude/workflow/config.env) : au minimum `TEST_CMD` (et `LINT_CMD`, `TYPECHECK_CMD`), `JIRA_PROJECT_KEY`, `BASE_BRANCH`.
2. Collez [`CLAUDE.workflow.snippet.md`](CLAUDE.workflow.snippet.md) dans le `CLAUDE.md` du projet.
3. Remplissez `docs/kb/` (propriétaire et date obligatoires) et adaptez [`REVIEW.md`](REVIEW.md).
4. Prérequis : connecteur Atlassian (MCP) pour Jira et `gh` authentifié pour GitHub. Chaque membre de l'équipe lance `install.sh` une fois après son clone.
5. Redémarrez Claude Code : `/agents` doit lister `ticket-reader`, `code-explorer`, `implementer`, `reviewer`.

## 🤖 Agents compatibles

Toutes les procédures vivent dans **`.agents/skills/`** et toutes les règles dans **`AGENTS.md`** : chaque agent suit le même chemin, avec les mêmes validations humaines. L'accès à Jira passe par le **MCP officiel Atlassian** (connexion par votre compte, aucun token dans le repo).

| Agent | Brancher Jira | Lancer une procédure | Checks avant de rendre la main |
|:--|:--|:--|:--|
| **Claude Code** | `claude mcp add --transport http atlassian https://mcp.atlassian.com/v1/mcp/authv2`, puis `/mcp` pour se connecter | `/read-ticket KAN-1`, `/create-ticket …` | ⚙️ Automatiques (hook Stop) |
| **Codex** | Déjà déclaré dans `.codex/config.toml` (projet approuvé dans Codex), puis `codex mcp login atlassian` | Mentionner le skill avec `$read-ticket KAN-1`, ou le choisir via `/skills` | ✋ L'agent lance `./scripts/checks.sh` (consigne `AGENTS.md`) |
| **Cursor** | Déjà déclaré dans `.cursor/mcp.json` : activer le serveur et se connecter dans les réglages MCP | `/read-ticket KAN-1`, `/create-ticket …` (`.cursor/commands/`) | ✋ L'agent lance `./scripts/checks.sh` |
| **GitHub Copilot** (VS Code, mode agent) | Déjà déclaré dans `.vscode/mcp.json` : démarrer le serveur, la connexion s'ouvre dans le navigateur | Demander « read-ticket KAN-1 » ou choisir le skill via `/skills` | ✋ L'agent lance `./scripts/checks.sh` |
| **Autre agent** | Selon l'agent, avec l'URL `https://mcp.atlassian.com/v1/mcp/authv2` | Lui demander de lire `AGENTS.md`, puis de suivre `.agents/skills/read-ticket/SKILL.md` | ✋ Lancer `./scripts/checks.sh` à la main |

**Partout, quel que soit l'agent :**
- le hook git `commit-msg` refuse un commit sans clé de ticket ;
- le plan doit être validé avant d'implémenter, et un accord explicite est demandé avant de créer un ticket ou une PR, de commenter Jira ou d'envoyer un message ;
- si Jira est inaccessible, la procédure le dit avec la cause, n'invente rien et propose le **mode manuel** : vous collez le contenu du ticket dans la conversation.

### Tickets d'une API HTTP (ex. clés `INN-<n>`)

Les skills `read-ticket` et `create-ticket` lisent et créent aussi les tickets d'un logiciel qui expose une API HTTP (login, lecture, création en JSON), via `.agents/skills/_shared/ticket-api.sh` (ADR-0003). Définir dans votre shell (jamais dans le repo, ni dans la conversation) :

```bash
export TICKET_API_URL=http://localhost:4000/api/   # dev ; la prod demande un compte dédié
export TICKET_API_MAIL=...                         # compte sans 2FA
export TICKET_API_PASSWORD=...
```

Par défaut le script parle à l'API innodev. Pour un autre logiciel, régler (voir l'en-tête de `ticket-api.sh`) : `TICKET_API_KEY_PREFIX`, `TICKET_API_LOGIN_PATH`, `TICKET_API_LOGIN_USER_FIELD`, `TICKET_API_TOKEN_JQ`, `TICKET_API_READ_PATH` (avec `{ref}`), `TICKET_API_CREATE_PATH`, `TICKET_API_CREATE_REQUIRED`. Limite : login par identifiant + mot de passe, jeton `Bearer`.

Prérequis : l'API tourne, `jq` est installé. Tests du script, sur une API simulée : `bash .agents/skills/_shared/test/ticket-api.test.sh`.

> **État des vérifications** : la configuration est en place pour les quatre agents, mais chacun doit encore passer le [test de compatibilité](docs/tests/multi-agents.md) sur un ticket fictif avant d'être marqué ✅ vérifié.
>
> | Claude Code | Codex | Cursor | GitHub Copilot |
> |:--:|:--:|:--:|:--:|
> | 🔍 à vérifier | 🔍 à vérifier | 🔍 à vérifier | 🔍 à vérifier |

## 🧭 Commandes

Mêmes noms pour tous les agents ; la façon de les lancer dépend de l'agent (voir [Agents compatibles](#-agents-compatibles)).

| Commande | Ce qu'elle fait | Statut |
|:--|:--|:--:|
**Le pipeline**

| Commande | Ce qu'elle fait | Statut |
|:--|:--|:--:|
| `/create-ticket` | Crée un ticket guidé (bug, feature, tâche), vérifie la DoR et les doublons, puis le crée après validation | ✅ |
| `/read-ticket` | Lit le ticket en direct et vérifie qu'il est prêt (DoR) | ✅ |
| `/plan-ticket KEY` | Lit le ticket, explore le code et itère un plan avec vous (ADR, taille S/M/L, modèle) | 🚧 Claude Code |
| `/implement-ticket KEY` | Exécute le plan validé : branche, implémentation, checks, review indépendante | 🚧 Claude Code |
| `/pr KEY` | Crée la PR au bon format, liée au ticket, et met le ticket à jour | 🚧 Claude Code |

**À la demande**

| Commande | Ce qu'elle fait | Statut |
|:--|:--|:--:|
| `/adr-create` · `/adr-search` | Documente une décision d'architecture · retrouve une décision passée | 🚧 Claude Code |
| `/where-ticket KEY` | Retrouve les environnements d'un ticket depuis ses commits (script déterministe, sans IA) | 🚧 Claude Code |
| `/save-ticket KEY` | Sauvegarde le contexte de travail dans un journal local | 🚧 Claude Code |
| `/questions` · `/environnement` | Répond sur le métier et les services voisins à partir de `docs/kb/` et des ADR | 🚧 Claude Code |
| `/visual-design` | Rappelle le design system avant de toucher à l'UI | 🚧 Claude Code |
| `/incident` | Affiche le runbook d'incident (lecture seule, aucune action en prod) | 🚧 Claude Code |
| `/onboarding` | Résume le projet pour un nouvel arrivant | 🚧 Claude Code |
| `/setup` | Installe l'environnement en une commande | 📅 |

✅ disponible · 🚧 en cours (pipeline Claude Code à valider sur un ticket réel) · 📅 prévu

## 🛡️ Garde-fous

Les règles importantes sont **imposées par la configuration**, pas seulement écrites dans une consigne.

| Garde-fou | Comment |
|:--|:--|
| Pas de commit sans ticket | Hooks git `commit-msg` (refuse) et `prepare-commit-msg` (préfixe la clé depuis le nom de branche) |
| Pas de code cassé en review | `scripts/checks.sh` : tests, lint, typecheck, `npm audit`, gitleaks (3 essais max, puis la main au dev). Automatique dans Claude Code (hooks Stop et SubagentStop pendant la phase `implement`), lancé par l'agent ailleurs |
| Pas d'auto-validation | Review par un agent à contexte vierge (`REVIEW.md`), 2 tours max, puis la review humaine de la PR |
| Pas de décision d'archi cachée | Les ADR se décident au plan avec vous ; l'agent d'implémentation s'arrête et remonte au lieu de trancher |
| Pas de secret lu ou commité | Permissions `deny` sur `.env`, clés, certificats + gitleaks |
| Pas de manœuvre destructive | `git push --force`, push direct sur `main`/`master`, `reset --hard`, `npm publish` bloqués |
| Pas de merge sans humain | Branch protection GitHub |
| Pas de données réelles | Règle `AGENTS.md`, vérifiée par la review |

## 📐 Conventions en bref

```text
Branche   feat/TMS-142-export-cmr-pdf
Commit    feat(TMS-142): ajouter l'export PDF de la lettre de voiture
```

| Taille | Critères |
|:--:|:--|
| **S** | 1 à 3 fichiers, pas de migration |
| **M** | Plusieurs fichiers dans un même module |
| **L** | Plusieurs modules, migration SQL, auth, multi-tenant ou sécurité |

Tout le détail : [`standards/conventions.md`](standards/conventions.md)

## 📦 Dans la boîte

```text
ticket2pr/
├── AGENTS.md                  Règles communes pour tous les agents IA
├── CLAUDE.md                  Renvoie vers AGENTS.md
├── .agents/skills/            Procédures communes (source unique)
│   └── _shared/               ticket-api.sh (accès à une API de tickets HTTP) + tests sur API simulée
├── .claude/
│   ├── settings.json          Hooks Stop/SubagentStop + permissions deny
│   ├── ticket2pr.json         Projet Jira et correspondance des types
│   ├── skills/                Skills Claude Code (pipeline + à la demande)
│   ├── agents/                ticket-reader, code-explorer, implementer, reviewer
│   ├── hooks/                 stop-checks.sh, run-checks.sh
│   ├── scripts/               where-ticket.sh
│   └── workflow/              config.env, install.sh, README du workflow
├── .githooks/                 commit-msg, prepare-commit-msg
├── REVIEW.md                  Principes de review de l'agent reviewer
├── CLAUDE.workflow.snippet.md Bloc à coller dans le CLAUDE.md du projet
├── docs/kb/                   Base de connaissances (métier, environnements, runbooks)
├── .cursor/                   Commandes Cursor + MCP Jira
├── .codex/config.toml         MCP Jira pour Codex
├── .vscode/mcp.json           MCP Jira pour GitHub Copilot
├── standards/
│   ├── conventions.md         Tickets, branches, commits, tailles, doc
│   ├── review-grid.md         Grille de relecture (bloquant → détail)
│   └── templates/             Ticket (bug, feature, tâche), plan, ADR
├── hooks/commit-msg           Clé de ticket obligatoire
├── scripts/                   Checks, hook Stop, installation
├── docs/adr/                  Décisions d'architecture
├── docs/tests/                Test de compatibilité multi-agents
└── .github/                   Template de PR + instructions Copilot
```

## 🗺️ Feuille de route

- [x] Socle automatique : hook commit, checks, permissions, template de PR
- [x] Standards, templates et `AGENTS.md`
- [x] `/read-ticket`, `/create-ticket`
- [x] Compatibilité multi-agents : Claude Code, Codex, Cursor, GitHub Copilot ([ADR-0002](docs/adr/0002-compatibilite-multi-agents.md))
- [x] Tickets d'une API HTTP générique à côté de Jira : lecture et création, tests sur API simulée ([ADR-0003](docs/adr/0003-source-tickets-api-http.md))
- [ ] Vérifier `ticket-api.sh` sur une vraie API (login, lecture, création) et ajouter commentaire / changement de statut si besoin
- [ ] Vérifier chaque agent sur un ticket fictif ([test](docs/tests/multi-agents.md))
- [ ] Accès Jira : valider le MCP officiel Atlassian, sinon MCP Ticket2PR minimal
- [x] Workflow Claude Code : `/plan-ticket`, `/implement-ticket`, `/pr`, agents (lecture, exploration, implémentation, review), hooks de checks
- [x] Commandes à la demande : `/adr-create`, `/adr-search`, `/where-ticket`, `/save-ticket`, `/questions`, `/environnement`, `/visual-design`, `/incident`, `/onboarding`
- [ ] Valider le workflow sur un ticket réel (hook SubagentStop, modèle par ticket, noms des outils Jira : [points à vérifier](.claude/workflow/README.md))
- [ ] Porter `/plan-ticket`, `/implement-ticket` et `/pr` vers `.agents/skills/` pour Codex, Cursor et Copilot
- [ ] `/setup`
- [ ] Pilote sur 3 à 5 vrais tickets (S, M, L)
- [ ] Notifications Slack / Teams

## 🤝 Contribuer

Ticket2PR s'applique à lui-même : chaque évolution passe par un ticket, une branche `feat/T2P-xx-…` et une PR au format du [template](.github/pull_request_template.md). Les décisions structurantes sont documentées dans [`docs/adr/`](docs/adr/).

<div align="center">
<sub>Fait chez Innodev Solutions · L'IA propose, le dev décide.</sub>
</div>
