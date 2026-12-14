---
name: pr
description: "Crée (ou met à jour) la Pull Request GitHub d'un ticket approuvé par la review agent : titre, description avec effets de bord, tests et résumé du ticket, puis donne le texte de mise à jour du ticket. Rien n'est poussé sans accord."
argument-hint: "<KEY-123>"
disable-model-invocation: true
---

# pr — ouvrir la PR et mettre le ticket à jour

Prépare la PR, la fait valider, puis pousse la branche, crée la PR et donne le texte de mise à jour du ticket.

> `<STATE>` = dossier d'état du repo, hors du repo : sortie de `ticket2pr-state dir`.

## Entrée
La clé du ticket : $ARGUMENTS (si vide, la demander).

## Préconditions (sinon arrête-toi et dis ce qui manque)
- La dernière review `<STATE>/<KEY>/review-<n>.md` contient `VERDICT : APPROVE`.
- Tu es sur une branche contenant la clé, avec des commits en avance sur `origin/<BASE_BRANCH>` (`BASE_BRANCH` : `ticket2pr-config`).
- `gh` est installé et authentifié (`gh auth status`).

## Étapes
1. Relance une dernière fois `ticket2pr-checks`. S'il échoue, arrête-toi et montre la sortie.
2. Rédige titre et description à partir de `plan.md`, de la dernière review et du diff, avec le gabarit de PR du repo (`.github/pull_request_template.md`) s'il existe, sinon `${CLAUDE_PLUGIN_ROOT}/standards/templates/pull_request.md`.
   - Titre : `<type>(<KEY>): <titre court du ticket>` (ou la convention du repo si `AGENTS.md` / `CLAUDE.md` en définit une).
   - Chaque effet de bord et chaque point de la review à signaler apparaît dans la description.
   - La liste des tests ne mentionne que ce qui a réellement tourné, avec le résultat de `ticket2pr-checks`.
3. **Montre la branche, la base, le titre et la description, puis demande : « Je pousse `<branche>` et je crée la PR vers `<BASE_BRANCH>` ? (oui / modifier / non) ».** Rien n'est poussé avant ce « oui ».
4. Après « oui » seulement :
   - `git push -u origin HEAD` (jamais de force, jamais sur la branche de base). Un refus des permissions se signale au dev, sans contournement ;
   - si une PR existe déjà pour la branche (`gh pr view`), mets-la à jour (`gh pr edit`), sinon `gh pr create --base <BASE_BRANCH> --title … --body-file …` (corps écrit dans un fichier temporaire hors du repo).
5. **Mise à jour du ticket.** `ticket2pr-ticket-api` ne sait pas écrire dans un ticket existant : donne au dev le texte à coller (lien de la PR, AC couverts, effets de bord).
6. Donne le lien de la PR. Rappelle que la review humaine est l'étape suivante : la review agent ne la remplace pas.

## Règles
- Un accord vaut pour une action : celui du push et de la PR ne vaut pour rien d'autre.
- Jamais de push forcé ni sur la branche de base. La review agent ne remplace pas la review humaine.
