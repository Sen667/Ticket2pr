---
name: visual-design
description: Rappelle le design system et les bonnes pratiques front-end du projet (tokens, composants, accessibilité, conventions) avant de toucher à l'interface. À utiliser pour tout ticket qui modifie de l'UI.
allowed-tools: Read Grep Glob
---

# /visual-design : le design system en tête

## Étapes
1. Lis `docs/kb/design-system.md` (tokens, composants, patterns, bonnes pratiques) et `CLAUDE.md`.
2. Rends un mémo de 20 lignes maximum, pertinent pour le travail en cours :
   - les composants existants à **réutiliser** avant d'en créer (avec leur chemin) ;
   - les tokens (couleurs, espacements, typographie) à utiliser, jamais de valeur codée en dur ;
   - les règles d'accessibilité et de responsive du projet ;
   - les interdits locaux (bibliothèques, patterns à éviter).
3. Vérifie dans le code que les composants cités existent toujours. S'il y a une différence entre la doc et le code, le code fait foi : signale-la.
4. Si `docs/kb/design-system.md` est vide, dis-le : n'invente pas de règles.
