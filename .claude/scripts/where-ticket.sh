#!/usr/bin/env bash
# Usage : where-ticket.sh KEY-123
# Localise un ticket à partir des messages de commit. Déterministe, sans LLM.
set -u
key="${1:-}"
[ -z "$key" ] && { echo "Usage : $0 KEY-123" >&2; exit 1; }

ROOT="$(git rev-parse --show-toplevel)" || exit 1
cd "$ROOT" || exit 1
# shellcheck disable=SC1091
source .claude/workflow/config.env 2>/dev/null

git fetch --quiet --all --tags 2>/dev/null || echo "(fetch impossible : résultat basé sur les références locales)" >&2

pattern="(^|[^A-Za-z0-9])${key}([^0-9]|$)"
commits="$(git log --all --extended-regexp --grep="$pattern" --format='%h')"

if [ -z "$commits" ]; then
  echo "Aucun commit trouvé pour $key."
  echo "Rappel : le numéro de ticket doit figurer dans le message de commit (hook commit-msg)."
  exit 0
fi

echo "Commits ($key) :"
git log --all --extended-regexp --grep="$pattern" --format='  %h %ad %an  %s' --date=short
echo

branches="$(for c in $commits; do git branch -r --contains "$c" --format='%(refname:short)'; done | grep -v 'HEAD' | sort -u)"
echo "Branches distantes contenant ces commits :"
if [ -z "$branches" ]; then echo "  (aucune : commits seulement en local ou sur une branche non poussée)"; else printf '  %s\n' $branches; fi
echo

tags="$(for c in $commits; do git tag --contains "$c"; done | sort -u)"
echo "Tags contenant ces commits :"
if [ -z "$tags" ]; then echo "  (aucun)"; else printf '  %s\n' $tags; fi
echo

echo "Environnements (ENV_BRANCH_MAP) :"
for pair in ${ENV_BRANCH_MAP:-}; do
  br="${pair%%=*}"
  env="${pair##*=}"
  if printf '%s\n' "$branches" | grep -qx "origin/$br"; then
    echo "  ✔ $env  (origin/$br)"
  else
    echo "  ✖ $env  (origin/$br)"
  fi
done
