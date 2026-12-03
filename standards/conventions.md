# Conventions

## Tickets

- Clé Jira au format `PROJ-123` (projet Jira actuel : `KAN`, ex. `KAN-1`).
- Types : **bug**, **feature**, **tâche technique**. Chaque type a son template dans `templates/`.
- Definition of Ready (DoR) : un ticket est prêt quand il a un titre clair, un contexte, des critères d'acceptation **testables** (et des étapes de reproduction pour un bug).

## Statuts Jira

| Événement | Jira |
|---|---|
| Plan validé | Plan posté en commentaire |
| PR créée | Commentaire avec le lien de la PR + transition `JIRA_TRANSITION_AFTER_PR` (ex. En revue) |
| PR mergée | Terminé |

Chaque mise à jour demande l'accord du dev (voir `AGENTS.md`).

## Branches

`<type>/<CLE-TICKET>-<titre-court>`, par exemple `feat/KAN-142-export-cmr-pdf`, `fix/KAN-201-calcul-tva`.

Types : `feat`, `fix`, `chore`, `refactor`, `docs`, `test`. Bug → `fix`, feature → `feat`, tâche → `chore`.

## Commits

Format Conventional Commits avec la clé du ticket :

```
feat(KAN-142): ajouter l'export PDF de la lettre de voiture
fix(KAN-201): corriger l'arrondi de la TVA sur les factures
```

Chaque commit contient la clé du ticket (c'est ce qui permet `where-ticket`). Titre de PR : `type(KEY): titre court`.

## Taille des tickets (S / M / L)

| Taille | Critères |
|---|---|
| S | 1 à 3 fichiers, pas de migration |
| M | Plusieurs fichiers dans un même module |
| L | Plusieurs modules, migration SQL, auth/droits, multi-tenant ou sécurité |

L'agent propose une taille, le dev décide au moment de valider le plan. Modèles proposés : S et M → `sonnet`, L → `opus`, pour l'implémentation (`modele`) et la review (`modele_review`). Le dev peut choisir un autre modèle pour chacun, au plan ou au lancement de `implement-ticket`. En cas de doute, prendre le niveau supérieur.

## Documentation

- Doc par feature dans `docs/<feature>/`.
- Chaque doc commence par un frontmatter :

```yaml
---
owner: prenom.nom
last_reviewed: 2026-12-03
---
```
