---
name: where-ticket
description: Indique dans quels environnements un ticket se trouve, à partir des commits qui portent son numéro (branches, tags, correspondance branche vers environnement). Déterministe, sans raisonnement LLM.
argument-hint: "<KEY-123>"
allowed-tools: Bash(ticket2pr-where *)
---

# where-ticket — où en est le ticket ?

Lecture seule, déterministe : tout le travail est fait par le script.

## Entrée
Une clé de ticket.

## Étapes
1. Exécuter exactement : `ticket2pr-where <KEY>`.

## Sortie
La sortie du script telle quelle, puis une ligne de synthèse (ex. « Présent en dev et recette, pas en prod »).

## Règles
- Ne rien interpréter d'autre.
- Aucun commit trouvé : le dire et rappeler que la clé doit figurer dans le message de commit (`type(KEY): message`).
- Les correspondances branche → environnement se règlent dans `ENV_BRANCH_MAP` (config : `ticket2pr-config`, `/ticket2pr:setup` pour la changer).
