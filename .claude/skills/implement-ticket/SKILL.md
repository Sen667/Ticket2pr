---
name: implement-ticket
description: "Exécute un plan validé : branche, agent d'implémentation (modèle choisi au plan ou au lancement), checks automatiques, review indépendante, boucle de correction limitée à 2 tours. S'arrête à une review approuvée."
argument-hint: "<KEY-123> [--model <alias>] [--review-model <alias>]"
disable-model-invocation: true
---

# implement-ticket — du plan validé à une review approuvée

Orchestre `implementer` puis `reviewer`. N'écrit pas le code lui-même.

## Entrée
$ARGUMENTS : la clé du ticket (si absente, la demander), puis en option :
- `--model <alias>` : modèle de `implementer` ;
- `--review-model <alias>` : modèle de `reviewer`.

Sans option, les modèles viennent du plan (`modele`, `modele_review`). Une option l'emporte sur le plan sans le modifier ; la mentionner dans le résumé final.

## Préconditions (vérifie-les avant tout, sinon arrête-toi et dis ce qui manque)
- `.workflow/<KEY>/plan.md` existe, avec `statut: validé` et aucune question dans « Questions ouvertes ».
- `scripts/checks.sh` a de quoi tourner : `TYPECHECK_CMD`, `LINT_CMD` ou `TEST_CMD` dans `.ticket2pr/config.env`, ou des scripts npm. Sinon il renvoie le code 2 : demande au dev de les renseigner.
- `git status` est propre. Sinon, demande quoi faire des changements en cours.
- `REVIEW.md` existe à la racine.

## Étapes

1. **Branche.** Si la branche courante ne contient pas la clé : `git fetch origin` puis `git switch -c <type>/<KEY>-<slug-court> origin/<BASE_BRANCH>` (type : bug → `fix`, feature → `feat`, tâche → `chore` ; `BASE_BRANCH` est dans la config). Si la branche existe déjà, bascule dessus.

2. **Armer les checks.** Exécute :
   ```
   mkdir -p .workflow/<KEY> && echo implement > .workflow/.phase && rm -f .workflow/.checks-attempts .workflow/checks-failed.log
   ```
   Tant que `.workflow/.phase` vaut `implement`, le hook Stop empêche l'implémenteur de terminer avec des checks en échec.

3. **Implémentation.** Annonce le modèle retenu, puis lance `implementer` avec le paramètre `model` (option, sinon `modele` du plan) et ce prompt : clé du ticket, tour `initial`.
   - `BLOCKED : décision requise` : écris `paused` dans `.workflow/.phase`, présente les options au dev et fais-le trancher. Si c'est une décision d'architecture, propose-lui `adr-create` (lançable par lui seul) puis mets à jour `plan.md` (décision et ADR). Remets `implement` dans la phase et relance l'agent.
   - `BLOCKED : checks en échec`, ou présence de `.workflow/checks-failed.log` : écris `paused`, montre la sortie au dev et **arrête-toi**.
   - `DONE` : continue.

4. **Review.** Écris `review` dans `.workflow/.phase`. Lance `reviewer` avec le paramètre `model` (option, sinon `modele_review` du plan) et la clé. Il ne peut pas écrire : sauvegarde sa réponse dans `.workflow/<KEY>/review-<n>.md` (n = 1, 2, 3).
   - `VERDICT : APPROVE` : étape 6.
   - `VERDICT : CHANGES_REQUESTED` et n ≤ 2 : remets `implement` dans la phase, relance `implementer` (tour `correction`, chemin de la review), puis retourne à l'étape 4. Si les mêmes findings reviennent au tour 2, propose au dev de passer l'implémentation sur un modèle supérieur.
   - `CHANGES_REQUESTED` après la 2e correction : écris `paused`, résume les findings restants au dev et **arrête-toi** : l'humain reprend la main.

5. Ne modifie jamais toi-même le code pour « finir » un travail que l'implémenteur n'a pas réussi.

6. **Clôture.** Écris `none` dans `.workflow/.phase`. Résumé de 5 lignes maximum : commits, couverture des AC (tableau du reviewer), effets de bord à signaler, nombre de tours, modèles utilisés. Termine par : « Prochaine étape : `/pr <KEY>` ».

## Règles
- Avant d'attendre une réponse du dev pendant la phase `implement`, écris `paused` : sinon le hook Stop lancerait les checks sur un travail à moitié fait.
- Aucune étape n'écrit dans le ticket ici : la mise à jour du ticket se fait une seule fois, par `pr`.
- Ni push ni PR ici.
