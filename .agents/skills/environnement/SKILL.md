---
name: environnement
description: Donne le contexte des autres projets et micro-services liés (rôle, contrats d'API, propriétaire). À utiliser quand un ticket traverse plusieurs services.
argument-hint: "<service ou sujet>"
allowed-tools: Read Grep Glob
---

# environnement — le voisinage du projet

Lecture seule.

## Entrée
Un service ou un sujet. Sans entrée, lister les services connus.

## Étapes
1. Lire `docs/kb/environments.md` : autres projets, rôle, dépôt, contrat d'API, propriétaire.
2. Identifier les services concernés. Pour chacun, lire **uniquement** son résumé et son contrat d'API, pas son code.
3. Chemin inaccessible sur cette machine : le dire et indiquer le dépôt et le propriétaire.

## Sortie
Pour chaque service : rôle, ce que le projet en consomme ou lui fournit, contrats à respecter, risque de casse en cas de changement.

## Règles
- Ne jamais inventer le contenu d'un contrat.
- Ne pas explorer le code d'un autre dépôt sans demande du dev (et via un répertoire ajouté à la session, pas en parcourant le disque).
- Signaler si `environments.md` a plus de 6 mois : les contrats évoluent plus vite que la doc.
