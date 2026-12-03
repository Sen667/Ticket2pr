---
name: create-ticket
description: Crée un ticket Jira bien rédigé (bug, feature ou tâche) en guidant le dev, selon les templates de l'équipe, et ne le crée qu'après sa validation. À utiliser quand le dev veut créer, ouvrir ou rédiger un ticket, ou décrit un besoin ou un bug à tracer.
argument-hint: "<description du besoin ou du bug>"
disable-model-invocation: true
---

# create-ticket — créer un ticket prêt à être développé

Crée un ticket Jira qui passe la Definition of Ready (DoR) du premier coup, au format de l'équipe, sans donnée réelle.

**Règle d'or : rien n'est créé dans Jira sans un « oui » explicite du dev.**

## Entrée

Ce que le dev a écrit avec sa demande (ex. « create-ticket l'export PDF de la CMR plante quand il y a plus de 10 lignes »), ou rien. S'il n'a rien écrit, lui demander en une phrase ce qu'il veut tracer.

## Configuration

Lire `.ticket2pr/config.env` :
- `JIRA_PROJECT_KEY` : projet Jira par défaut (ex. `KAN`) ;
- `JIRA_TYPE_BUG`, `JIRA_TYPE_FEATURE`, `JIRA_TYPE_TASK` : correspondance entre nos types et ceux de l'instance Jira.

Si le fichier est absent ou un type introuvable, récupérer via l'outil Jira la liste des types du projet et demander au dev lequel utiliser.

### Destination : Jira ou API de tickets
Selon `TICKET_PROVIDER` (`.ticket2pr/config.env`) : `api` → API de tickets, `jira` ou vide → Jira (si vide, suggérer de lancer `setup`). Si le dev demande un ticket de **l'API de tickets** (clés au préfixe donné par `.agents/skills/_shared/ticket-api.sh prefix`, `INN` par défaut), les étapes 1 à 6 sont identiques (même template, mêmes AC, même brouillon) et l'étape 7 change :
- avec l'API par défaut, un ticket n'a **pas de champ type** : garder le type dans le titre (`[Bug]`, `[Feature]`, `[Tâche]`) et mettre la description du template dans `body`, les AC dans `acceptance` ;
- champs **obligatoires** (par défaut `project_id`, `title`, `assignee_user_id` ; réglable par `TICKET_API_CREATE_REQUIRED`) : les lister avec `.agents/skills/_shared/ticket-api.sh get admin/projects` et `get admin/users`, puis les faire choisir au dev. Ne jamais en deviner un ;
- doublons : `get 'admin/tasks?t.title$contains=<mot>'` ;
- priorité, date d'échéance : seulement si le dev les a donnés ;
- variables d'environnement `TICKET_API_*` : voir le README, ne jamais les demander ni les afficher.

## Étapes

### 1. Identifier le type
- **bug** : quelque chose qui marchait ou devrait marcher ne marche pas.
- **feature** : un nouveau besoin utilisateur.
- **tâche** : travail technique sans changement visible (montée de version, dette, outillage).

Si c'est ambigu, demander. Ne pas deviner.

### 2. Charger le template
`standards/templates/ticket-bug.md`, `ticket-feature.md` ou `ticket-task.md`.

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
- **DoR** (voir `standards/conventions.md`) : titre clair, contexte, AC testables, et pour un bug, étapes de reproduction + résultat obtenu + résultat attendu.
- **Données réelles** : si le dev a donné des noms de clients ou de conducteurs, des immatriculations, des adresses, des tarifs ou des numéros de facture réels, les remplacer par des valeurs fictives (ex. « Transports Exemple », `AA-123-AA`) et le signaler au dev.
- **Secrets** : si une clé, un token ou un mot de passe apparaît, ne jamais le recopier ; alerter le dev et lui recommander de le révoquer.
- **Doublons** : chercher dans le projet Jira les tickets ouverts aux mots-clés proches (via l'outil Jira). S'il y en a, les lister avec leur clé et demander si on crée quand même.
- **Taille pressentie** : S / M / L selon le tableau de `standards/conventions.md` (le dev décidera au plan).

### 6. Présenter le brouillon
Afficher exactement ce qui sera créé :

```
Projet : KAN        Type Jira : Bug        Taille pressentie : S
Titre  : L'export PDF de la lettre de voiture échoue au-delà de 10 lignes

<description complète, au format du template>

Doublons possibles : aucun | KAN-12 « … »
Données remplacées : aucune | 2 noms de clients remplacés par des valeurs fictives
DoR : ✅
```

Le titre Jira ne reprend pas le préfixe `[Bug]` / `[Feature]` du template : le type est déjà porté par le champ Jira.

Puis demander : **« Je crée ce ticket dans Jira ? (oui / modifier / annuler) »**
- **modifier** : appliquer les changements demandés et représenter le brouillon ;
- **annuler** : ne rien créer ; proposer de sauvegarder le brouillon en local si le dev le souhaite.

### 7. Créer le ticket (après « oui » uniquement)
Via l'outil Jira : projet, type, titre, description. Ne renseigner l'assigné, la priorité, les labels ou le sprint que si le dev l'a demandé.

Pour un ticket de l'API : écrire le JSON (`project_id`, `title`, `assignee_user_id`, `body`, `acceptance`, + `priority`/`due_date` si demandés) dans un fichier temporaire hors du repo, puis `.agents/skills/_shared/ticket-api.sh create <fichier>`. La clé à annoncer est le champ `ref` de la réponse.

Afficher ensuite la clé et le lien du ticket créé (pour l'API : la clé seule, sauf si elle renvoie une URL), et proposer la suite :
- ticket prêt → `read-ticket <CLÉ>` pour le prendre, puis un plan au format `standards/templates/plan.md` ;
- ticket avec des « À préciser » → le transmettre au PO avant de le développer.

## Si l'accès à Jira (ou à l'API de tickets) échoue
Le dire clairement, avec la cause (`⚠️ Accès Jira impossible : <cause>` ou le message `⚠️ Accès à l'API de tickets impossible : …` du script). Ne pas réessayer en boucle et ne **jamais** annoncer un ticket comme créé sans clé renvoyée par Jira. Afficher le brouillon final en Markdown pour que le dev puisse le coller dans Jira à la main, et indiquer comment reconnecter le MCP Atlassian (section « Agents » du README).
