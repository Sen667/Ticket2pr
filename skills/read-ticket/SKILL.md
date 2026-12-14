---
name: read-ticket
description: Lit un ticket en direct dans l'outil de tickets (API HTTP) et vérifie qu'il est prêt (Definition of Ready) avant tout plan ou code. À utiliser quand le dev donne une clé de ticket (ex. INN-269) ou dit « je prends le ticket… ».
argument-hint: "<KEY-123>"
---

# read-ticket — lire et qualifier un ticket

Lit un ticket et rend un verdict DoR. Ne crée, ne commente et ne modifie rien dans l'outil de tickets.

## Entrée
Une clé de ticket (ex. `INN-269`). Si le dev n'en donne pas, la lui demander.

## Étape 0 — Accéder au ticket
`ticket2pr-ticket-api read <CLÉ>` (JSON : fiche, commentaires, sous-tâches, historique). Le préfixe attendu est donné par `ticket2pr-ticket-api prefix` (`INN` par défaut) : une clé avec un autre préfixe, le signaler au dev avant de lire.

Le script lit `TICKET_API_URL` (config) et `TICKET_API_MAIL` / `TICKET_API_PASSWORD` (environnement du dev) ; ne jamais les demander ni les afficher. Avec l'API par défaut, un ticket n'a pas de champ « type » (le déduire du contenu, et le dire), les critères d'acceptation sont dans `acceptance` et le contexte dans `body`. Une autre API peut nommer ces champs autrement : lire ce que renvoie le script.

**Si l'accès échoue** (`⚠️ Accès à l'API de tickets impossible : …` : API arrêtée, login refusé, 2FA, droits, variable absente, ticket introuvable) :
1. Le dire clairement, en premier, avec la cause :
   `⚠️ Accès à l'API de tickets impossible : <cause>. Je n'ai pas pu lire <CLÉ>.`
2. Ne **rien inventer** du contenu du ticket et ne pas passer au plan.
3. Proposer deux options :
   - rétablir l'accès (`/ticket2pr:setup`, variables d'environnement) ;
   - **mode manuel** : le dev colle le contenu du ticket dans la conversation, et la suite de la procédure s'applique à ce texte. Le préciser dans la sortie (`Source : texte collé par le dev`).

## Étapes

1. **Lire le ticket en entier** : titre, description, critères d'acceptation, commentaires, sous-tâches. Ne pas résumer avant d'avoir tout lu.
2. **Identifier le type** (bug / feature / tâche) et comparer au template correspondant dans `${CLAUDE_PLUGIN_ROOT}/standards/templates/`.
3. **Vérifier la DoR** (voir `${CLAUDE_PLUGIN_ROOT}/standards/conventions.md`) :
   - titre clair ;
   - contexte suffisant pour comprendre le besoin ;
   - critères d'acceptation présents **et testables** (on peut écrire un test qui passe ou échoue) ;
   - pour un bug : étapes de reproduction, résultat obtenu, résultat attendu.
4. **Signaler toute donnée réelle** visible dans le ticket (noms, immatriculations, tarifs…) : ne jamais la recopier dans le code ou les tests, utiliser des données fictives.

## Sortie (affichée au dev, rien n'est écrit dans l'outil de tickets)

```
## <CLÉ> — <titre>
Source : API de tickets | texte collé par le dev
Type : bug | feature | tâche     Taille pressentie : S | M | L

Verdict DoR : ✅ Prêt | ❌ Pas prêt

### Ce qui manque (si pas prêt)
- <élément manquant> → question précise à poser au PO

### Critères d'acceptation retenus
1. …
```

## Règles
- Si la DoR n'est pas remplie : **ne pas passer au plan**. Proposer au dev les questions à poser au PO.
- Ne rien modifier dans l'outil de tickets sans accord explicite du dev.
- Étape suivante quand le ticket est prêt : `/ticket2pr:plan-ticket <CLÉ>`.
