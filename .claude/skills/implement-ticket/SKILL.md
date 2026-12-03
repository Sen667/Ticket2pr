---
name: implement-ticket
description: "Exécute un plan validé : branche, agent d'implémentation (modèle selon la complexité), checks automatiques, review indépendante, boucle de correction limitée à 2 tours. S'arrête à une review approuvée."
argument-hint: "<KEY-123>"
disable-model-invocation: true
---

# implement-ticket — du plan validé à une review approuvée

Orchestre `implementer` puis `reviewer`. N'écrit pas le code lui-même.

## Entrée
La clé du ticket : $ARGUMENTS (si vide, la demander).

## Préconditions (vérifie-les avant tout, sinon arrête-toi et dis ce qui manque)
- `.workflow/<KEY>/plan.md` existe, avec `statut: validé` et une section « Questions ouvertes » vide.
- `scripts/checks.sh` a de quoi tourner : une commande de check dans `.ticket2pr/config.env` (`TYPECHECK_CMD`, `LINT_CMD`, `TEST_CMD`) ou des scripts npm.
- `git status` est propre. Sinon, demande quoi faire des changements en cours.
- `REVIEW.md` existe à la racine.

## Étapes

1. **Branche.** Si la branche courante ne contient pas la clé : `git fetch origin` puis `git switch -c <type>/<KEY>-<slug-court> origin/<BASE_BRANCH>` (type : bug → `fix`, feature → `feat`, tâche → `chore`) (`BASE_BRANCH` est dans la config). Si elle existe déjà, bascule dessus.

2. **Armer les checks.** Exécute :
   ```
   mkdir -p .workflow/<KEY> && echo implement > .workflow/.phase && rm -f .workflow/.checks-attempts .workflow/checks-failed.log
   ```
   Tant que `.workflow/.phase` vaut `implement`, le hook Stop empêche l'implémenteur de terminer avec des checks en échec.

3. **Implémentation.** Lance l'agent `implementer` avec le paramètre `model` lu dans `plan.md` (champ `modele`), et ce prompt : clé du ticket, tour `initial`.
   - Réponse `BLOCKED : décision requise` : écris `paused` dans `.workflow/.phase`, présente les options à l'utilisateur, fais-le trancher. Si la décision est d'architecture, lance `/adr-create`. Mets à jour `plan.md` (décision et ADR), remets `implement` dans la phase, relance l'agent.
   - Réponse `BLOCKED : checks en échec`, ou présence de `.workflow/checks-failed.log` : écris `paused`, montre la sortie à l'utilisateur et **arrête-toi**.
   - Réponse `DONE` : continue.

4. **Review.** Écris `review` dans `.workflow/.phase`. Lance l'agent `reviewer` (modèle `sonnet`, ou `opus` si la complexité est L) avec la clé. Il ne peut pas écrire : sauvegarde sa réponse dans `.workflow/<KEY>/review-<n>.md` (n = 1, 2, 3).
   - `VERDICT : APPROVE` : passe à l'étape 6.
   - `VERDICT : CHANGES_REQUESTED` et n ≤ 2 : remets `implement` dans la phase, relance `implementer` avec le tour `correction` et le chemin de la review, puis reviens à l'étape 4.
   - `CHANGES_REQUESTED` après la 2e correction : écris `paused`, résume les findings restants à l'utilisateur et **arrête-toi** : l'humain prend la main.

5. Ne modifie jamais toi-même le code pour « finir » un travail que l'implémenteur n'a pas réussi.

6. **Clôture.** Écris `none` dans `.workflow/.phase`. Donne un résumé de 5 lignes maximum : commits, couverture des AC (tableau du reviewer), effets de bord à signaler, nombre de tours de review. Termine par : « Prochaine étape : `/pr <KEY>` ».

## Règles
- Si tu dois attendre une réponse de l'humain pendant la phase `implement`, écris d'abord `paused` : sinon le hook Stop lancerait les checks sur un travail à moitié fait.
- Aucune étape n'écrit dans le ticket ici. La mise à jour du ticket se fait une seule fois, par `/pr`.
