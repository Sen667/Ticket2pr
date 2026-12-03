---
name: read-ticket
description: Lit un ticket Jira en direct et vérifie qu'il est prêt (Definition of Ready) avant tout plan ou code. À utiliser quand le dev donne une clé de ticket (ex. TMS-142) ou dit « je prends le ticket… ».
---

# /read-ticket — lire et qualifier un ticket

## Entrée
Une clé de ticket Jira (ex. `TMS-142`). Si le dev n'en donne pas, la lui demander.

## Étapes

1. **Lire le ticket en direct** via l'outil Jira disponible (MCP Atlassian ou couche ticket Ticket2PR) : titre, type, description, critères d'acceptation, commentaires, liens. Ne pas résumer avant d'avoir tout lu.
2. **Identifier le type** (bug / feature / tâche) et comparer au template correspondant dans `standards/templates/`.
3. **Vérifier la DoR** (voir `standards/conventions.md`) :
   - titre clair ;
   - contexte suffisant pour comprendre le besoin ;
   - critères d'acceptation présents **et testables** (on peut écrire un test qui passe ou échoue) ;
   - pour un bug : étapes de reproduction, résultat obtenu, résultat attendu.
4. **Signaler toute donnée réelle** visible dans le ticket (noms, immatriculations, tarifs…) : ne jamais la recopier dans le code ou les tests, utiliser des données fictives.

## Sortie (à afficher au dev, rien n'est écrit dans Jira)

```
## <CLE> — <titre>
Type : bug | feature | tâche     Taille pressentie : S | M | L

Verdict DoR : ✅ Prêt | ❌ Pas prêt

### Ce qui manque (si pas prêt)
- <élément manquant> → question précise à poser au PO

### Critères d'acceptation retenus
1. …
```

## Règles
- Si la DoR n'est pas remplie : **ne pas passer au plan**. Proposer au dev les questions à poser au PO.
- Ne rien modifier dans Jira sans validation explicite du dev.
- Étape suivante quand le ticket est prêt : `/plan`.
