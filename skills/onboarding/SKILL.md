---
name: onboarding
description: "Donne à quelqu'un qui découvre le projet un récap : périmètre, langage métier, exceptions, référents, par où commencer. À utiliser pour un nouvel arrivant ou un changement de projet."
allowed-tools: Read Grep Glob
---

# onboarding — récap du projet

Lecture seule.

## Entrée
Aucune.

## Étapes
1. Lire `docs/kb/onboarding.md`, puis `README.md` et `AGENTS.md` / `CLAUDE.md` du repo.
2. Relever la date de mise à jour de `docs/kb/onboarding.md`.

## Sortie
25 lignes maximum, dans cet ordre :
- **Ce que fait le projet** et pour qui (3 lignes) ;
- **Périmètre** : dedans, dehors ;
- **Langage métier** : 8 à 10 termes avec leur définition ;
- **Exceptions et pièges** connus ;
- **Référents** : qui consulter pour quoi (tels qu'écrits dans le fichier) ;
- **Pour commencer** : lancer le projet, les checks (`ticket2pr-checks`, config : `ticket2pr-config`) et le flux `/ticket2pr:create-ticket` → `/ticket2pr:plan-ticket` → `/ticket2pr:implement-ticket` → `/ticket2pr:pr`.

Terminer en proposant `/ticket2pr:questions` pour toute question précise.

## Règles
- Fichier vide ou de plus de 6 mois : le dire et indiquer ce qui manque, sans combler avec des suppositions.
