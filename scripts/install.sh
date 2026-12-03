#!/usr/bin/env bash
# Installe Ticket2PR.
#   scripts/install.sh            prépare le dépôt courant (le kit y est déjà)
#   scripts/install.sh /projet    copie le kit dans /projet SANS rien écraser, puis le prépare
# Les fichiers déjà présents et différents sont listés en fin de sortie : à fusionner à la main.
set -e
KIT="$(cd "$(dirname "$0")/.." && pwd)"
conflicts=(); copied=0

if [ -n "${1:-}" ]; then
  DEST="$(cd "$1" && pwd)"
  git -C "$DEST" rev-parse --show-toplevel >/dev/null 2>&1 || { echo "✖ $DEST n'est pas un dépôt git"; exit 1; }
  DEST="$(git -C "$DEST" rev-parse --show-toplevel)"
  [ "$DEST" != "$KIT" ] || { echo "✖ la destination est le kit lui-même : lance sans argument"; exit 1; }

  items=(.agents .claude .cursor .codex .vscode .github .ticket2pr scripts standards AGENTS.md REVIEW.md docs/kb docs/adr/0000-template.md)
  for it in "${items[@]}"; do
    while IFS= read -r f; do
      rel="${f#"$KIT"/}"
      case "$rel" in .claude/settings.local.json|.claude/worktrees/*) continue ;; esac
      if [ ! -e "$DEST/$rel" ]; then
        mkdir -p "$(dirname "$DEST/$rel")"; cp -p "$f" "$DEST/$rel"; copied=$((copied+1))
      elif ! cmp -s "$f" "$DEST/$rel"; then
        conflicts+=("$rel")
      fi
    done < <(find "$KIT/$it" -type f)
  done

  # Index ADR vide (sans les décisions de ce kit)
  if [ ! -e "$DEST/docs/adr/README.md" ]; then
    mkdir -p "$DEST/docs/adr"
    awk '{print} /^\|[- |]+\|$/ {exit}' "$KIT/docs/adr/README.md" > "$DEST/docs/adr/README.md"
  fi
  # CLAUDE.md : créé, ou complété par @AGENTS.md
  if [ ! -e "$DEST/CLAUDE.md" ]; then cp -p "$KIT/CLAUDE.md" "$DEST/CLAUDE.md"; copied=$((copied+1))
  elif ! grep -q '@AGENTS.md' "$DEST/CLAUDE.md"; then printf '\n@AGENTS.md\n' >> "$DEST/CLAUDE.md"; echo "✔ @AGENTS.md ajouté à CLAUDE.md"; fi
  # .gitignore : ajoute les lignes manquantes du kit
  touch "$DEST/.gitignore"
  while IFS= read -r l; do
    [ -z "$l" ] && continue
    case "$l" in \#*) continue ;; esac
    grep -qxF "$l" "$DEST/.gitignore" || echo "$l" >> "$DEST/.gitignore"
  done < "$KIT/.gitignore"
  echo "✔ $copied fichier(s) copié(s) dans $DEST"
  cd "$DEST"
else
  cd "$(git rev-parse --show-toplevel)"
fi

chmod +x scripts/*.sh .claude/hooks/*.sh .agents/skills/*/scripts/*.sh 2>/dev/null || true
grep -qxF '.workflow/' .gitignore 2>/dev/null || echo '.workflow/' >> .gitignore
bash scripts/sync-adapters.sh

command -v gh >/dev/null 2>&1 || echo "⚠ gh introuvable : pr en a besoin"
command -v gitleaks >/dev/null 2>&1 || echo "ℹ gitleaks recommandé pour le scan des secrets"
grep -Eq '^(TYPECHECK|LINT|TEST)_CMD="[^"]+"' .ticket2pr/config.env \
  || echo "ℹ Aucune commande de check dans .ticket2pr/config.env : repli sur les scripts npm"

if [ "${#conflicts[@]}" -gt 0 ]; then
  echo "⚠ Fichiers déjà présents et différents (non écrasés), à fusionner à la main :"
  printf '   %s\n' "${conflicts[@]}"
fi
echo "Terminé. Suite : skill setup (config, Jira, docs/kb), ou README."
