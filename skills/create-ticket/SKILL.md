---
name: create-ticket
description: Crée un ticket bien rédigé (bug, feature ou tâche) dans l'outil de tickets (API HTTP) en guidant le dev, selon les templates de l'équipe, et ne le crée qu'après sa validation. À utiliser quand le dev veut créer, ouvrir ou rédiger un ticket, ou décrit un besoin ou un bug à tracer.
argument-hint: "<description du besoin ou du bug>"
disable-model-invocation: true
---

# create-ticket — créer un ticket prêt à être développé

Crée un ticket qui passe la Definition of Ready (DoR) du premier coup, au format de l'équipe, sans donnée réelle.

**Règle d'or : rien n'est créé dans l'outil de tickets sans un « oui » explicite du dev.**

## Entrée

Ce que le dev a écrit avec sa demande (ex. « l'export PDF de la CMR plante quand il y a plus de 10 lignes »), ou rien. S'il n'a rien écrit, lui demander en une phrase ce qu'il veut tracer.

## Accès à l'outil de tickets
Tout passe par `ticket2pr-ticket-api` (`prefix`, `get`, `create`). Les variables `TICKET_API_*` sont réglées par `/ticket2pr:setup` : ne jamais les demander ni les afficher.
- Avec l'API par défaut, un ticket n'a **pas de champ type** : garder le type dans le titre (`[Bug]`, `[Feature]`, `[Tâche]`), la description du template dans `body`, les AC dans `acceptance`.
- Champs **obligatoires** (par défaut `project_id`, `title`, `assignee_user_id` ; réglable par `TICKET_API_CREATE_REQUIRED`) : les lister avec `ticket2pr-ticket-api get admin/projects` et `get admin/users`, puis les faire choisir au dev. Ne jamais en deviner un.

## Étapes

### 1. Identifier le type
- **bug** : quelque chose qui marchait ou devrait marcher ne marche pas.
- **feature** : un nouveau besoin utilisateur.
- **tâche** : travail technique sans changement visible (montée de version, dette, outillage).

Si c'est ambigu, demander. Ne pas deviner.

### 2. Charger le template
`${CLAUDE_PLUGIN_ROOT}/standards/templates/` (`ticket-bug.md`, `ticket-feature.md` ou `ticket-task.md`).

### 3. Compléter avec le dev
Remplir le template avec ce que le dev a déjà dit, puis poser **en une seule fois** les questions sur ce qui manque vraiment (3 à 5 questions maximum). Exemples :
- Bug : environnement ? étapes exactes ? résultat obtenu vs attendu ? fréquence, nombre d'utilisateurs touchés ?
- Feature : pour qui ? quel problème métier ? qu'est-ce qui est hors scope ?
- Tâche : pourquoi maintenant ? quels modules impactés ?

Si le dev ne sait pas, noter « À préciser » plutôt qu'inventer.

### 4. Rédiger les critères d'acceptation
Format « Étant donné… quand… alors… ». Chaque critère doit être **testable** : on peut écrire un test qui passe ou échoue.

| ❌ Pas testable | ✅ Testable |
|---|---|
| L'export doit être rapide | Étant donné une lettre de voiture de 50 lignes, quand j'exporte en PDF, alors le fichier est généré en moins de 3 s |
| Gérer les erreurs | Étant donné un ordre de transport sans adresse de livraison, quand je valide, alors un message indique le champ manquant et rien n'est enregistré |

Pour un bug, toujours inclure : « Un test de non-régression couvre le cas ».

### 5. Contrôler avant de proposer
- **DoR** (voir `${CLAUDE_PLUGIN_ROOT}/standards/conventions.md`) : titre clair, contexte, AC testables, et pour un bug, étapes de reproduction + résultat obtenu + résultat attendu.
- **Données réelles** : si le dev a donné des noms de clients ou de conducteurs, des immatriculations, des adresses, des tarifs ou des numéros de facture réels, les remplacer par des valeurs fictives (ex. « Transports Exemple », `AA-123-AA`) et le signaler au dev.
- **Secrets** : si une clé, un token ou un mot de passe apparaît, ne jamais le recopier ; alerter le dev et lui recommander de le révoquer.
- **Doublons** : `ticket2pr-ticket-api get 'admin/tasks?t.title$contains=<mot>'` sur 1 ou 2 mots-clés. S'il y en a, les lister avec leur clé et demander si on crée quand même.
- **Taille pressentie** : S / M / L selon le tableau de `${CLAUDE_PLUGIN_ROOT}/standards/conventions.md` (le dev décidera au plan).

### 6. Présenter le brouillon
Afficher exactement ce qui sera créé :

```
Projet : <projet choisi>   Assigné : <personne choisie>   Taille pressentie : S
Titre  : [Bug] L'export PDF de la lettre de voiture échoue au-delà de 10 lignes

<description complète, au format du template>

Critères d'acceptation : …
Doublons possibles : aucun | INN-12 « … »
Données remplacées : aucune | 2 noms de clients remplacés par des valeurs fictives
DoR : ✅
```

Puis demander : **« Je crée ce ticket ? (oui / modifier / annuler) »**
- **modifier** : appliquer les changements demandés et représenter le brouillon ;
- **annuler** : ne rien créer ; proposer de sauvegarder le brouillon en local si le dev le souhaite.

### 7. Créer le ticket (après « oui » uniquement)
Écrire le JSON (`project_id`, `title`, `assignee_user_id`, `body`, `acceptance`, + `priority` / `due_date` seulement si le dev les a donnés) dans un fichier temporaire hors du repo, puis `ticket2pr-ticket-api create <fichier>`. La clé à annoncer est le champ `ref` de la réponse.

Afficher la clé et proposer la suite :
- ticket prêt → `/ticket2pr:read-ticket <CLÉ>` puis `/ticket2pr:plan-ticket <CLÉ>` ;
- ticket avec des « À préciser » → le transmettre au PO avant de le développer.

## Si l'accès à l'API échoue
Le dire clairement, avec le message du script (`⚠️ Accès à l'API de tickets impossible : …`). Ne pas réessayer en boucle et ne **jamais** annoncer un ticket comme créé sans clé renvoyée par l'API. Afficher le brouillon final en Markdown pour que le dev puisse le saisir à la main, et proposer `/ticket2pr:setup` pour vérifier l'accès.
