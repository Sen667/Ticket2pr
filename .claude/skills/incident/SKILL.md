---
name: incident
description: "Consulte les runbooks (docs/kb/runbooks) pour savoir quoi faire face à un incident ou un symptôme donné. Lecture seule : ne propose et n'exécute aucune action en production."
argument-hint: "<symptôme ou alerte>"
allowed-tools: Read Grep Glob
---

# /incident : que faire en cas de X ?

Symptôme : $ARGUMENTS

**Lecture seule.** Tu n'exécutes aucune commande, tu ne modifies rien, tu ne te connectes à aucun système. Tu dis quoi faire, un humain le fait.

## Étapes
1. Cherche le symptôme dans `docs/kb/runbooks/` (nom du fichier, titres, mots-clés).
2. Rends, dans cet ordre :
   - **Gravité et qui prévenir** (tel qu'écrit dans le runbook) ;
   - **Vérifications** à faire en premier (commandes ou écrans à consulter, copiés du runbook) ;
   - **Actions** de remédiation, numérotées, avec pour chacune son risque ;
   - **Retour arrière** ;
   - **Quand escalader**.
3. Cite le runbook, sa date de mise à jour et son propriétaire. S'il a plus de 6 mois, dis « procédure ancienne, à confirmer avant d'agir ».
4. Si aucun runbook ne correspond : dis-le clairement, liste les runbooks existants les plus proches et indique qui prévenir. Ne propose pas de procédure improvisée pour la production.
5. Une fois l'incident traité, propose d'ajouter ou de corriger un runbook avec ce qui a été appris.
