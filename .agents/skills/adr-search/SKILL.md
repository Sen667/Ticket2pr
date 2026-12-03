---
name: adr-search
description: Retrouve une décision d'architecture passée dans docs/adr à partir de mots-clés (statut, date, décision en une ligne). À utiliser avant de proposer un plan ou de créer un ADR.
argument-hint: "<mots-clés>"
allowed-tools: Read Grep Glob
---

# adr-search — retrouver une décision

Lecture seule.

## Entrée
Des mots-clés.

## Étapes
1. Chercher les mots-clés (et 2 ou 3 synonymes évidents) dans `docs/adr/*.md`, sans tenir compte de la casse. Ne lire que les ADR trouvés.
2. Écarter les ADR `superseded`, sauf si l'ADR qui les remplace est lui-même listé.

## Sortie
Un ADR par ligne : `NNNN | titre | statut | date | décision en une phrase | chemin`.
Aucun résultat : « Aucun ADR ne couvre ce sujet » (on peut décider librement, ou en créer un).

## Règles
- Ne rien déduire qui ne figure pas dans l'ADR.
- Deux ADR actifs qui se contredisent : le signaler avec les deux chemins.
- Si le code contredit l'ADR, le code fait foi : le dire, l'ADR est peut-être à remplacer.
