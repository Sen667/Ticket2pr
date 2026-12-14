# shellcheck shell=bash
# Shared helpers for the Ticket2PR plugin scripts (bin/*, hooks/*). Source it, do not run it.
#   t2p_root          git root of the current repo (fails outside a git repo)
#   t2p_load_config   global config, then repo config, then auto-detected defaults
#   t2p_state_dir     per-repo workflow state, outside the repo (created on demand)

T2P_GLOBAL_CONFIG="${TICKET2PR_CONFIG:-${XDG_CONFIG_HOME:-$HOME/.config}/ticket2pr/config.env}"
T2P_STATE_HOME="${XDG_STATE_HOME:-$HOME/.local/state}/ticket2pr"
T2P_VARS="TICKET_API_URL TICKET_API_KEY_PREFIX TICKET_API_LOGIN_PATH TICKET_API_LOGIN_USER_FIELD TICKET_API_TOKEN_JQ
  TICKET_API_READ_PATH TICKET_API_CREATE_PATH TICKET_API_CREATE_REQUIRED TICKET_REGEX
  TYPECHECK_CMD LINT_CMD TEST_CMD CHECKS_MAX_ATTEMPTS BASE_BRANCH ENV_BRANCH_MAP"

t2p_root() { git rev-parse --show-toplevel 2>/dev/null; }

# Order: global file < repo .ticket2pr/config.env < shell environment < auto-detection for what is still empty.
# Secrets never live in these files: TICKET_API_MAIL / TICKET_API_PASSWORD come from the environment.
t2p_load_config() {
  local root v; local -a env=(); root="$(t2p_root)" || root=""
  # An exported variable always wins over the files: remember them before sourcing.
  for v in $T2P_VARS; do [ -n "${!v+x}" ] && [[ "$(declare -p "$v" 2>/dev/null)" == "declare -x"* ]] && env+=("$v=${!v}"); done
  # shellcheck disable=SC1090
  [ -f "$T2P_GLOBAL_CONFIG" ] && source "$T2P_GLOBAL_CONFIG"
  # shellcheck disable=SC1091
  [ -n "$root" ] && [ -f "$root/.ticket2pr/config.env" ] && source "$root/.ticket2pr/config.env"
  # shellcheck disable=SC2163  # v is "NAME=value": export it as is
  for v in ${env[@]+"${env[@]}"}; do export "$v"; done
  if [ -z "${BASE_BRANCH:-}" ] && [ -n "$root" ]; then
    # No origin/HEAD (no remote, renamed remote): must not abort callers running under set -e
    BASE_BRANCH="$(git -C "$root" symbolic-ref --short refs/remotes/origin/HEAD 2>/dev/null || true)"
    BASE_BRANCH="${BASE_BRANCH#origin/}"
  fi
  BASE_BRANCH="${BASE_BRANCH:-main}"
  TICKET_REGEX="${TICKET_REGEX:-[A-Z][A-Z0-9]+-[0-9]+}"
  CHECKS_MAX_ATTEMPTS="${CHECKS_MAX_ATTEMPTS:-3}"
}

# One folder per repo: "<repo name>-<hash of its absolute path>" (two clones never share state).
t2p_state_dir() {
  local root hash dir
  root="$(t2p_root)" || return 1
  hash="$(printf '%s' "$root" | shasum | cut -c1-8)"
  dir="$T2P_STATE_HOME/$(basename "$root")-$hash"
  mkdir -p "$dir" && printf '%s\n' "$dir"
}
