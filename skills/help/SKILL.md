---
name: help
description: Explique Ticket2PR et le setup IA installé avec lui (plugins, commandes, flux du ticket à la PR, configuration, garde-fous) et vérifie ce qui est actif sur cette machine. À utiliser quand le dev demande comment ça marche, quoi lancer, ou si son installation est complète.
argument-hint: "[sujet : flux | commandes | config | outils | état]"
allowed-tools: Read Bash(ticket2pr-config) Bash(claude plugin list *) Bash(command -v *) Bash(openspec --version) Bash(gh auth status)
---

# help — comprendre Ticket2PR et le setup IA

Lecture seule : explique et vérifie, ne modifie rien. Sujet demandé : $ARGUMENTS (vide = tout, en version courte).

## 1. Vérifier l'état (toujours, en silence, puis résumer)
- Plugins : `claude plugin list --json` → actifs parmi `ticket2pr@ticket2pr`, `caveman@caveman`, `ponytail@ponytail`, `context7@anthropic-plugin-directory` (obligatoires) et `claude-mem@thedotmack`, `playwright@anthropic-plugin-directory`, `github@anthropic-plugin-directory`, `floorplan@floorplan` (optionnels).
- Outils : `command -v openspec bun gh jq curl`, `gh auth status`.
- Config : `ticket2pr-config` (ne jamais afficher autre chose que « défini » / « absent » pour les identifiants).
- Préférences partagées : présence de la ligne `@…/ticket2pr/CLAUDE.ticket2pr.md` dans `~/.claude/CLAUDE.md`.

Résumé en une ligne par élément : `✔ actif` / `⚠ absent : <commande pour l'installer>`. Pour ce qui manque : `bash install.sh` (dans le repo du plugin) ou `/ticket2pr:setup`.

## 2. Expliquer (selon le sujet, sinon tout en 30 lignes maximum)

**Flux** (du ticket à la PR, l'IA propose, le dev décide) :
```
/ticket2pr:create-ticket → read-ticket KEY → plan-ticket KEY → implement-ticket KEY → pr KEY → review humaine → merge
                           DoR ok ?          plan validé        code + checks + review   PR après « oui »
```

**Commandes** : `create-ticket`, `read-ticket`, `plan-ticket`, `implement-ticket [--model X] [--review-model Y]`, `pr`, `where-ticket`, `save-ticket`, `adr-create`, `adr-search`, `questions`, `environnement`, `onboarding`, `incident`, `visual-design`, `setup`, `help` (toutes préfixées `/ticket2pr:`). Une ligne chacune, d'après leur `description`.

**Outils installés avec Ticket2PR**, et quand s'en servir :
| Outil | Rôle | Usage |
|---|---|---|
| caveman | réponses courtes | `/caveman lite\|full\|ultra`, « stop caveman » |
| ponytail | code minimal, revue | `/ponytail-review` |
| context7 | doc à jour des bibliothèques | automatique, ou « utilise context7 » |
| OpenSpec | plan de dev versionné | repos avec `openspec/` (utilisé par `plan-ticket`) |
| claude-mem | mémoire entre sessions | recherche d'une décision passée |
| playwright | navigateur | vérifier un écran |
| github | issues, PR | nécessite une connexion GitHub |
| floorplan | carte d'un repo | vue d'ensemble |

**Config** : `~/.config/ticket2pr/config.env` < `.ticket2pr/config.env` du repo < variables exportées < détection automatique. `ticket2pr-config` montre la config effective. Identifiants de l'API (`TICKET_API_MAIL`, `TICKET_API_PASSWORD`) : dans le shell uniquement.

**Garde-fous** : aucun ticket créé, push, PR ni écriture de config globale sans « oui » ; checks automatiques pendant `implement-ticket` (3 essais) ; review à contexte vierge (2 tours) ; interdictions (`.env`, `push --force`, push sur `main`) posées par `/ticket2pr:setup`.

## Règles
- Ne rien installer ni modifier : proposer la commande.
- Ne citer que ce qui existe (vérifié à l'étape 1) ; un outil absent est signalé comme absent.
