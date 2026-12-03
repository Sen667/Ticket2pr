## Workflow IA (ticket → PR)

À coller dans le `CLAUDE.md` du dépôt (ne remplace pas le fichier existant).

- Pipeline : `/create-ticket` → `/plan-ticket KEY` → `/implement-ticket KEY` → `/pr KEY`. Détails : `.claude/workflow/README.md`.
- Tout commit commence par la clé du ticket (« ABC-123: ... »). Ne jamais utiliser `--no-verify`.
- Aucune décision d'architecture sans l'humain : elle se prend au plan et se trace dans `docs/adr/` (`/adr-create`). En cas de doute pendant l'implémentation, s'arrêter et demander.
- Connaissances du projet : `docs/kb/` (métier, environnements, design system, runbooks) et `docs/adr/`. Si la doc contredit le code, le code a raison : signaler l'écart.
- Principes de review : `REVIEW.md`. Commandes de check (tests, lint, typecheck) : `.claude/workflow/config.env`.
- Ne jamais pousser sur la branche de base ni forcer un push. La review agent ne remplace pas la review humaine de la PR.
