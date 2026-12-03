# Grille de review

Utilisée par l'agent de review (contexte vierge) et par les relecteurs humains.

## Niveaux

| Niveau | Sens | Bloque la PR ? |
|---|---|---|
| **Bloquant** | Bug, faille de sécurité, AC non couvert, non-respect d'un ADR, donnée réelle ou secret dans le code | Oui |
| **À corriger** | Écart aux conventions, test manquant hors AC, doc pas à jour | Oui, sauf accord explicite du relecteur |
| **Suggestion** | Amélioration possible, lisibilité, refacto | Non |
| **Détail** | Nommage, formatage, cosmétique | Non |

## Points de contrôle

1. **Plan** : le diff correspond au plan validé, rien hors scope.
2. **AC** : chaque critère d'acceptation a au moins un test.
3. **ADR** : aucune décision existante n'est contredite ; tout choix structurant a son ADR.
4. **Sécurité** : requêtes paramétrées, validation des entrées, droits par client (multi-tenant), pas de secret, pas de donnée réelle, logs sans données personnelles.
5. **Doc** : la doc de la feature est à jour (frontmatter `owner` + `last_reviewed`).
6. **Conventions** : branche, commits, structure (voir `conventions.md`).

## Format du rapport (posté en commentaire de la PR)

```
## Revue agent — <CLE-TICKET>
Verdict : ✅ OK | ⚠️ À corriger | ❌ Bloquant

### Bloquant
- fichier:ligne — problème — correction proposée

### À corriger
### Suggestions
### Couverture des AC
| AC | Test | Statut |
```

Le rapport **prépare** la relecture humaine, il ne la remplace pas.
