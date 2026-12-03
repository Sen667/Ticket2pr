---
name: save-ticket
description: Sauvegarde le contexte d'exploration en cours (fichiers lus, hypothèses, décisions, prochaine étape) dans un .md local quand on change de ticket ou de scope, pour pouvoir reprendre sans refaire l'exploration.
argument-hint: "<KEY-123>"
disable-model-invocation: true
---

# /save-ticket : mettre le contexte de côté

Ticket concerné : $ARGUMENTS (si vide, déduis la clé de la branche courante, sinon demande-la).

Ce fichier est un **journal de travail local**, pas une source de vérité. Le ticket (Jira) reste la seule source de vérité pour le périmètre, le plan et le statut. Ne recopie dans ce fichier rien qui y figure déjà : renvoie-y.

## Étapes
1. Écris `.workflow/<KEY>/context-<AAAA-MM-JJ-HHMM>.md` avec exactement ces sections :
   ```
   # Contexte <KEY> : <date et heure>
   ## Où j'en suis
   (3 lignes maximum : phase du workflow, dernière action)
   ## Ce qui a été exploré
   - <fichier ou module> : <ce qu'on y a appris, en une ligne>
   ## Hypothèses et décisions provisoires
   - <chose> (fait | déduction | à vérifier)
   ## Impasses
   - <ce qui a été essayé et écarté, avec la raison>
   ## Prochaine étape
   - <action précise>
   ```
2. Distingue toujours ce qui a été lu (fait) de ce qui est déduit.
3. Si du code non commité existe, dis-le et propose un commit WIP ou un `git stash` nommé avec la clé. Ne le fais pas sans accord.
4. Confirme le chemin du fichier. `/plan-ticket` le relit automatiquement à la reprise.
