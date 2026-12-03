---
name: pr
description: "Crée (ou met à jour) la Pull Request GitHub d'un ticket approuvé par la review agent : titre, description avec effets de bord, tests et résumé du ticket, puis met à jour le ticket une seule fois."
argument-hint: "<KEY-123>"
disable-model-invocation: true
---

# /pr : ouvrir la PR et mettre le ticket à jour

Ticket : $ARGUMENTS (si vide, demande la clé).

## Préconditions (sinon arrête-toi et dis ce qui manque)
- La dernière review `.workflow/<KEY>/review-<n>.md` contient `VERDICT : APPROVE`.
- Tu es sur une branche contenant la clé, avec des commits en avance sur `origin/<BASE_BRANCH>`.
- `gh` est installé et authentifié (`gh auth status`).

## Étapes
1. Relance une dernière fois `bash .claude/hooks/run-checks.sh`. S'il échoue, arrête-toi et montre la sortie.
2. `git push -u origin HEAD` (jamais de force, jamais sur la branche de base).
3. Rédige titre et description à partir de `plan.md`, de la dernière review et du diff, avec `.claude/skills/pr/pr-template.md`.
   - Titre : `<KEY>: <titre court du ticket>`.
   - Chaque effet de bord et chaque point de la review à signaler apparaît dans la description.
   - La liste des tests ne mentionne que ce qui a réellement tourné, avec le résultat de `run-checks.sh`.
4. Si une PR existe déjà pour la branche (`gh pr view`), mets-la à jour (`gh pr edit`). Sinon `gh pr create --base <BASE_BRANCH> --title … --body-file …`.
5. **Mise à jour du ticket, une seule fois, ici** (connecteur Atlassian) : un commentaire avec le lien de la PR et le résumé (AC couverts, effets de bord). Si `JIRA_TRANSITION_AFTER_PR` est renseigné dans la config, passe le ticket dans cet état (transitionJiraIssue). Sinon ne change pas son statut.
6. Donne le lien de la PR. Rappelle que la review humaine est l'étape suivante : la review agent ne la remplace pas.
