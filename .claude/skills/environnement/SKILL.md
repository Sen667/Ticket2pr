---
name: environnement
description: Donne le contexte des autres projets et micro-services liés (rôle, contrats d'API, propriétaire) pour travailler sur un service en connaissant son voisinage. À utiliser quand un ticket traverse plusieurs services.
argument-hint: "<service ou sujet>"
allowed-tools: Read Grep Glob
---

# /environnement : le voisinage du projet

Sujet : $ARGUMENTS (si vide, liste les services connus).

## Étapes
1. Lis `docs/kb/environments.md` : il liste les autres projets avec leur rôle, leur chemin ou dépôt, leur contrat d'API et leur propriétaire.
2. Identifie les services concernés par le sujet. Pour chacun, lis **uniquement** son résumé et son contrat d'API (le fichier indiqué dans `environments.md`), pas son code.
3. Si un chemin n'est pas accessible sur cette machine, dis-le et indique le dépôt et le propriétaire. N'invente jamais le contenu d'un contrat.
4. Rends : pour chaque service, le rôle, ce que le projet courant en consomme ou lui fournit, les contrats à respecter, et le risque de casse en cas de changement.
5. N'explore le code d'un autre dépôt que si l'utilisateur le demande, et dans ce cas via un répertoire ajouté à la session (`--add-dir`), jamais en parcourant le disque.

Signale si `environments.md` est ancien (plus de 6 mois) : les contrats évoluent plus vite que la doc.
