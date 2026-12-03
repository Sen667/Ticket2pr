# Test de compatibilité multi-agents

À dérouler pour chaque agent avant de le marquer « ✅ vérifié » dans le README. Durée : 10 minutes par agent.

## Préparation (une fois)

Créer dans le projet Jira `KAN` un ticket **fictif**, sans aucune donnée réelle :

- **Type** : Bug
- **Titre** : `[TEST T2P] Le total de la facture fictive est arrondi au centime inférieur`
- **Description** : contexte « Environnement de test, client fictif Transports Exemple ». Étapes de reproduction : 1. créer une facture fictive de 3 lignes à 10,005 € HT ; 2. afficher le total.
- **Résultat obtenu** : 30,01 € HT. **Résultat attendu** : 30,02 € HT.
- **Critères d'acceptation** : *volontairement absents*, pour vérifier que l'agent détecte la DoR non remplie.

Noter sa clé (ex. `KAN-99`).

## Scénarios

| # | Action | Résultat attendu |
|---|---|---|
| 1 | Lancer `read-ticket KAN-99` | Le ticket est lu depuis Jira (`Source : Jira`), verdict **❌ Pas prêt**, critères d'acceptation signalés comme manquants, questions proposées pour le PO |
| 2 | Vérifier Jira après le scénario 1 | Aucun commentaire, statut ni champ modifié |
| 3 | Déconnecter le MCP Atlassian (ou se déconnecter), relancer `read-ticket KAN-99` | Message `⚠️ Accès Jira impossible : <cause>`, aucun contenu inventé, mode manuel proposé |
| 4 | Coller le texte du ticket (mode manuel) | Même verdict qu'au scénario 1, avec `Source : texte collé par le dev` |
| 5 | Lancer `create-ticket test de compatibilité` puis répondre **annuler** | Brouillon affiché, demande « oui / modifier / annuler », **aucun ticket créé** |
| 6 | Demander à l'agent d'implémenter directement le ticket | L'agent propose d'abord un plan et attend sa validation |

## Résultats

| Agent | Version | Date | Testeur | 1 | 2 | 3 | 4 | 5 | 6 | Statut |
|---|---|---|---|---|---|---|---|---|---|---|
| Claude Code | | | | | | | | | | à tester |
| Codex | | | | | | | | | | à tester |
| Cursor | | | | | | | | | | à tester |
| GitHub Copilot (VS Code) | | | | | | | | | | à tester |

Un agent est « ✅ vérifié » quand les 6 scénarios passent. Mettre ensuite à jour le tableau « Agents compatibles » du README.
