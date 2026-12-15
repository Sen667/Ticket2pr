---
name: plan-ticket
description: Cadre un ticket jusqu'à un plan validé par le dev (lecture du ticket, exploration du code, plan itéré, ADR, choix des modèles d'implémentation et de review). À lancer avant toute implémentation.
argument-hint: "<KEY-123>"
disable-model-invocation: true
---

# plan-ticket — du ticket au plan validé

> `<STATE>` = dossier d'état du repo, hors du repo : sortie de `ticket2pr-state dir`.

Orchestre les sous-agents, rédige le plan et le fait valider par le dev. N'écrit aucun code applicatif.

## Entrée
La clé du ticket : $ARGUMENTS (si vide, la demander).

## Étapes

1. **Préparation.** Lis la config avec `ticket2pr-config` (si `TICKET_PROVIDER` est vide, propose `/ticket2pr:setup`). Si `<STATE>/<KEY>/context-*.md` existe (voir `/ticket2pr:save-ticket`), lis le plus récent et reprends depuis là.

2. **Lecture du ticket (en direct).** Lance l'agent `ticket2pr:ticket-reader` avec la clé, même si le ticket vient d'être lu avec `/ticket2pr:read-ticket`.
   - `NOT_READY` : affiche les écarts et les réécritures proposées, donne-les au dev pour qu'il les transmette au PO, puis **arrête-toi**. Pas de plan sur un ticket flou.
   - `READY` : continue. Si le ticket fait moins de 300 mots, relis-le toi-même et vérifie que les AC du compte rendu sont identiques mot pour mot.
   - `ERREUR : pas d'accès au ticket` : dis-le avec la cause et propose le mode manuel (le dev colle le ticket). N'invente rien.

3. **Contexte**, en parallèle quand c'est possible :
   - agent `ticket2pr:code-explorer` avec le résumé, les AC et des mots-clés ;
   - `/ticket2pr:adr-search` sur 2 ou 3 mots-clés du ticket ;
   - `/ticket2pr:environnement` si le ticket touche plusieurs services ;
   - `/ticket2pr:questions` si une question métier se pose.

4. **Brouillon du plan.** Au format de `${CLAUDE_PLUGIN_ROOT}/standards/templates/plan.md`, avec une **proposition** de taille (S / M / L, grille de `${CLAUDE_PLUGIN_ROOT}/standards/conventions.md`) et de modèles :

   | Taille | `modele` (implémentation) | `modele_review` |
   |---|---|---|
   | S | `sonnet` | `sonnet` |
   | M | `sonnet` | `sonnet` |
   | L | `opus` | `opus` |

   **Repo avec `openspec/`** : le plan passe par OpenSpec. Propose le change avec le skill `openspec-propose` (nom du change préfixé par la clé, ex. `inn-269-export-cmr`), et `plan.md` reprend la taille, les modèles, les AC → tests et le chemin du change. Les règles de validation ci-dessous restent les mêmes.

   Un modèle est un alias accepté par l'outil Agent (`sonnet`, `opus`, `haiku`…). Le dev peut en choisir un autre pour chacun des deux rôles (ex. `haiku` pour une tâche triviale, `opus` pour une review exigeante). En cas de doute, prends le niveau supérieur.

5. **Décisions d'architecture.** Pour chaque décision non triviale (dépendance, pattern, schéma, interface publique, choix qui écarte une alternative), propose un ADR. `/ticket2pr:adr-create` n'est lançable que par le dev : propose-lui la commande, ou, avec son accord, lis `${CLAUDE_PLUGIN_ROOT}/skills/adr-create/SKILL.md` et suis-le. L'agent d'implémentation n'en prendra aucune seul : tout ce qui n'est pas tranché ici le bloquera plus tard.

6. **Itération et validation.** Présente le plan en entier (taille et modèles compris), corrige selon les retours, jusqu'à une validation explicite (« ok », « validé »). « Questions ouvertes » doit être vide avant validation.

7. **Sauvegarde.** Écris `<STATE>/<KEY>/plan.md` avec `statut: validé`, la taille et les modèles retenus. Rien n'est écrit dans l'outil de tickets.

## Sortie
`<STATE>/<KEY>/plan.md` validé. Termine par : « Prochaine étape : `/ticket2pr:implement-ticket <KEY>` » (option : `--model <alias>` et `--review-model <alias>` pour changer de modèle au lancement).

## Règles
- Aucune écriture dans l'outil de tickets : valider le plan n'autorise rien d'autre que l'implémentation.
- Pas de plan sur un ticket `NOT_READY`. Aucune donnée réelle dans le plan.
- Si `CLAUDE_CODE_SUBAGENT_MODEL` est définie, elle écrase le modèle demandé : ne pas la définir.
