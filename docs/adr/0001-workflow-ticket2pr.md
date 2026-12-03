# ADR-0001 : Workflow Ticket2PR (Jira + GitHub + Claude Code)

- **Statut** : Proposé
- **Date** : 2026-12-03
- **Auteurs** : Mat
- **Lié à** : tableau « Ticket2PR : workflow IA du ticket à la PR »

## Contexte
Les devs, et en particulier les nouveaux arrivants, n'ont pas de méthode commune pour créer un ticket, le faire vivre et aboutir à une PR au bon format. On veut un accompagnement par des agents IA, sans perdre le contrôle humain.

## Décision
- **Jira** est la seule source de vérité des tickets. Les copies locales (`/save-ticket`) sont des caches gitignorés.
- **GitHub** porte le code et les PR ; une approbation humaine est obligatoire (branch protection).
- Les skills, hooks et permissions **Claude Code** sont versionnés dans `.claude/` du repo ; les règles communes sont dans `AGENTS.md`, lisible par tous les agents.
- Ce qui peut être vérifié par un outil (tests, lint, CVE, secrets, format de commit) l'est par un script, pas par l'IA.
- L'accès au ticketing passe par une couche minimale (`get_ticket`, `update_status`, `comment`) pour pouvoir changer d'outil plus tard.

## Alternatives écartées
- **Outil 100 % IA sans scripts** : écarté, moins fiable et plus coûteux que des checks déterministes.
- **Compatibilité tous outils dès le départ** : reportée ; la couche d'accès rend l'ajout d'un adaptateur possible plus tard.

## Conséquences
- ✅ Un setup reproductible, versionné avec le code.
- ✅ Des garde-fous imposés par la configuration, pas seulement par des consignes.
- ⚠️ Dépendance à Claude Code pour les skills (les règles d'AGENTS.md restent portables).
