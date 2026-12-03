---
name: create-ticket
description: Rédige un ticket complet (définition + critères d'acceptation testables) à partir d'un besoin libre, puis le crée dans Jira après validation. Point d'entrée du workflow.
argument-hint: "<description libre du besoin>"
disable-model-invocation: true
---

# /create-ticket : définition + Acceptance Criteria

Besoin exprimé : $ARGUMENTS

Objectif : produire un ticket qui passera la Definition of Ready de l'agent `ticket-reader`. Un ticket flou coûte plus cher à corriger au plan qu'à écrire proprement ici.

## Étapes
1. Si le besoin est trop vague pour écrire un critère testable, pose au maximum 3 questions précises, en un seul message. Sinon, n'en pose aucune.
2. Rédige le ticket au format ci-dessous.
3. Montre-le en entier et attends la validation de l'utilisateur. Corrige jusqu'à validation explicite.
4. Crée-le dans Jira avec le connecteur Atlassian (outil createJiraIssue).
   - Projet : `JIRA_PROJECT_KEY` de `.claude/workflow/config.env` ; s'il est vide, demande-le une fois.
   - Type : Bug si c'est un défaut, sinon Story ou Task.
5. Donne la clé créée et l'étape suivante : `/plan-ticket <KEY>`.

Si le connecteur Jira n'est pas disponible, affiche le ticket prêt à copier-coller et dis-le.

## Format du ticket
**Titre** : verbe + objet, 80 caractères maximum.

**Contexte** : pourquoi, qui est concerné (2 à 4 lignes).

**Définition** : ce qui doit exister à la fin, en comportement observable.

**Acceptance Criteria** (numérotés AC1, AC2…, un seul comportement par critère) :
- Format Given / When / Then, ou valeur mesurable avec seuil (ex. « réponse en moins de 300 ms au p95 »).
- Interdit : les mots non mesurables (rapide, intuitif, propre, robuste) sans seuil.

**Hors-scope** : au moins une ligne (ce qui pourrait être confondu avec le périmètre).

**Dépendances et liens** : tickets, maquettes, API, données.

**Taille indicative** : S, M ou L (grille de `/plan-ticket`), confirmée au plan.
