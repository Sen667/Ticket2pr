# ADR-0003 : API HTTP générique comme source de tickets, à côté de Jira

- **Statut** : Proposé
- **Date** : 2026-12-03
- **Auteurs** : Mat
- **Lié à** : ADR-0001, ADR-0002

## Contexte
Les skills `read-ticket` et `create-ticket` ne parlent qu'à Jira (MCP Atlassian). L'équipe gère aussi ses tâches dans le cockpit de l'interface d'administration, dont l'API (`/api/admin/tasks`) produit des références `INN-<n>`. D'autres équipes ont leur propre logiciel de tickets : le mécanisme doit servir à tous. On veut que les mêmes procédures (DoR, brouillon, « oui » explicite) fonctionnent sur ces tâches.

## Décision
- Un script `.agents/skills/_shared/ticket-api.sh` (bash, `curl`, `jq`) avec trois commandes : `read`, `get` (GET limité à `admin/tasks|projects|users`) et `create`.
- Authentification par `POST /api/auth/login` avec `TICKET_API_URL`, `TICKET_API_MAIL`, `TICKET_API_PASSWORD` lus dans l'environnement. Un login par appel, aucun jeton écrit sur disque, rien d'affiché.
- Le skill choisit la source selon la clé : clé au préfixe de l'API (`TICKET_API_KEY_PREFIX`, `INN` par défaut) → API HTTP, autre clé → Jira. Les chemins, le champ de login, la lecture du jeton et les champs obligatoires de création se règlent par variables `TICKET_API_*` ; les défauts correspondent à l'API innodev. Jira n'est pas retiré.
- Écritures limitées à la création d'une tâche, et uniquement après le « oui » du dev (règle des skills et d'`AGENTS.md`).

## Alternatives écartées
- **Un serveur MCP dédié** : plus lourd à maintenir pour trois appels ; reste possible si d'autres agents en ont besoin (cf. ADR-0002).
- **Remplacer Jira** : hors besoin exprimé.
- **Commenter / changer le statut depuis le skill** : hors scope ; l'API le permet, à rouvrir par un nouvel ADR.

## Conséquences
- ✅ Même procédure et mêmes garde-fous pour les deux sources.
- ⚠️ Le login par mot de passe échoue si le compte a le 2FA : il faut un compte sans 2FA (dev) ou un compte de service dédié.
- ⚠️ Avec les réglages par défaut (API innodev), un ticket n'a pas de champ « type » : le type est porté par le titre.
- ⚠️ Premier usage prévu en dev uniquement (`localhost:4000`) ; la prod demande un compte dédié aux droits limités.
- ⚠️ Un login par appel augmente la charge sur `/auth/login` (rate limiting).

> Un ADR accepté n'est jamais modifié. Si la décision change, créer un nouvel ADR et passer celui-ci en « Remplacé par ».
