---
name: adr-create
description: Crée un ADR (Architecture Decision Record) numéroté au format prédéfini de docs/adr, relie le ticket, et met à jour l'index. À utiliser pour tracer une décision d'architecture prise pendant le plan.
argument-hint: "<titre de la décision>"
disable-model-invocation: true
---

# /adr-create : tracer une décision

Décision : $ARGUMENTS

Un ADR se rédige **au moment du plan**, avec l'humain. L'agent d'implémentation n'en crée pas : s'il rencontre une décision non tranchée, il s'arrête et la remonte.

## Étapes
1. Vérifie avec `/adr-search` qu'aucun ADR existant ne couvre déjà la décision. S'il y en a un, propose de le remplacer (statut `superseded`) plutôt que d'en créer un second.
2. Obtiens le numéro : `bash .claude/skills/adr-create/scripts/next-number.sh docs/adr`.
3. Copie `docs/adr/0000-template.md` vers `docs/adr/<NNNN>-<slug-kebab>.md` et remplis-le :
   - **Statut** : `proposed` tant que le plan n'est pas validé, `accepted` ensuite.
   - **Contexte** : les contraintes et le problème, avec la clé du ticket.
   - **Options considérées** : au moins deux, avec avantages et inconvénients réels.
   - **Décision** : une phrase, puis la raison.
   - **Conséquences** : ce qui devient plus facile, plus difficile, et ce qu'il faudra surveiller.
4. Ajoute une ligne à l'index de `docs/adr/README.md` (numéro, titre, statut, date, ticket).
5. Si l'ADR en remplace un autre, passe l'ancien à `superseded by NNNN` et lie les deux.
6. Donne le chemin créé. Ne commite pas toi-même : l'ADR part dans la PR du ticket.
