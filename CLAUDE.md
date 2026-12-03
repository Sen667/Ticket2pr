@AGENTS.md

## Spécifique à Claude Code
- Hooks `Stop` et `SubagentStop` (`.claude/settings.json`) : lancent `scripts/checks.sh` tant que `.workflow/.phase` vaut `implement`.
- Agents (`.claude/agents/`) : `ticket-reader`, `code-explorer`, `implementer`, `reviewer`. Skills `plan-ticket`, `implement-ticket` et `pr` : `.claude/skills/`.
- Les autres skills sont générés depuis `.agents/skills/` : ne pas éditer `.claude/skills/<nom>` à la main (`bash scripts/sync-adapters.sh`).
