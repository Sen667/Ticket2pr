---
name: read-ticket
description: Lit un ticket Jira en direct et vérifie qu'il est prêt (Definition of Ready) avant tout plan ou code. À utiliser quand le dev donne une clé de ticket (ex. KAN-12) ou dit « je prends le ticket… ».
---

# read-ticket — lire et qualifier un ticket

Procédure commune à tous les agents (Claude Code, Codex, Cursor, GitHub Copilot…). Elle ne crée, ne commente et ne modifie rien dans Jira.

## Entrée
Une clé de ticket Jira (ex. `KAN-12`). Si le dev n'en donne pas, la lui demander.

## Étape 0 — Accéder au ticket
Utiliser l'outil Jira disponible (MCP Atlassian ou équivalent) pour lire le ticket.

**Si l'accès échoue** (aucun outil Jira, authentification expirée, ticket introuvable, droits insuffisants) :
1. Le dire clairement, en premier, avec la cause :
   `⚠️ Accès Jira impossible : <cause>. Je n'ai pas pu lire <CLÉ>.`
2. Ne **rien inventer** du contenu du ticket et ne pas passer au plan.
3. Proposer deux options :
   - rétablir l'accès (voir la section « Agents compatibles » du README : connexion du MCP Atlassian) ;
   - **mode manuel** : le dev colle le contenu du ticket dans la conversation, et la suite de la procédure s'applique à ce texte. Le préciser dans la sortie (`Source : texte collé par le dev`).

## Étapes

1. **Lire le ticket en entier** : titre, type, description, critères d'acceptation, commentaires, liens. Ne pas résumer avant d'avoir tout lu.
2. **Identifier le type** (bug / feature / tâche) et comparer au template correspondant dans `standards/templates/`.
3. **Vérifier la DoR** (voir `standards/conventions.md`) :
   - titre clair ;
   - contexte suffisant pour comprendre le besoin ;
   - critères d'acceptation présents **et testables** (on peut écrire un test qui passe ou échoue) ;
   - pour un bug : étapes de reproduction, résultat obtenu, résultat attendu.
4. **Signaler toute donnée réelle** visible dans le ticket (noms, immatriculations, tarifs…) : ne jamais la recopier dans le code ou les tests, utiliser des données fictives.

## Sortie (affichée au dev, rien n'est écrit dans Jira)

```
## <CLÉ> — <titre>
Source : Jira | texte collé par le dev
Type : bug | feature | tâche     Taille pressentie : S | M | L

Verdict DoR : ✅ Prêt | ❌ Pas prêt

### Ce qui manque (si pas prêt)
- <élément manquant> → question précise à poser au PO

### Critères d'acceptation retenus
1. …
```

## Règles
- Si la DoR n'est pas remplie : **ne pas passer au plan**. Proposer au dev les questions à poser au PO.
- Ne rien modifier dans Jira (statut, commentaire, champ) sans accord explicite du dev.
- Étape suivante quand le ticket est prêt : proposer un plan au format `standards/templates/plan.md`, et attendre sa validation avant d'implémenter.
