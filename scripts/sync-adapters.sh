#!/usr/bin/env bash
# Génère les adaptateurs d'agents à partir des procédures communes de .agents/skills/<nom>/SKILL.md :
#   .claude/skills/<nom>/SKILL.md   (Claude Code)  : même frontmatter + renvoi
#   .cursor/commands/<nom>.md       (Cursor)       : renvoi
# Les skills propres à Claude Code (plan-ticket, implement-ticket, pr) n'ont pas de source commune : non touchés.
# Usage : scripts/sync-adapters.sh [--check]   (--check : n'écrit rien, échoue si un adaptateur est périmé)
set -u
cd "$(git rev-parse --show-toplevel)" || exit 1
check=0; [ "${1:-}" = "--check" ] && check=1
drift=0

emit() { # fichier, contenu (stdin)
  local f="$1" new; new="$(cat)"
  if [ "$check" -eq 1 ]; then
    [ "$(cat "$f" 2>/dev/null)" = "$new" ] || { echo "périmé : $f"; drift=1; }
  else
    mkdir -p "$(dirname "$f")"; printf '%s\n' "$new" > "$f"
  fi
}

for src in .agents/skills/*/SKILL.md; do
  name="$(basename "$(dirname "$src")")"
  front="$(awk '/^---$/{n++; next} n==1' "$src")"
  # YAML : une description non quotée ne peut pas contenir « : » (le skill ne se chargerait pas)
  if printf '%s\n' "$front" | grep -E '^description: [^"].*: ' >/dev/null; then
    echo "frontmatter invalide : $src (description à mettre entre guillemets)"; drift=1; [ "$check" -eq 1 ] || exit 1
  fi
  [ -n "$(printf '%s\n' "$front" | grep -E '^name: ')" ] || { echo "frontmatter sans name : $src"; drift=1; }
  emit ".claude/skills/$name/SKILL.md" <<EOT
---
$front
---

# /$name (Claude Code)

Adaptateur généré par \`scripts/sync-adapters.sh\` : ne pas éditer ici.
Lis et suis **exactement** \`.agents/skills/$name/SKILL.md\`, avec ce que le dev a écrit après la commande.
EOT
  emit ".cursor/commands/$name.md" <<EOT
# $name

Adaptateur généré par \`scripts/sync-adapters.sh\` : ne pas éditer ici.
Respecte \`AGENTS.md\`, puis lis et suis **exactement** \`.agents/skills/$name/SKILL.md\`, avec ce que le dev a écrit après la commande.
EOT
done

[ "$check" -eq 1 ] && [ "$drift" -eq 1 ] && { echo "Lance : bash scripts/sync-adapters.sh"; exit 1; }
[ "$check" -eq 0 ] && echo "✔ adaptateurs régénérés"
exit 0
