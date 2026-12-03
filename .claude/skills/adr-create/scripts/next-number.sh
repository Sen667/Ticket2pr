#!/usr/bin/env bash
# Affiche le prochain numéro d'ADR sur 4 chiffres (0001, 0002…), à partir de docs/adr/NNNN-*.md.
dir="${1:-docs/adr}"
last="$(ls "$dir" 2>/dev/null | grep -E '^[0-9]{4}-' | sed -E 's/^([0-9]{4}).*/\1/' | sort -n | tail -n1)"
printf '%04d\n' $(( 10#${last:-0} + 1 ))
