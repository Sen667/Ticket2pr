# Architecture Decision Records

Une décision d'architecture = un fichier `NNNN-slug.md`, numéroté dans l'ordre de création, jamais réécrit : on la remplace par un nouvel ADR et on passe l'ancien en `superseded by NNNN`.

- Créer : `/ticket2pr:adr-create <titre>` (pendant le plan, avec l'humain).
- Chercher : `/ticket2pr:adr-search <mots-clés>`.
- Modèle : `0000-template.md`.

## Index

| N° | Titre | Statut | Date | Ticket |
|----|-------|--------|------|--------|
| 0001 | Workflow Ticket2PR (Jira + GitHub + Claude Code) | proposé | 2026-12-03 | — |
| 0002 | Compatibilité multi-agents | superseded by 0004 | 2026-12-03 | KAN-2 |
| 0003 | Consolider le workflow en une seule pile | proposed | 2026-12-03 | KAN-0003 |
| 0004 | Plugin Claude Code global, API de tickets seule | accepted | 2026-12-14 | — |
