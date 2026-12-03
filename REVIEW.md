# Principes de review

Lus par l'agent `reviewer`. À adapter : ce sont des défauts raisonnables, pas des vérités. Un principe vérifiable vaut mieux que dix principes vagues.

## 1. Conformité au ticket (BLOQUANT si absent)
- Chaque critère d'acceptation a un test ou un code qui le prouve.
- Rien de plus que le plan : tout fichier ou comportement hors plan est signalé hors-scope.

## 2. Correction
- Cas limites et erreurs gérés là où le plan les attend (valeurs nulles, vides, concurrence, droits).
- Aucun test supprimé, désactivé ou assoupli pour faire passer les checks.

## 3. Tests
- Un test échoue sans le changement et passe avec.
- Pas de test qui n'asserte rien, ni de dépendance à l'heure, à l'ordre ou au réseau.

## 4. Sécurité et données
- Aucune donnée personnelle ni secret dans le code, les logs ou les jeux de test.
- Entrées validées aux frontières ; requêtes paramétrées ; autorisations vérifiées côté serveur.

## 5. Compatibilité et effets de bord
- Interfaces publiques, schémas, migrations et configuration : compatibles ou signalés explicitement.
- Tout effet de bord est listé pour la description de la PR.

## 6. Cohérence avec le projet
- Respect des décisions de `docs/adr/` (cite l'ADR en cas d'écart) et des conventions de `CLAUDE.md`.
- Composants et tokens du design system réutilisés (`docs/kb/design-system.md`).

## 7. Lisibilité (MINEUR sauf cas grave)
- Noms clairs, fonctions courtes, pas de code mort, commentaires utiles seulement.

## Gravité
- **BLOQUANT** : AC non couvert, bug avéré, faille, perte de données, test affaibli.
- **MAJEUR** : risque réel de régression, effet de bord non géré, écart à un ADR.
- **MINEUR** : lisibilité, style, optimisation sans risque.
