---
name: questions
description: Répond à une question propre au projet (métier, exceptions, règles de gestion, choix passés) à partir de docs/kb et des ADR, en citant ses sources et en vérifiant contre le code.
argument-hint: "<question>"
allowed-tools: Read Grep Glob
---

# questions — base de connaissances du projet

Lecture seule.

## Entrée
Une question.

## Étapes
1. Chercher dans `docs/kb/` (en commençant par `docs/kb/questions.md`) et dans `docs/adr/`.
2. Vérifier contre le code quand l'affirmation est vérifiable (nom de règle, valeur, comportement).

## Sortie
La réponse, avec pour chaque source : chemin, date de mise à jour (`maj:`) et propriétaire (`proprietaire:`). Toujours séparer ce qui est **documenté**, **vérifié dans le code** et **déduit**.

## Règles
- Doc et code divergent : le code fait foi. Donner les deux et signaler la doc périmée avec son propriétaire.
- Source de plus de 6 mois : « source ancienne, à confirmer ».
- Aucune réponse trouvée : « Je n'ai pas trouvé de réponse dans la base de connaissances », indiquer qui interroger (propriétaire du fichier le plus proche) et proposer d'ajouter l'entrée à `docs/kb/questions.md` une fois la réponse connue.
