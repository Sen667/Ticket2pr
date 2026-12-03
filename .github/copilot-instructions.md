# Instructions GitHub Copilot — Ticket2PR

Appliquer `AGENTS.md` en entier, quel que soit le mode (chat, agent, review). Les procédures sont dans `.agents/skills/`.

- **L'IA propose, le dev décide** : plan validé avant d'implémenter, accord explicite avant tout ticket, PR, commentaire Jira ou message.
- Jamais de donnée réelle ni de secret dans le code, les tests ou la doc.
- Avant de rendre la main : `./scripts/checks.sh`, 3 essais de correction au maximum, puis résumer au dev.
