# Instructions GitHub Copilot — Ticket2PR

Les règles de ce repo sont dans `AGENTS.md` : les appliquer en entier, quel que soit le mode (chat, agent, review).

Rappels essentiels :
- **L'IA propose, le dev décide.** Faire valider le plan avant toute implémentation. Demander un accord explicite avant de créer un ticket ou une PR, de commenter ou modifier un ticket Jira, ou d'envoyer un message.
- Les procédures (`read-ticket`, `create-ticket`) sont dans `.agents/skills/` : les suivre à la lettre.
- Jamais de données réelles ni de secrets dans le code, les tests ou la doc.
- Avant de rendre la main, lancer `./scripts/checks.sh` et corriger (3 essais maximum, puis s'arrêter et résumer).
