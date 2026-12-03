---
name: onboarding
description: "Donne à quelqu'un qui découvre le projet un récap : périmètre, langage métier, exceptions, référents, par où commencer. À utiliser pour un nouvel arrivant ou un changement de projet."
allowed-tools: Read Grep Glob
---

# /onboarding : récap du projet

## Étapes
1. Lis `docs/kb/onboarding.md`, puis le `README.md` du dépôt et `CLAUDE.md`.
2. Produis un récap de 25 lignes maximum, dans cet ordre :
   - **Ce que fait le projet** et pour qui (3 lignes) ;
   - **Périmètre** : ce qui est dedans, ce qui est dehors ;
   - **Langage métier** : les 8 à 10 termes qui reviennent, avec leur définition ;
   - **Exceptions et pièges** connus ;
   - **Référents** : qui consulter pour quoi (noms et rôles tels qu'écrits dans le fichier) ;
   - **Pour commencer** : comment lancer le projet, les checks (`.claude/workflow/config.env`) et le workflow (`/create-ticket` → `/plan-ticket` → `/implement-ticket` → `/pr`).
3. Cite la date de mise à jour de `docs/kb/onboarding.md`. Si elle a plus de 6 mois, ou si le fichier est vide, dis-le et indique ce qui manque au lieu de combler avec des suppositions.
4. Termine en proposant `/questions` pour toute question précise.
