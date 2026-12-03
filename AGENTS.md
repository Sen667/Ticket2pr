# AGENTS.md — règles communes pour tous les agents IA

Ce fichier s'applique à tout agent qui travaille sur ce repo (Claude Code, Cursor, Codex, Copilot…).

## Principe

**L'IA propose, le dev décide.** Aucun ticket, commentaire Jira, PR ou message n'est créé ou envoyé sans validation explicite du dev.

## Avant de coder

1. Lire le ticket **en direct** (pas de résumé intermédiaire). Le n° de ticket est la clé de tout le flux.
2. Lire `standards/` et les ADR de `docs/adr/` qui concernent la zone touchée.
3. Proposer un plan au format `standards/templates/plan.md` et attendre sa validation.
4. Toute décision d'architecture identifiée au plan donne lieu à un ADR (`standards/templates/adr.md`).

## Pendant l'implémentation

- Suivre le plan validé. **Interdiction de faire un choix structurant non prévu** (nouvelle dépendance, nouveau pattern, changement de schéma) : s'arrêter et revenir au plan.
- Un test par critère d'acceptation (AC).
- Chaque commit contient le n° de ticket (voir `standards/conventions.md`).
- Mettre à jour la doc de la feature dans `docs/` avant la PR.

## Données et sécurité

- **Jamais de données réelles** (noms de clients ou de conducteurs, immatriculations, adresses, tarifs, factures) dans le code, les tests, les fixtures, les exemples ou la doc : uniquement des données fictives.
- **Jamais de secret** (clé API, token, mot de passe, chaîne de connexion) dans le code ou les logs : variables d'environnement uniquement. Si un secret apparaît, le signaler immédiatement.
- Requêtes SQL **paramétrées** uniquement. Validation des entrées. Cloisonnement par client (multi-tenant) vérifié sur chaque requête.
- Logs sans données personnelles.
- Aucune commande ni écriture sur un environnement de production.

## Boucles et limites

- Checks automatiques en échec : corriger, au maximum 3 essais, puis rendre la main au dev avec un résumé.
- Écarts relevés par la review : retour à l'implémentation, au maximum 2 tours, puis rendre la main au dev.

## Références

- Conventions : `standards/conventions.md`
- Grille de review : `standards/review-grid.md`
- Templates : `standards/templates/`
- Décisions : `docs/adr/`
