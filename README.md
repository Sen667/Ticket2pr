<div align="center">

<img src="assets/logo.svg" alt="Ticket2PR" width="320">

# Ticket2PR

**Du ticket à la PR, sans se perdre en route.**

Une méthode et des agents IA qui accompagnent chaque dev, nouvel arrivant compris,<br>
de la création du ticket jusqu'à une PR propre, testée et documentée.

![Statut](https://img.shields.io/badge/statut-alpha-orange)
![Agents](https://img.shields.io/badge/agents-Claude_Code_·_Codex_·_Cursor_·_Copilot-6366F1)
![Jira](https://img.shields.io/badge/tickets-Jira-0052CC)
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
| 🔌 **MCP** | Donne à l'agent **les outils** pour agir sur Jira | MCP officiel Atlassian |

> **En une phrase :** les skills savent *quoi* faire, le MCP permet de *le faire* dans Jira, les hooks et les règles garantissent que c'est *bien fait*.

Si le MCP officiel d'Atlassian ne couvre pas tous les besoins, Ticket2PR embarquera son propre MCP minimal (`get_ticket`, `update_status`, `comment`), qui permettra aussi de brancher un autre outil de ticketing plus tard.

## 🔄 Comment ça marche

```mermaid
flowchart LR
    subgraph C["① Cadrage"]
        A[Ticket Jira] --> B["/read-ticket<br/>DoR ok ?"]
        B --> D["/plan<br/>exploration + plan"]
        D --> E{Dev valide}
    end
    subgraph R["② Réalisation"]
        F[Implémentation] --> G["Checks auto<br/>tests · lint · CVE · secrets"]
        G --> H[Doc à jour]
        H --> I["Review agent<br/>contexte vierge"]
        I -. "écarts (max 2 tours)" .-> F
    end
    subgraph L["③ Livraison"]
        J["/pr"] --> K{"Relecture<br/>humaine"}
        K --> M[Merge]
    end
    E --> F
    I --> J
```

Le ticket Jira suit automatiquement le flux :

| Moment | Statut Jira |
|:--|:--|
| Plan validé | **En cours** + plan en commentaire |
| PR créée | **En revue** + lien vers la PR |
| PR mergée | **Terminé** |

## 🚀 Démarrage rapide

**Prérequis :** Git, Node.js, un accès Jira et l'un des agents de la section [Agents compatibles](#-agents-compatibles). [gitleaks](https://github.com/gitleaks/gitleaks) est recommandé pour le scan des secrets.

**1. Copier le kit dans votre projet**

```bash
cp -r .agents .claude .cursor .codex .vscode .github AGENTS.md CLAUDE.md standards hooks scripts /chemin/du/projet/
```

**2. Installer le hook git**

```bash
cd /chemin/du/projet
./scripts/install-hooks.sh
```

**3. Brancher Jira et lancer votre agent**

Suivez la ligne de votre agent dans [Agents compatibles](#-agents-compatibles). Indiquez ensuite votre projet Jira et vos types de tickets dans [`.claude/ticket2pr.json`](.claude/ticket2pr.json) (fichier lu par tous les agents).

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

> **État des vérifications** : la configuration est en place pour les quatre agents, mais chacun doit encore passer le [test de compatibilité](docs/tests/multi-agents.md) sur un ticket fictif avant d'être marqué ✅ vérifié.
>
> | Claude Code | Codex | Cursor | GitHub Copilot |
> |:--:|:--:|:--:|:--:|
> | 🔍 à vérifier | 🔍 à vérifier | 🔍 à vérifier | 🔍 à vérifier |

## 🧭 Commandes

Mêmes noms pour tous les agents ; la façon de les lancer dépend de l'agent (voir [Agents compatibles](#-agents-compatibles)).

| Commande | Ce qu'elle fait | Statut |
|:--|:--|:--:|
| `/create-ticket` | Crée un ticket guidé (bug, feature, tâche), vérifie la DoR et les doublons, puis le crée après validation | ✅ |
| `/read-ticket` | Lit le ticket en direct et vérifie qu'il est prêt (DoR) | ✅ |
| `/plan` | Explore le code et propose un plan au format fixe | 🚧 |
| `/adr-create` | Documente une décision d'architecture | 🚧 |
| `/pr` | Crée la PR au bon format, liée au ticket | 🚧 |
| `/where-ticket` | Retrouve la branche et l'environnement d'un ticket | 📅 |
| `/save-ticket` | Sauvegarde le contexte de travail en local | 📅 |
| `/incident` | Affiche la procédure d'incident (lecture seule) | 📅 |
| `/onboarding` | Résume le projet pour un nouvel arrivant | 📅 |
| `/setup` | Installe l'environnement en une commande | 📅 |

✅ disponible · 🚧 en cours · 📅 prévu

## 🛡️ Garde-fous

Les règles importantes sont **imposées par la configuration**, pas seulement écrites dans une consigne.

| Garde-fou | Comment |
|:--|:--|
| Pas de commit sans ticket | Hook git `commit-msg` |
| Pas de code cassé en review | `scripts/checks.sh` : tests, lint, typecheck, `npm audit`, gitleaks (3 essais max, puis la main au dev). Automatique dans Claude Code (hook Stop), lancé par l'agent ailleurs |
| Pas de secret lu ou commité | Permissions `deny` sur `.env`, clés, certificats + gitleaks |
| Pas de manœuvre destructive | `git push --force`, `reset --hard`, `npm publish` bloqués |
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
├── .claude/
│   ├── settings.json          Hook Stop + permissions deny
│   ├── ticket2pr.json         Projet Jira et correspondance des types
│   └── skills/                Adaptateurs Claude Code → .agents/skills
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
- [ ] Vérifier chaque agent sur un ticket fictif ([test](docs/tests/multi-agents.md))
- [ ] Accès Jira : valider le MCP officiel Atlassian, sinon MCP Ticket2PR minimal
- [ ] `/plan`, `/pr`, agent de review, `/adr-create`
- [ ] Commandes à la demande : `/where-ticket`, `/save-ticket`, `/incident`, `/onboarding`, `/setup`
- [ ] Pilote sur 3 à 5 vrais tickets (S, M, L)
- [ ] Notifications Slack / Teams

## 🤝 Contribuer

Ticket2PR s'applique à lui-même : chaque évolution passe par un ticket, une branche `feat/T2P-xx-…` et une PR au format du [template](.github/pull_request_template.md). Les décisions structurantes sont documentées dans [`docs/adr/`](docs/adr/).

<div align="center">
<sub>Fait chez Innodev Solutions · L'IA propose, le dev décide.</sub>
</div>
