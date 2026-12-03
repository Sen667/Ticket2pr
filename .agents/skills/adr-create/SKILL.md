---
name: adr-create
description: Crée un ADR (Architecture Decision Record) numéroté au format de docs/adr, relie le ticket et met à jour l'index. À utiliser pour tracer une décision d'architecture prise pendant le plan.
argument-hint: "<titre de la décision>"
disable-model-invocation: true
---

# adr-create — tracer une décision d'architecture

Écrit un fichier dans `docs/adr/` et met à jour l'index. Ne commite rien : l'ADR part dans la PR du ticket.

## Entrée
Le titre de la décision. Un ADR se rédige **au moment du plan**, avec le dev. L'agent d'implémentation n'en crée pas : s'il rencontre une décision non tranchée, il s'arrête et la remonte.

## Étapes
1. Vérifier avec `adr-search` qu'aucun ADR existant ne couvre la décision. S'il y en a un, proposer de le remplacer (statut `superseded`) plutôt que d'en créer un second.
2. Obtenir le numéro : `bash .agents/skills/adr-create/scripts/next-number.sh docs/adr`.
3. Copier `standards/templates/adr.md` vers `docs/adr/<NNNN>-<slug-kebab>.md` et le remplir :
   - **Statut** : `proposed` tant que le plan n'est pas validé, `accepted` ensuite ;
   - **Contexte** : contraintes et problème, avec la clé du ticket ;
   - **Options considérées** : au moins deux, avantages et inconvénients réels ;
   - **Décision** : une phrase, puis la raison ;
   - **Conséquences** : ce qui devient plus facile, plus difficile, ce qu'il faudra surveiller.
4. Ajouter une ligne à l'index de `docs/adr/README.md` (numéro, titre, statut, date, ticket).
5. Si l'ADR en remplace un autre, passer l'ancien à `superseded by NNNN` et lier les deux.

## Sortie
Le chemin du fichier créé.

## Règles
- Un ADR n'est jamais réécrit : on le remplace par un nouvel ADR.
