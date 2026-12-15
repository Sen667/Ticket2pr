---
name: implement-ticket
description: "Exécute un plan validé : branche, agent d'implémentation (modèle choisi au plan ou au lancement), checks automatiques, review indépendante, boucle de correction limitée à 2 tours. S'arrête à une review approuvée."
argument-hint: "<KEY-123> [--model <alias>] [--review-model <alias>]"
disable-model-invocation: true
---

# implement-ticket — du plan validé à une review approuvée

Orchestre `ticket2pr:implementer` puis `ticket2pr:reviewer`. N'écrit pas le code lui-même.

> `<STATE>` = dossier d'état du repo, hors du repo : sortie de `ticket2pr-state dir`.

## Entrée
$ARGUMENTS : la clé du ticket (si absente, la demander), puis en option :
- `--model <alias>` : modèle de l'implémenteur ;
- `--review-model <alias>` : modèle du reviewer.

Sans option, les modèles viennent du plan (`modele`, `modele_review`). Une option l'emporte sur le plan sans le modifier ; la mentionner dans le résumé final.

## Préconditions (vérifie-les avant tout, sinon arrête-toi et dis ce qui manque)
- `<STATE>/<KEY>/plan.md` existe, avec `statut: validé` et aucune question dans « Questions ouvertes ».
- `ticket2pr-checks` a de quoi tourner : `TYPECHECK_CMD`, `LINT_CMD` ou `TEST_CMD` (voir `ticket2pr-config`), ou des scripts npm. Sinon il renvoie le code 2 : propose `/ticket2pr:setup` pour les renseigner.
- `git status` est propre. Sinon, demande quoi faire des changements en cours.

## Étapes

1. **Branche.** Si la branche courante ne contient pas la clé : `git fetch origin` puis `git switch -c <type>/<KEY>-<slug-court> origin/<BASE_BRANCH>` (type : bug → `fix`, feature → `feat`, tâche → `chore` ; `BASE_BRANCH` : `ticket2pr-config`). Si la branche existe déjà, bascule dessus. Si le repo a ses propres conventions de branche (`AGENTS.md` / `CLAUDE.md`), elles l'emportent.

2. **Armer les checks.** Exécute :
   ```
   mkdir -p "$(ticket2pr-state dir)/<KEY>" && ticket2pr-state reset-checks && ticket2pr-state phase implement
   ```
   Tant que la phase vaut `implement`, le hook Stop du plugin empêche l'implémenteur de terminer avec des checks en échec.

3. **Implémentation.** Annonce le modèle retenu, puis lance `ticket2pr:implementer` avec le paramètre `model` (option, sinon `modele` du plan) et ce prompt : clé du ticket, tour `initial`.
   - `BLOCKED : décision requise` : `ticket2pr-state phase paused`, présente les options au dev et fais-le trancher. Si c'est une décision d'architecture, propose-lui `/ticket2pr:adr-create` (lançable par lui seul) puis mets à jour `plan.md` (décision et ADR). `ticket2pr-state phase implement` et relance l'agent.
   - `BLOCKED : checks en échec`, ou présence de `<STATE>/checks-failed.log` : `ticket2pr-state phase paused`, montre la sortie au dev et **arrête-toi**.
   - `DONE` : continue.

4. **Review.** `ticket2pr-state phase review`. Lance `ticket2pr:reviewer` avec le paramètre `model` (option, sinon `modele_review` du plan) et la clé. Il ne peut pas écrire : sauvegarde sa réponse dans `<STATE>/<KEY>/review-<n>.md` (n = 1, 2, 3).
   - `VERDICT : APPROVE` : étape 6.
   - `VERDICT : CHANGES_REQUESTED` et n ≤ 2 : `ticket2pr-state phase implement`, relance l'implémenteur (tour `correction`, chemin de la review), puis retourne à l'étape 4. Si les mêmes findings reviennent au tour 2, propose au dev de passer l'implémentation sur un modèle supérieur.
   - `CHANGES_REQUESTED` après la 2e correction : `ticket2pr-state phase paused`, résume les findings restants au dev et **arrête-toi** : l'humain reprend la main.

5. Ne modifie jamais toi-même le code pour « finir » un travail que l'implémenteur n'a pas réussi.

6. **Clôture.** `ticket2pr-state phase none`. Résumé de 5 lignes maximum : commits, couverture des AC (tableau du reviewer), effets de bord à signaler, nombre de tours, modèles utilisés. Termine par : « Prochaine étape : `/ticket2pr:pr <KEY>` ».

## Règles
- Avant d'attendre une réponse du dev pendant la phase `implement`, passe en `paused` : sinon le hook Stop lancerait les checks sur un travail à moitié fait.
- Aucune étape n'écrit dans le ticket ici : la mise à jour du ticket se fait une seule fois, par `/ticket2pr:pr`.
- Ni push ni PR ici.
