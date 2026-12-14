#!/usr/bin/env bash
# Accès minimal à l'API HTTP d'un outil de tickets, pour les skills read-ticket / create-ticket.
# Générique : fonctionne avec n'importe quel logiciel qui offre un login + lecture + création de ticket
# en JSON ; tout ce qui est spécifique à l'outil se règle par variables d'environnement.
#
#   ticket-api.sh prefix            affiche le préfixe de clé géré par l'API (ex. INN)
#   ticket-api.sh read <REF>        lit un ticket (ex. INN-269)
#   ticket-api.sh get <chemin>      GET d'un chemin relatif (listes de projets, utilisateurs, doublons…)
#   ticket-api.sh create <fichier>  POST de création avec le JSON du fichier ('-' = stdin)
#
# Obligatoires (jamais dans le code) :
#   TICKET_API_URL        ex. http://localhost:4000/api/
#   TICKET_API_MAIL       identifiant du compte
#   TICKET_API_PASSWORD   son mot de passe
#
# Réglages optionnels (défauts = API innodev) :
#   TICKET_API_KEY_PREFIX       préfixe des clés gérées par cette API         (INN)
#   TICKET_API_LOGIN_PATH       chemin du login                               (auth/login)
#   TICKET_API_LOGIN_USER_FIELD champ JSON de l'identifiant dans le login     (mail)
#   TICKET_API_TOKEN_JQ         où lire le jeton dans la réponse (filtre jq)  (.user.token)
#   TICKET_API_READ_PATH        lecture, {ref} remplacé par la clé            (admin/tasks/detail?t.ref$eq={ref})
#   TICKET_API_CREATE_PATH      chemin de création                            (admin/tasks)
#   TICKET_API_CREATE_REQUIRED  champs obligatoires du JSON, séparés par ","  (project_id,title,assignee_user_id)
#
# shortcut: un login par appel, pas de cache de jeton ; à revoir si le rate limiting du login gêne.
# shortcut: authentification Bearer par mail + mot de passe uniquement (pas d'OAuth, pas de clé d'API).
# Le mot de passe et le jeton ne sont jamais affichés ni passés en argument de commande (stdin).
# `create` ne doit être appelé qu'après le « oui » explicite du dev (règle des skills, pas du script).

set -euo pipefail

fail() { echo "⚠️ Accès à l'API de tickets impossible : $1" >&2; exit 1; }

PREFIX="${TICKET_API_KEY_PREFIX:-INN}"
LOGIN_PATH="${TICKET_API_LOGIN_PATH:-auth/login}"
USER_FIELD="${TICKET_API_LOGIN_USER_FIELD:-mail}"
TOKEN_JQ="${TICKET_API_TOKEN_JQ:-.user.token}"
DEFAULT_READ_PATH='admin/tasks/detail?t.ref$eq={ref}'  # variable à part : un "}" dans ${…:-…} fermerait l'expansion
READ_PATH="${TICKET_API_READ_PATH:-$DEFAULT_READ_PATH}"
CREATE_PATH="${TICKET_API_CREATE_PATH:-admin/tasks}"
CREATE_REQUIRED="${TICKET_API_CREATE_REQUIRED:-project_id,title,assignee_user_id}"

cmd="${1:-}"; shift || true
if [[ "$cmd" == "prefix" ]]; then echo "$PREFIX"; exit 0; fi

: "${TICKET_API_URL:?variable TICKET_API_URL absente}"
: "${TICKET_API_MAIL:?variable TICKET_API_MAIL absente}"
: "${TICKET_API_PASSWORD:?variable TICKET_API_PASSWORD absente}"
command -v jq >/dev/null || fail "jq n'est pas installé"

base="${TICKET_API_URL%/}/"

# http <méthode> <chemin> : en-têtes curl lus sur stdin ($HEADERS), JSON dans $BODY.
# Écrit le corps sur stdout ; échoue avec un message lisible si le code HTTP n'est pas 2xx.
http() {
  local method="$1" path="$2" out code resp
  out="$(printf '%s' "${HEADERS:-}" | curl -sS --globoff --max-time 20 -X "$method" \
          -H @- -H 'Content-Type: application/json' -w '\n%{http_code}' \
          ${BODY:+--data-binary @<(printf '%s' "$BODY")} "${base}${path}" 2>&1)" \
    || fail "API injoignable (${base}) — le serveur est-il lancé ?"
  code="${out##*$'\n'}"; resp="${out%$'\n'*}"
  case "$code" in
    2*) printf '%s\n' "$resp" ;;
    401|403) fail "session ou droits refusés (HTTP $code)" ;;
    404) fail "introuvable (HTTP 404)" ;;
    *) fail "HTTP $code — $(jq -r '.error // .message // empty' <<<"$resp" 2>/dev/null || true)" ;;
  esac
}

login() {
  local resp
  resp="$(BODY="$(jq -n --arg f "$USER_FIELD" --arg u "$TICKET_API_MAIL" --arg p "$TICKET_API_PASSWORD" \
                   '{($f):$u,password:$p}')" HEADERS="" http POST "$LOGIN_PATH")" || exit 1  # bash 3.2 : pas de set -e dans $(...)
  if [[ "$(jq -r '.twoFactorRequired // false' <<<"$resp")" == "true" ]]; then
    fail "2FA requis pour ce compte : utiliser un compte sans 2FA (dev) ou un compte de service"
  fi
  jq -er "$TOKEN_JQ" <<<"$resp" || fail "réponse de login inattendue (jeton introuvable : $TOKEN_JQ)"
}

authed() { # <méthode> <chemin> [json]
  local token; token="$(login)" || exit 1
  BODY="${3:-}" HEADERS="Authorization: Bearer ${token}"$'\n' http "$1" "$2"
}

case "$cmd" in
  read)
    ref="${1:-}"
    [[ "$ref" =~ ^[A-Za-z]+-[0-9]+$ ]] || fail "clé de ticket invalide (attendu : ${PREFIX}-123)"
    authed GET "${READ_PATH//\{ref\}/$ref}"
    ;;
  get)
    path="${1:-}"
    # Chemin relatif seulement : jamais d'URL absolue (le jeton ne part que vers TICKET_API_URL) ni de "..".
    [[ "$path" =~ ^[A-Za-z0-9_][A-Za-z0-9_./?\&=,%\$\|-]*$ && "$path" != *..* && "$path" != *//* ]] \
      || fail "chemin invalide (relatif à TICKET_API_URL, sans '..')"
    authed GET "$path"
    ;;
  create)
    src="${1:-}"; [[ -n "$src" ]] || fail "fichier JSON manquant"
    if [[ "$src" == "-" ]]; then payload="$(cat)"; else payload="$(cat "$src")"; fi
    jq -e --arg req "$CREATE_REQUIRED" '. as $p | ($req | split(",") | all(.[]; . as $k | $p | has($k)))' \
      <<<"$payload" >/dev/null || fail "JSON invalide : champs obligatoires ($CREATE_REQUIRED)"
    authed POST "$CREATE_PATH" "$payload"
    ;;
  *)
    echo "Usage : ticket-api.sh prefix | read <REF> | get <chemin> | create <fichier|->" >&2
    exit 2
    ;;
esac
