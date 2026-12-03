# 0003. Consolider le workflow en une seule pile

- **Statut** : proposed
- **Date** : 2026-12-03
- **Ticket** : KAN-0003
- **Décideurs** : à valider par l'équipe

## Contexte
Deux piles s'étaient superposées (KAN-2 puis KAN-0003) : deux hooks `commit-msg` en conflit sur `core.hooksPath`, deux scripts de checks, deux hooks Stop, deux configs (`ticket2pr.json`, `config.env`), deux gabarits de PR, deux formats de plan, deux grilles S/M/L, trois formats de commit, et seulement 2 skills sur 14 partagés entre agents. Les installateurs se disputaient `core.hooksPath`.

## Options considérées
### Option A : garder les deux piles et documenter la différence
- Pour : aucun changement.
- Contre : les agents suivent des consignes contradictoires, la doc reste longue.

### Option B : une seule pile, procédures dans `.agents/skills/`, adaptateurs générés
- Pour : une source par sujet, vérifiable par script, README court.
- Contre : migration des chemins ; `plan-ticket`, `implement-ticket`, `pr` restent propres à Claude Code.

## Décision
Option B. Amende l'ADR-0002 (§2 : adaptateurs désormais générés par `scripts/sync-adapters.sh` ; §6 : le hook Stop appelle `scripts/checks.sh`, aussi utilisé par les autres agents).
- Config unique : `.ticket2pr/config.env`. Scripts : `scripts/` (`checks.sh`, `install.sh`, `where-ticket.sh`, `sync-adapters.sh`). Hooks git : supprimés (la clé de ticket dans les commits reste une règle de `AGENTS.md`, non imposée par un hook).
- Commit `type(KEY): message`, branche `type/KEY-slug`, grille S/M/L de `standards/conventions.md`, plan `standards/templates/plan.md`, PR `.github/pull_request_template.md`.

## Conséquences
- Ce qui devient plus facile : ajouter un skill (un fichier, puis `sync-adapters.sh`), onboarder un agent.
- Ce qui devient plus difficile : modifier un adaptateur à la main (il serait écrasé).
- À surveiller : la dérive des adaptateurs, détectée par `scripts/checks.sh` (`sync-adapters.sh --check`) ; porter `plan-ticket`, `implement-ticket`, `pr` vers `.agents/skills/` si Codex, Cursor ou Copilot en ont besoin.
