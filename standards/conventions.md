# Conventions

## Tickets

- Clé Jira au format `PROJ-123` (projet Jira actuel : `KAN`, ex. `KAN-1`).
- Types : **bug**, **feature**, **tâche technique**. Chaque type a son template dans `templates/`.
- Definition of Ready (DoR) : un ticket est prêt quand il a un titre clair, un contexte, des critères d'acceptation **testables** (et des étapes de reproduction pour un bug).

## Statuts (3 mises à jour automatiques)

| Événement | Statut Jira |
|---|---|
| Plan validé | En cours (+ plan posté en commentaire) |
| PR créée | En revue (+ lien vers la PR) |
| PR mergée | Terminé |

## Branches

`<type>/<CLE-TICKET>-<titre-court>`, par exemple `feat/TMS-142-export-cmr-pdf`, `fix/TMS-201-calcul-tva`.

Types : `feat`, `fix`, `chore`, `refactor`, `docs`, `test`.

## Commits

Format Conventional Commits avec la clé du ticket :

```
feat(TMS-142): ajouter l'export PDF de la lettre de voiture
fix(TMS-201): corriger l'arrondi de la TVA sur les factures
```

Le hook `commit-msg` refuse tout commit sans clé de ticket (sauf merge, revert, fixup/squash).

## Taille des tickets (S / M / L)

| Taille | Critères |
|---|---|
| S | 1 à 3 fichiers, pas de migration |
| M | Plusieurs fichiers dans un même module |
| L | Plusieurs modules, migration SQL, auth/droits, multi-tenant ou sécurité |

L'agent propose une taille, le dev décide au moment de valider le plan.

## Documentation

- Doc par feature dans `docs/<feature>/`.
- Chaque doc commence par un frontmatter :

```yaml
---
owner: prenom.nom
last_reviewed: 2026-12-03
---
```
