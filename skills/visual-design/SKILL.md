---
name: visual-design
description: Rappelle le design system et les bonnes pratiques front-end du projet (tokens, composants, accessibilité, conventions) avant de toucher à l'interface. À utiliser pour tout ticket qui modifie de l'UI.
allowed-tools: Read Grep Glob
---

# visual-design — le design system en tête

Lecture seule.

## Entrée
Aucune.

## Étapes
1. Lire `docs/kb/design-system.md` (tokens, composants, patterns, bonnes pratiques) et `AGENTS.md` / `CLAUDE.md` du repo.
2. Vérifier dans le code que les composants cités existent toujours.

## Sortie
Un mémo de 20 lignes maximum, adapté au travail en cours :
- composants existants à **réutiliser** avant d'en créer (avec leur chemin) ;
- tokens (couleurs, espacements, typographie) à utiliser, jamais de valeur en dur ;
- règles d'accessibilité et de responsive ;
- interdits locaux (bibliothèques, patterns).

## Règles
- Doc et code divergent : le code fait foi, le signaler.
- `docs/kb/design-system.md` vide : le dire, ne rien inventer.
