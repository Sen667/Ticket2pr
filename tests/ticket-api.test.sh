#!/usr/bin/env bash
# shellcheck disable=SC2034  # out/rc are read inside check() through eval
# Tests de ticket-api.sh sur une API simulée (aucune vraie donnée, aucun vrai compte).
# AC1 lecture · AC2 échec lisible · AC3 création renvoie la clé · AC4 aucun secret en sortie
set -uo pipefail
here="$(cd "$(dirname "$0")" && pwd)"; sh="$here/../bin/ticket2pr-ticket-api"
tmp="$(mktemp -d)"; pids=()
trap 'kill "${pids[@]}" 2>/dev/null; rm -rf "$tmp"' EXIT
export TICKET2PR_CONFIG="$tmp/none.env"  # never read the developer's real config
n=0; ko=0
check() { n=$((n+1)); if eval "$2"; then echo "ok   $1"; else echo "FAIL $1"; ko=$((ko+1)); fi; }

start() { rm -f "$tmp/port.$1"; python3 -I "$here/mock_api.py" "$tmp/port.$1" "$1" & pids+=($!); while [[ ! -s "$tmp/port.$1" ]]; do sleep 0.05; done
          local port; port="$(cat "$tmp/port.$1")"
          export TICKET_API_URL="http://127.0.0.1:$port/api/" TICKET_API_PASSWORD="mdp-fictif"; }
export TICKET_API_MAIL="dev@example.test" TICKET_API_PASSWORD="mdp-fictif"

start ok
out="$("$sh" read INN-269 2>&1)"
check "AC1 lit INN-269 en direct" '[[ "$(jq -r .title <<<"$out")" == "Exemple" ]]'
out="$("$sh" read INN-999 2>&1)"; rc=$?
check "AC2 ticket introuvable → message clair, code ≠ 0" '[[ $rc -ne 0 && "$out" == *"de tickets impossible"* ]]'
out="$("$sh" read "INN-1;rm" 2>&1)"; rc=$?
check "clé invalide refusée avant tout appel" '[[ $rc -ne 0 && "$out" == *"clé de ticket invalide"* ]]'
out="$("$sh" get admin/users/../../auth 2>&1)"; rc=$?
check "get refuse un chemin avec ..  (hors de l'API)" '[[ $rc -ne 0 && "$out" == *"chemin invalide"* ]]'
out="$(echo '{"title":"x"}' | "$sh" create - 2>&1)"; rc=$?
check "create refuse un JSON sans project_id/assignee" '[[ $rc -ne 0 && "$out" == *"obligatoires"* ]]'
out="$(echo '{"project_id":1,"title":"Exemple","assignee_user_id":2}' | "$sh" create - 2>&1)"
check "AC3 create renvoie la clé de l'API" '[[ "$(jq -r .ref <<<"$out")" == "INN-7" ]]'

TICKET_API_PASSWORD="mauvais" out="$("$sh" read INN-269 2>&1)"; rc=$?
check "AC2 login refusé → cause affichée" '[[ $rc -ne 0 && "$out" == *"HTTP 401"* ]]'
check "AC4 ni mot de passe ni jeton en sortie" '[[ "$out" != *"mauvais"* && "$out" != *"jeton-fictif"* ]]'

start 2fa
out="$("$sh" read INN-269 2>&1)"; rc=$?
check "AC2 2FA requis → message explicite" '[[ $rc -ne 0 && "$out" == *"2FA"* ]]'

TICKET_API_URL="http://127.0.0.1:1/api/" out="$("$sh" read INN-269 2>&1)"; rc=$?
check "AC2 API arrêtée → message explicite" '[[ $rc -ne 0 && "$out" == *"injoignable"* ]]'

start ok
check "prefix : INN par défaut" '[[ "$("$sh" prefix)" == "INN" ]]'
check "get refuse une URL absolue (le jeton ne part que vers TICKET_API_URL)" \
  '! "$sh" get "http://evil.example/x" >/dev/null 2>&1'

# Autre logiciel de tickets : tout se règle par variables, sans toucher au script.
export TICKET_API_LOGIN_PATH=v2/sign-in TICKET_API_LOGIN_USER_FIELD=email TICKET_API_TOKEN_JQ=.data.jwt \
       TICKET_API_READ_PATH='v2/issues/{ref}' TICKET_API_CREATE_PATH=v2/issues \
       TICKET_API_CREATE_REQUIRED=title TICKET_API_KEY_PREFIX=PRJ
out="$("$sh" read PRJ-5 2>&1)"
check "autre API : login, jeton et lecture configurés" '[[ "$(jq -r .title <<<"$out")" == "Autre outil" ]]'
out="$(echo '{"title":"Exemple"}' | "$sh" create - 2>&1)"
check "autre API : création avec champs obligatoires configurés" '[[ "$(jq -r .key <<<"$out")" == "PRJ-9" ]]'
check "autre API : prefix configuré" '[[ "$("$sh" prefix)" == "PRJ" ]]'

echo "$((n-ko))/$n"; exit $((ko>0))
