---
name: save-ticket
description: Sauvegarde le contexte d'exploration en cours (fichiers lus, hypothèses, décisions, prochaine étape) dans un .md local quand on change de ticket ou de scope, pour reprendre sans refaire l'exploration.
argument-hint: "<KEY-123>"
disable-model-invocation: true
---

# save-ticket — mettre le contexte de côté

> `<STATE>` = dossier d'état du repo, hors du repo : sortie de `ticket2pr-state dir`.

Écrit un journal de travail local dans `<STATE>/` (hors du repo, jamais versionné). Ce n'est pas une source de vérité : le ticket reste seul maître du périmètre, du plan et du statut.

## Entrée
La clé du ticket. Sans clé, la déduire de la branche courante, sinon la demander.

## Étapes
1. Écrire `<STATE>/<KEY>/context-<AAAA-MM-JJ-HHMM>.md` avec exactement ces sections :
   ```
   # Contexte <KEY> : <date et heure>
   ## Où j'en suis
   (3 lignes max : phase du workflow, dernière action)
   ## Ce qui a été exploré
   - <fichier ou module> : <ce qu'on y a appris, en une ligne>
   ## Hypothèses et décisions provisoires
   - <chose> (fait | déduction | à vérifier)
   ## Impasses
   - <ce qui a été essayé et écarté, avec la raison>
   ## Prochaine étape
   - <action précise>
   ```
2. Distinguer ce qui a été lu (fait) de ce qui est déduit.
3. S'il reste du code non commité, le dire et proposer un commit WIP ou un `git stash` nommé avec la clé.

## Sortie
Le chemin du fichier. `plan-ticket` le relit à la reprise.

## Règles
- Ne rien recopier de ce qui figure déjà dans le ticket : y renvoyer.
- Pas de commit ni de stash sans accord du dev.
