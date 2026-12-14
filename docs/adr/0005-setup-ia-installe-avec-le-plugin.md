# ADR-0005 : le setup IA de l'équipe s'installe avec Ticket2PR

- Statut : accepté
- Date : 2026-12-14

## Contexte
Chaque dev installait à la main les mêmes outils (caveman, ponytail, context7, claude-mem, OpenSpec…) et recopiait ses préférences. Résultat : des machines différentes, des consignes différentes.

## Décision
- **Dépendances strictes** dans `plugin.json` : `caveman@caveman`, `ponytail@ponytail`, `context7@anthropic-plugin-directory`. Claude Code les installe avec Ticket2PR. Les catalogues tiers sont autorisés par `allowCrossMarketplaceDependenciesOn` dans `marketplace.json`.
- Claude Code n'ajoute pas lui-même les catalogues des dépendances (constaté sur un `HOME` vide : « no marketplace you have added lists it », plugin non chargé). **`install.sh`** les ajoute avant l'installation, puis installe les optionnels (claude-mem, playwright, github, floorplan), OpenSpec et les préférences partagées après accord.
- context7 vient du catalogue intégré `anthropic-plugin-directory` : aucun catalogue à ajouter.
- claude-mem reste **optionnel** : il dépend de bun et c'est le plus fragile.
- Préférences : `standards/claude-global.md` (version neutre, sans contexte personnel) copié dans `~/.config/ticket2pr/` et importé par une ligne `@…` dans `~/.claude/CLAUDE.md`. Rien n'est écrasé.

## Conséquences
- Si une dépendance est désinstallée ou désactivée, Ticket2PR ne se charge plus : `/ticket2pr:help` et `/ticket2pr:setup` le signalent.
- caveman avertit à l'installation (« yarn or pnpm lockfile ») : sans effet, ses hooks n'utilisent que des modules Node intégrés.
- Un MCP context7 ajouté à la main fait doublon avec le plugin : `/ticket2pr:setup` propose de le retirer.
