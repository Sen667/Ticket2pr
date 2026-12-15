<div align="center">

<img src="assets/logo.svg" alt="Ticket2PR" width="260">

# Ticket2PR

**Du ticket à la PR avec Claude Code, sans se perdre en route.**

</div>

Un plugin Claude Code installé **une fois par machine** : il est actif dans tous vos repos, sans rien copier dedans. Il lit les tickets de votre outil (API HTTP), cadre un plan avec vous, fait implémenter puis relire le code par des agents, et prépare la PR. **L'IA propose, le dev décide** : rien n'est créé, poussé ni publié sans votre accord explicite.

Fonctionne avec Claude Code en ligne de commande et dans l'app Desktop (sessions locales). Pas dans les sessions cloud claude.ai/code.

## Installer

Une commande installe Ticket2PR **et le setup IA de l'équipe** (idempotente, la relancer complète ce qui manque) :

```bash
curl -fsSL https://raw.githubusercontent.com/Mathis1-H/Ticket2pr/main/install.sh -o /tmp/ticket2pr-install.sh
less /tmp/ticket2pr-install.sh   # le lire avant de le lancer
bash /tmp/ticket2pr-install.sh   # --minimal : sans les optionnels ; --yes : sans questions
```

| Installé | Comment |
|---|---|
| caveman, ponytail, context7 | **dépendances** de `plugin.json` : installées avec Ticket2PR, qui ne se charge pas sans elles |
| claude-mem, playwright, github, floorplan | optionnels, par le script (`--minimal` pour les ignorer) |
| OpenSpec 2.2.0 | `npm i -g`, après accord |
| Préférences de dev partagées | `standards/claude-global.md`, importé par une ligne dans `~/.claude/CLAUDE.md`, après accord |

Sans le script : `claude plugin marketplace add JuliusBrussee/caveman`, `… DietrichGebert/ponytail`, `… Mathis1-H/Ticket2pr`, puis `claude plugin install ticket2pr@ticket2pr` (les catalogues des dépendances doivent être ajoutés avant).

Ensuite : `/ticket2pr:help` explique tout et vérifie l'installation ; dans n'importe quel repo, `/ticket2pr:setup`. Il crée la config globale, vérifie l'accès à l'API de tickets, propose les interdictions de sécurité et, si vous le voulez, une config propre au repo.

Identifiants de l'API : dans votre shell, **jamais dans un fichier de config ni dans la conversation** :

```bash
export TICKET_API_MAIL="..."   # compte dédié recommandé, sans 2FA
export TICKET_API_PASSWORD="$(security find-generic-password -s ticket2pr -w)"   # trousseau macOS
```

Prérequis : `git`, `curl`, `jq`, `gh` authentifié (pour `/ticket2pr:pr`), [gitleaks](https://github.com/gitleaks/gitleaks) recommandé.

Mettre à jour : `claude plugin marketplace update ticket2pr` puis `/plugin` (ou `claude plugin update ticket2pr@ticket2pr`).

## Le flux

```text
create-ticket → read-ticket → plan-ticket → implement-ticket → pr → review humaine → merge
   ticket        DoR ok ?      plan validé     code + checks      PR
                                              + review agent
```

| Commande | Ce qu'elle fait |
|:--|:--|
| `/ticket2pr:create-ticket` | Rédige un ticket (AC testables), le crée dans l'outil **après votre « oui »** |
| `/ticket2pr:read-ticket KEY` | Lit le ticket en direct, vérifie la Definition of Ready |
| `/ticket2pr:plan-ticket KEY` | Explore le code, itère un plan avec vous (ADR, taille S/M/L, modèles). Passe par OpenSpec si le repo a un dossier `openspec/` |
| `/ticket2pr:implement-ticket KEY [--model X] [--review-model Y]` | Branche, agent d'implémentation, checks (3 essais max), review à contexte vierge (2 tours max) |
| `/ticket2pr:pr KEY` | PR au bon format ; **push et création seulement après votre « oui »** ; texte de mise à jour du ticket |
| `/ticket2pr:adr-create` · `adr-search` | Tracer / retrouver une décision d'architecture (`docs/adr/` du repo) |
| `/ticket2pr:questions` · `environnement` · `onboarding` · `incident` · `visual-design` | Répondent depuis `docs/kb/` et `docs/adr/` du repo, s'ils existent |
| `/ticket2pr:where-ticket KEY` · `save-ticket KEY` | Environnements d'un ticket (script) · journal de travail local |
| `/ticket2pr:setup` | Configuration et vérification |

## Configuration

Trois niveaux, le dernier l'emporte (modèle commenté : [`config.example.env`](config.example.env)) :

1. `~/.config/ticket2pr/config.env` : global (URL de l'API, préfixe des clés) ;
2. `<repo>/.ticket2pr/config.env` : optionnel (checks, branche de base, environnements) ;
3. détection automatique : branche de base depuis `origin/HEAD`, checks depuis les scripts npm.

`ticket2pr-config` affiche la config effective (secrets masqués). L'état du circuit (plan, reviews, phase) est hors du repo : `~/.local/state/ticket2pr/<repo>-<hash>/` (`ticket2pr-state dir`).

API de tickets : par défaut l'API interne (`INN-269`, login par mail + mot de passe, jeton `Bearer`). Pour un autre outil, régler les `TICKET_API_*` optionnels (en-tête de [`lib/ticket-api.sh`](lib/ticket-api.sh)). Le plugin lit et crée les tickets ; il n'écrit pas dans un ticket existant.

## Garde-fous

| Règle | Imposée par |
|:--|:--|
| Pas de code cassé en review | `ticket2pr-checks` : typecheck, lint, tests, `npm audit`, gitleaks (hook Stop pendant `implement-ticket` seulement) |
| Pas d'auto-validation | Review à contexte vierge ([`REVIEW.md`](REVIEW.md) ou celui du repo), puis review humaine obligatoire |
| Pas de décision d'archi cachée | L'agent s'arrête et remonte ; l'ADR se décide au plan |
| Pas de push ni de PR sans accord | `/ticket2pr:pr` demande avant `git push` et `gh pr create` |
| Pas de secret, pas de manœuvre destructive | Interdictions ajoutées par `/ticket2pr:setup` à `~/.claude/settings.json` : `.env`, clés, `push --force`, `reset --hard`, push sur `main` / `master` |
| Pas de merge sans humain | Branch protection GitHub |

Le hook tourne dans toutes vos sessions mais ne fait rien hors de la phase `implement` d'un ticket.

## Où est quoi

```text
.claude-plugin/     plugin.json (manifeste) · marketplace.json (catalogue, source "./")
skills/             Procédures (/ticket2pr:<nom>)
agents/             ticket-reader · code-explorer · implementer · reviewer
hooks/              Stop / SubagentStop → checks pendant implement-ticket
bin/                ticket2pr-checks · -config · -state · -ticket-api · -where · -adr-number (PATH du Bash tool)
lib/                common.sh (config, état) · ticket-api.sh
standards/          Conventions, grille de review, templates (ticket, plan, ADR, PR, docs/kb)
tests/              ticket-api.test.sh · stop-hook.test.sh
docs/adr/           Décisions du plugin
```

Développer le plugin : voir [`CLAUDE.md`](CLAUDE.md). Conventions : [`standards/conventions.md`](standards/conventions.md).

<div align="center"><sub>Fait chez Innodev Solutions · L'IA propose, le dev décide.</sub></div>
