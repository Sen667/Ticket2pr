---
name: where-ticket
description: Indique dans quels environnements un ticket se trouve, à partir des commits qui portent son numéro (branches, tags, correspondance branche vers environnement). Déterministe, sans raisonnement LLM.
argument-hint: "<KEY-123>"
allowed-tools: Bash(bash .claude/scripts/where-ticket.sh *)
---

# /where-ticket : où en est le ticket ?

Exécute exactement :

```
bash .claude/scripts/where-ticket.sh $ARGUMENTS
```

Restitue la sortie telle quelle, puis ajoute une seule ligne de synthèse (ex. « Présent en dev et recette, pas en prod »).

Tu n'interprètes rien d'autre. Si aucun commit n'est trouvé, dis-le et rappelle que le numéro doit figurer dans le message de commit (hook `commit-msg`). Les correspondances branche → environnement se règlent dans `ENV_BRANCH_MAP` de `.claude/workflow/config.env`.
