---
name: plan-ticket
description: Cadre un ticket jusqu'à un plan validé par l'utilisateur (lecture du ticket, exploration du code, plan itéré, ADR, choix du modèle d'implémentation). À lancer avant toute implémentation.
argument-hint: "<KEY-123>"
disable-model-invocation: true
---

# /plan-ticket : du ticket au plan validé

Ticket : $ARGUMENTS (si vide, demande la clé).

Tu es l'agent principal. Tu orchestres les sous-agents, tu rédiges le plan, et tu le fais valider par l'humain. Tu n'écris aucun code applicatif ici.

## Étapes

1. **Préparation.** Vérifie que `.claude/workflow/config.env` existe. S'il existe un fichier `.workflow/<KEY>/context-*.md` (voir `/save-ticket`), lis le plus récent et reprends depuis là.

2. **Lecture du ticket.** Lance l'agent `ticket-reader` avec la clé.
   - Verdict `NOT_READY` : affiche les écarts et les réécritures proposées, propose de les poster en commentaire sur le ticket, puis **arrête-toi**. Pas de plan sur un ticket flou.
   - Verdict `READY` : continue. Si le ticket est court (moins de 300 mots), relis-le toi-même et vérifie que les AC du compte rendu sont identiques mot pour mot.

3. **Contexte**, en parallèle quand c'est possible :
   - agent `code-explorer` avec le résumé, les AC et des mots-clés ;
   - `/adr-search` sur 2 ou 3 mots-clés du ticket ;
   - `/environnement` si le ticket touche plusieurs services ;
   - `/questions` si une question métier se pose.

4. **Plan.** Rédige-le au format ci-dessous, présente-le en entier, puis itère avec l'utilisateur jusqu'à une validation explicite (« ok », « validé »). La section « Questions ouvertes » doit être vide avant validation.

5. **Décisions d'architecture.** Pour chaque décision non triviale (nouvelle dépendance, pattern, schéma de données, interface publique, choix qui écarte une alternative), propose `/adr-create`. L'agent d'implémentation n'en prendra aucune seul : tout ce qui n'est pas tranché ici le bloquera plus tard.

6. **Complexité et modèle.** Applique la grille ci-dessous, annonce la valeur retenue, laisse l'utilisateur la corriger. En cas de doute, prends le niveau supérieur.

7. **Sauvegarde.**
   - Écris `.workflow/<KEY>/plan.md`.
   - Poste sur le ticket (connecteur Atlassian, addOrEditJiraIssueComment) un seul commentaire : objectif, étapes, tests par AC, hors-scope, ADR, complexité et modèle. Rien d'autre dans le ticket à ce stade.

8. Termine par : « Prochaine étape : `/implement-ticket <KEY>` ».

## Grille de complexité → modèle (à ajuster pour ton équipe)

| Niveau | Critères | Modèle passé à l'agent `implementer` |
|--------|----------|--------------------------------------|
| S | 2 fichiers ou moins, aucune nouvelle dépendance, aucune interface ni schéma modifié, aucune décision d'architecture | `sonnet` |
| M | 3 à 8 fichiers, ou nouveau module ou endpoint interne, sans migration de données | `sonnet` |
| L | Plus de 8 fichiers, ou schéma de base ou migration, API publique, authentification ou sécurité, concurrence, plusieurs services, ou au moins un ADR | `opus` |

Le modèle est transmis par le paramètre `model` de l'outil Agent au moment du lancement. Si la variable d'environnement `CLAUDE_CODE_SUBAGENT_MODEL` est définie, elle l'emporte : ne la définis pas pour ce workflow.

## Format de `plan.md`

```
---
ticket: <KEY>
complexite: S | M | L
modele: sonnet | opus
statut: validé
date: <AAAA-MM-JJ>
---
# <KEY> : <titre>

## Objectif
(1 à 2 phrases)

## Critères d'acceptation
AC1. … (repris mot pour mot du ticket)

## Approche
1. <étape> : fichiers <…>, changement <…>
2. …

## Tests
AC1 → <fichier de test> : <cas>
AC2 → …

## Hors-scope
- …

## Décisions d'architecture
- docs/adr/NNNN-<slug>.md (ou « aucune »)

## Risques et effets de bord
- …

## Questions ouvertes
(vide avant validation)
```
