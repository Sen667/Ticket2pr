---
name: plan-ticket
description: Cadre un ticket jusqu'à un plan validé par l'utilisateur (lecture du ticket, exploration du code, plan itéré, ADR, choix du modèle d'implémentation). À lancer avant toute implémentation.
argument-hint: "<KEY-123>"
disable-model-invocation: true
---

# plan-ticket — du ticket au plan validé

Orchestre les sous-agents, rédige le plan et le fait valider par le dev. N'écrit aucun code applicatif.

## Entrée
La clé du ticket : $ARGUMENTS (si vide, la demander).

## Étapes

1. **Préparation.** Vérifie que `.ticket2pr/config.env` existe. S'il existe un fichier `.workflow/<KEY>/context-*.md` (voir `/save-ticket`), lis le plus récent et reprends depuis là.

2. **Lecture du ticket.** Lance l'agent `ticket-reader` avec la clé.
   - Verdict `NOT_READY` : affiche les écarts et les réécritures proposées, propose de les poster en commentaire sur le ticket, puis **arrête-toi**. Pas de plan sur un ticket flou.
   - Verdict `READY` : continue. Si le ticket est court (moins de 300 mots), relis-le toi-même et vérifie que les AC du compte rendu sont identiques mot pour mot.

3. **Contexte**, en parallèle quand c'est possible :
   - agent `code-explorer` avec le résumé, les AC et des mots-clés ;
   - `/adr-search` sur 2 ou 3 mots-clés du ticket ;
   - `/environnement` si le ticket touche plusieurs services ;
   - `/questions` si une question métier se pose.

4. **Plan.** Rédige-le au format de `standards/templates/plan.md`, présente-le en entier, puis itère avec l'utilisateur jusqu'à une validation explicite (« ok », « validé »). La section « Questions ouvertes » doit être vide avant validation.

5. **Décisions d'architecture.** Pour chaque décision non triviale (nouvelle dépendance, pattern, schéma de données, interface publique, choix qui écarte une alternative), propose `/adr-create`. L'agent d'implémentation n'en prendra aucune seul : tout ce qui n'est pas tranché ici le bloquera plus tard.

6. **Complexité et modèle.** Applique la grille de `standards/conventions.md`, annonce la taille et le modèle retenus, laisse le dev les corriger. En cas de doute, prends le niveau supérieur.

7. **Sauvegarde.**
   - Écris `.workflow/<KEY>/plan.md`.
   - Poste sur le ticket (connecteur Atlassian, addOrEditJiraIssueComment) un seul commentaire : objectif, étapes, tests par AC, hors-scope, ADR, complexité et modèle. Rien d'autre dans le ticket à ce stade.


## Complexité et modèle
Grille S / M / L : `standards/conventions.md`. S et M → `sonnet`, L → `opus`. Le modèle est transmis par le paramètre `model` de l'outil Agent au lancement de `implementer`. Si `CLAUDE_CODE_SUBAGENT_MODEL` est définie, elle l'emporte : ne pas la définir.

## Sortie
`.workflow/<KEY>/plan.md` (`statut: validé`) et un commentaire Jira. Terminer par : « Prochaine étape : `/implement-ticket <KEY>` ».

## Règles
- Aucune action dans Jira (commentaire compris) sans l'accord explicite du dev.
- Pas de plan sur un ticket `NOT_READY`.
