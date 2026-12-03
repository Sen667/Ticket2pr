---
ticket: <CLE-TICKET>
complexite: S | M | L        # grille de standards/conventions.md ; le dev valide
modele: sonnet              # implémentation : alias de modèle (sonnet, opus, haiku…) ; défaut S et M sonnet, L opus
modele_review: sonnet       # review : alias de modèle ; mêmes défauts
statut: brouillon | validé
date: AAAA-MM-JJ
---
# Plan — <CLE-TICKET> <titre>

## Objectif
<Rappel en une ou deux phrases.>

## Critères d'acceptation → tests
| AC | Test prévu |
|---|---|
| AC1 : … (mot pour mot du ticket) | `chemin/du/test` — cas testé |

## Fichiers impactés
- `chemin/fichier` — ce qui change

## Étapes
1. <étape> : fichiers, changement
2. 

## Hors scope
- 

## Risques et effets de bord
- 

## Décisions d'architecture (ADR)
- Aucune | `docs/adr/NNNN-slug.md` | ADR à créer : <sujet>

## Questions ouvertes
<!-- Aucune question ne doit rester ici au moment de la validation. -->
