#!/usr/bin/env bash
# Ticket2PR + AI dev setup, in one command (idempotent: re-running only completes what is missing).
#
#   bash install.sh                 plugin + required deps + optional plugins, asks before OpenSpec and preferences
#   bash install.sh --minimal       plugin + required deps only (caveman, ponytail, context7)
#   bash install.sh --yes           answer yes to every question (OpenSpec, preferences)
#   bash install.sh --source <dir>  install the plugin from a local folder instead of GitHub (tests, dev)
#
# Required deps are declared in .claude-plugin/plugin.json and installed by Claude Code with the plugin;
# their marketplaces must be added first, which is what this script does.
set -euo pipefail

SOURCE="Mathis1-H/Ticket2pr"
MINIMAL=0; YES=0
OPENSPEC_VERSION="2.2.0"
while [ $# -gt 0 ]; do
  case "$1" in
    --minimal) MINIMAL=1 ;;
    --yes|-y) YES=1 ;;
    --source) SOURCE="$(cd "${2:?--source needs a folder}" && pwd)"; shift ;;
    -h|--help) sed -n '2,10p' "$0" | sed 's/^# \{0,1\}//'; exit 0 ;;
    *) echo "✖ option inconnue : $1 (voir --help)" >&2; exit 1 ;;
  esac
  shift
done

say()  { printf '%s\n' "$*"; }
ok()   { printf '  ✔ %s\n' "$*"; }
warn() { printf '  ⚠ %s\n' "$*"; }
ask()  { # ask "question" -> 0 if yes. Non-interactive without --yes: no.
  [ "$YES" -eq 1 ] && return 0
  [ -t 0 ] || return 1
  local r; read -r -p "  ? $1 [o/N] " r; [[ "$r" =~ ^[oOyY] ]]
}

command -v claude >/dev/null || { echo "✖ Claude Code (commande claude) introuvable : https://code.claude.com" >&2; exit 1; }
command -v jq >/dev/null || { echo "✖ jq est nécessaire (brew install jq)" >&2; exit 1; }

marketplaces() { claude plugin marketplace list --json 2>/dev/null | jq -r '.[].name'; }
enabled_plugins() { claude plugin list --json 2>/dev/null | jq -r '.[] | select(.enabled) | .id'; }

add_marketplace() { # name source
  if marketplaces | grep -qx "$1"; then ok "catalogue $1 déjà présent"
  else claude plugin marketplace add "$2" >/dev/null && ok "catalogue $1 ajouté"; fi
}
install_plugin() { # id
  if enabled_plugins | grep -qx "$1"; then ok "$1 déjà installé"
  else claude plugin install "$1" --scope user >/dev/null && ok "$1 installé"; fi
}

say "▶ Ticket2PR (plugin + dépendances : caveman, ponytail, context7)"
add_marketplace caveman JuliusBrussee/caveman
add_marketplace ponytail DietrichGebert/ponytail
add_marketplace ticket2pr "$SOURCE"
install_plugin ticket2pr@ticket2pr
for dep in caveman@caveman ponytail@ponytail context7@anthropic-plugin-directory; do
  enabled_plugins | grep -qx "$dep" || { echo "✖ dépendance $dep absente après l'installation" >&2; exit 1; }
done
ok "dépendances actives"

if [ "$MINIMAL" -eq 0 ]; then
  say "▶ Plugins optionnels (claude-mem, playwright, github, floorplan)"
  add_marketplace thedotmack thedotmack/claude-mem
  add_marketplace floorplan haydenschmitty/floorplan
  for p in claude-mem@thedotmack playwright@anthropic-plugin-directory github@anthropic-plugin-directory floorplan@floorplan; do
    install_plugin "$p" || warn "$p : installation impossible, à refaire avec /plugin"
  done
  command -v bun >/dev/null || warn "bun absent : claude-mem en a besoin (https://bun.sh, ou npm i -g bun)"
fi

say "▶ Outils et préférences"
if command -v openspec >/dev/null; then ok "OpenSpec déjà installé ($(openspec --version 2>/dev/null || echo '?'))"
elif ! command -v npm >/dev/null; then warn "npm absent : OpenSpec non installé (plans des repos qui ont openspec/)"
elif ask "Installer OpenSpec $OPENSPEC_VERSION (npm i -g @fission-ai/openspec) ?"; then
  npm install -g "@fission-ai/openspec@$OPENSPEC_VERSION" >/dev/null && ok "OpenSpec $OPENSPEC_VERSION installé"
else warn "OpenSpec non installé (relancez ce script ou /ticket2pr:setup)"; fi

# Shared dev preferences: copied next to the Ticket2PR config, imported from ~/.claude/CLAUDE.md by one line.
PREFS_DIR="${XDG_CONFIG_HOME:-$HOME/.config}/ticket2pr"
PREFS_LINE="@$PREFS_DIR/CLAUDE.ticket2pr.md"
mkdir -p "$PREFS_DIR"
plugin_dir="$(claude plugin list --json 2>/dev/null | jq -r '.[] | select(.id=="ticket2pr@ticket2pr") | .installPath // empty')"
[ -n "$plugin_dir" ] && [ -f "$plugin_dir/standards/claude-global.md" ] || plugin_dir="$(cd "$(dirname "$0")" && pwd)"
if grep -qxF "$PREFS_LINE" "$HOME/.claude/CLAUDE.md" 2>/dev/null; then
  cp "$plugin_dir/standards/claude-global.md" "$PREFS_DIR/CLAUDE.ticket2pr.md" && ok "préférences de dev mises à jour"
elif ask "Ajouter les préférences de dev partagées à ~/.claude/CLAUDE.md (une ligne d'import, rien d'écrasé) ?"; then
  cp "$plugin_dir/standards/claude-global.md" "$PREFS_DIR/CLAUDE.ticket2pr.md"
  mkdir -p "$HOME/.claude"; printf '\n%s\n' "$PREFS_LINE" >> "$HOME/.claude/CLAUDE.md"
  ok "préférences ajoutées (retirer la ligne $PREFS_LINE pour les désactiver)"
else warn "préférences non ajoutées"; fi

cat <<'EOF'

✅ Ticket2PR est installé pour tous vos repos (CLI et app Desktop).

  Ce qui est actif
    • ticket2pr   du ticket à la PR : /ticket2pr:read-ticket, plan-ticket, implement-ticket, pr…
    • caveman     réponses courtes (/caveman lite|full|ultra, « stop caveman »)
    • ponytail    code minimal et revue (/ponytail-review)
    • context7    documentation à jour des bibliothèques (MCP)
    • + optionnels : claude-mem (mémoire entre sessions), playwright, github, floorplan

  Prochaines étapes
    1. Redémarrez Claude Code (ou /reload-plugins dans une session ouverte).
    2. Dans un repo : /ticket2pr:setup  (API de tickets, checks, interdictions de sécurité)
    3. Identifiants de l'API dans votre shell, jamais dans un fichier :
         export TICKET_API_MAIL="..."  TICKET_API_PASSWORD="..."
    4. Tout comprendre : /ticket2pr:help

  Principe : l'IA propose, le dev décide. Rien n'est créé, poussé ni publié sans votre « oui ».
EOF
