#!/usr/bin/env bash
# Installe les hooks git de Ticket2PR dans le repo courant.
set -euo pipefail

root="$(git rev-parse --show-toplevel)"
cd "$root"

chmod +x hooks/* scripts/*.sh
git config core.hooksPath hooks

echo "✅ Hooks Ticket2PR installés (core.hooksPath = hooks)."
