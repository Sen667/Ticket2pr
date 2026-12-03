---
name: incident
description: Consulte les runbooks (docs/kb/runbooks) pour savoir quoi faire face à un incident ou un symptôme donné. Lecture seule, aucune action en production.
argument-hint: "<symptôme ou alerte>"
allowed-tools: Read Grep Glob
---

# incident — que faire en cas de X ?

Lecture seule. Aucune commande exécutée, aucun système contacté : l'agent dit quoi faire, un humain le fait.

## Entrée
Un symptôme ou une alerte.

## Étapes
1. Chercher le symptôme dans `docs/kb/runbooks/` (nom de fichier, titres, mots-clés).
2. Si aucun runbook ne correspond : le dire, lister les runbooks les plus proches et indiquer qui prévenir.

## Sortie
Dans cet ordre, tel qu'écrit dans le runbook :
1. **Gravité et qui prévenir** ;
2. **Vérifications** à faire en premier ;
3. **Actions** de remédiation, numérotées, avec leur risque ;
4. **Retour arrière** ;
5. **Quand escalader**.

Citer le runbook, sa date de mise à jour et son propriétaire.

## Règles
- Runbook de plus de 6 mois : « procédure ancienne, à confirmer avant d'agir ».
- Ne jamais improviser une procédure pour la production.
- Après l'incident, proposer d'ajouter ou de corriger un runbook avec ce qui a été appris.
