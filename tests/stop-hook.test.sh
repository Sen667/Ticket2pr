#!/usr/bin/env bash
# shellcheck disable=SC2034  # out/rc/sdir are read inside check() through eval
# Tests of hooks/stop-checks.sh: the hook runs in every session of the machine, so it must stay silent
# outside a git repo or outside the "implement" phase, and gate the implementer only.
set -uo pipefail
here="$(cd "$(dirname "$0")/.." && pwd)"
hook="$here/hooks/stop-checks.sh"; state="$here/bin/ticket2pr-state"
tmp="$(mktemp -d)"; trap 'rm -rf "$tmp"' EXIT
export XDG_STATE_HOME="$tmp/state" TICKET2PR_CONFIG="$tmp/none.env"
n=0; ko=0
check() { n=$((n+1)); if eval "$2"; then echo "ok   $1"; else echo "FAIL $1"; ko=$((ko+1)); fi; }
run() { out="$(cd "$1" && printf '%s' "${2:-{\}}" | CLAUDE_PROJECT_DIR="$1" bash "$hook" 2>&1)"; rc=$?; }

mkdir -p "$tmp/nogit"
out="$(cd "$tmp/nogit" && echo '{}' | env -u CLAUDE_PROJECT_DIR bash "$hook" 2>&1)"; rc=$?
check "hors d'un repo git : exit 0, silencieux" '[[ $rc -eq 0 && -z "$out" ]]'

repo="$tmp/repo"; mkdir -p "$repo/.ticket2pr"
git -C "$repo" init -q -b main && git -C "$repo" -c user.email=t@example.test -c user.name=t commit -q --allow-empty -m init
echo 'TEST_CMD="false"' > "$repo/.ticket2pr/config.env"; echo x > "$repo/file.txt"

run "$repo"
check "repo sans phase : exit 0, silencieux" '[[ $rc -eq 0 && -z "$out" ]]'

(cd "$repo" && "$state" phase implement)
run "$repo"
check "implement + test en échec : exit 2 (l'agent continue)" '[[ $rc -eq 2 && "$out" == *"essai 1/3"* ]]'
check "aucun fichier d'état dans le repo" '[[ -z "$(git -C "$repo" status --porcelain -- .workflow)" && ! -e "$repo/.workflow" ]]'

run "$repo" '{"agent_type":"ticket2pr:code-explorer"}'
check "SubagentStop d'un autre agent : ignoré" '[[ $rc -eq 0 && -z "$out" ]]'
run "$repo" '{"agent_type":"ticket2pr:implementer"}'
check "SubagentStop de ticket2pr:implementer : contrôlé" '[[ $rc -eq 2 ]]'

run "$repo"
sdir="$(cd "$repo" && "$state" dir)"
check "3e échec : rend la main (exit 0) avec un log" '[[ $rc -eq 0 && -s "$sdir/checks-failed.log" ]]'

echo 'TEST_CMD="true"' > "$repo/.ticket2pr/config.env"
(cd "$repo" && "$state" reset-checks)
run "$repo"
check "checks verts : exit 0, compteur remis à zéro" '[[ $rc -eq 0 && ! -e "$sdir/.checks-attempts" ]]'

out="$(cd "$repo" && TICKET_API_KEY_PREFIX='' "$here/bin/ticket2pr-ticket-api" prefix 2>&1)"; rc=$?
check "repo sans origin/HEAD : les scripts sous set -e ne s'arrêtent pas" '[[ $rc -eq 0 && "$out" == "INN" ]]'
out="$(cd "$repo" && "$here/bin/ticket2pr-config" 2>&1)"
check "repo sans origin/HEAD : BASE_BRANCH retombe sur main" '[[ "$out" == *"BASE_BRANCH=\"main\""* ]]'

(cd "$repo" && "$state" phase paused)
echo 'TEST_CMD="false"' > "$repo/.ticket2pr/config.env"
run "$repo"
check "phase paused : rien ne tourne" '[[ $rc -eq 0 && -z "$out" ]]'

echo "$((n-ko))/$n ok"; [[ $ko -eq 0 ]]
