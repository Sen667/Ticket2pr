---
name: read-ticket
description: Lit un ticket Jira en direct et vérifie qu'il est prêt (Definition of Ready) avant tout plan ou code. À utiliser quand le dev donne une clé de ticket (ex. KAN-12) ou dit « je prends le ticket… ».
argument-hint: "<KEY-123>"
---

# read-ticket — lire et qualifier un ticket

Lit un ticket Jira et rend un verdict DoR. Ne crée, ne commente et ne modifie rien dans Jira.

## Entrée
Une clé de ticket Jira (ex. `KAN-12`). Si le dev n'en donne pas, la lui demander.

## Étape 0 — Accéder au ticket
Choisir la source selon la clé ; si `TICKET_PROVIDER` (`.ticket2pr/config.env`) vaut `api`, toute clé va à l'API, s'il vaut `jira`, toute clé va à Jira ; s'il est vide, suivre la clé et suggérer de lancer `setup` :
- **Clé au préfixe de l'API de tickets** (`.agents/skills/_shared/ticket-api.sh prefix`, `INN` par défaut ; ex. `INN-269`) → ticket de l'API HTTP : `.agents/skills/_shared/ticket-api.sh read <CLÉ>` (JSON : fiche, commentaires, sous-tâches, historique). Le script lit `TICKET_API_URL`, `TICKET_API_MAIL` et `TICKET_API_PASSWORD` dans l'environnement (voir le README) ; ne jamais les demander ni les afficher.
- **toute autre clé** (ex. `KAN-12`) → Jira, via l'outil Jira disponible (MCP Atlassian ou équivalent).

Avec l'API par défaut, un ticket n'a pas de champ « type » (le déduire du contenu, et le dire), les critères d'acceptation sont dans `acceptance` et le contexte dans `body`. Une autre API peut nommer ces champs autrement : lire ce que renvoie le script.

**Si l'accès échoue** (aucun outil Jira, script ticket-api en erreur (`⚠️ Accès à l'API de tickets impossible : …` : API arrêtée, login refusé, 2FA, droits), authentification expirée, ticket introuvable, droits insuffisants) :
1. Le dire clairement, en premier, avec la cause :
   `⚠️ Accès <Jira|à l'API de tickets> impossible : <cause>. Je n'ai pas pu lire <CLÉ>.`
2. Ne **rien inventer** du contenu du ticket et ne pas passer au plan.
3. Proposer deux options :
   - rétablir l'accès (section « Agents » du README : connexion du MCP Atlassian) ;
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
