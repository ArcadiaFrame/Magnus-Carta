#!/usr/bin/env bash
# Check every service the stack depends on, from the service host.
# Reads stack/.env (or the file given with --env). Exit code = number of failures.
#
# Usage: scripts/healthcheck.sh [--env FILE]
set -euo pipefail

repo_root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
env_file="$repo_root/stack/.env"
if [[ "${1:-}" == "--env" ]]; then env_file="$2"; fi
[[ -f "$env_file" ]] || { echo "No env file at $env_file (copy stack/.env.example)" >&2; exit 1; }

# Read KEY=VALUE from the env file without executing it.
getenv() {
  grep -E "^$1=" "$env_file" | tail -n1 | cut -d= -f2- || true
}

host="$(getenv BIND_ADDR)"
kiwix="http://$host:$(getenv KIWIX_PORT)"
searxng="http://$host:$(getenv SEARXNG_PORT)"
webui="http://$host:$(getenv OPEN_WEBUI_PORT)"
vane="http://$host:$(getenv VANE_PORT)"
ollama="$(getenv OLLAMA_BASE_URL)"
model="$(getenv OLLAMA_EXPECTED_MODEL)"
eurooffice="$(getenv EUROOFFICE_URL)"

failures=0
pass() { printf '  OK    %-22s %s\n' "$1" "$2"; }
fail() { printf '  FAIL  %-22s %s\n' "$1" "$2"; failures=$((failures + 1)); }
skip() { printf '  SKIP  %-22s %s\n' "$1" "$2"; }
get()  { curl -fsS --max-time 10 "$@"; }
# Note: never pipe into `grep -q` here; with pipefail its early exit can fail
# the pipeline (SIGPIPE) and report a healthy service as down. Use <<< instead.

echo "Service host $host"

# kiwix: catalog, then a full-text search in the first book it lists.
if catalog="$(get "$kiwix/catalog/v2/entries?count=1")"; then
  pass kiwix "$kiwix"
  # The /search API wants the ZIM name (filename without .zim), not the
  # catalog's <name> (book name); take it from the entry's /content/ link.
  book="$(printf '%s' "$catalog" | grep -oE '<link type="text/html" href="[^"]*/content/[^"/]+"' \
    | head -n1 | sed -E 's#.*/content/([^"/]+)"#\1#')"
  if [[ -z "$book" ]]; then
    fail "kiwix search" "no ZIM files loaded (run scripts/fetch-dev-set.sh)"
  elif grep -q '<item>' <<<"$(get "$kiwix/search?books.name=$book&pattern=the&format=xml&pageLength=1" || true)"; then
    pass "kiwix search" "book $book"
  else
    fail "kiwix search" "no results in $book"
  fi
else
  fail kiwix "$kiwix unreachable"
fi

# SearXNG: JSON API must be enabled.
if grep -q '"results"' <<<"$(get "$searxng/search?q=test&format=json" || true)"; then
  pass searxng "$searxng (JSON)"
else
  fail searxng "$searxng/search?format=json failed"
fi

# Open WebUI
if grep -q '"status":[[:space:]]*true' <<<"$(get "$webui/health" || true)"; then
  pass open-webui "$webui"
else
  fail open-webui "$webui/health failed"
fi

# Vane
if get -o /dev/null "$vane/"; then
  pass vane "$vane"
else
  fail vane "$vane unreachable"
fi

# Ollama on DS9, and the expected model
if tags="$(get "$ollama/api/tags")"; then
  pass "ollama (DS9)" "$ollama"
  if [[ -z "$model" ]]; then
    skip "ollama model" "OLLAMA_EXPECTED_MODEL not set"
  elif grep -qF "\"name\":\"$model\"" <<<"$tags"; then
    pass "ollama model" "$model"
  else
    fail "ollama model" "$model not found on DS9"
  fi
else
  fail "ollama (DS9)" "$ollama/api/tags unreachable (is OLLAMA_HOST=0.0.0.0 on DS9?)"
fi

# Euro-Office (optional until Phase 2)
if [[ -z "$eurooffice" ]]; then
  skip euro-office "EUROOFFICE_URL not set"
elif [[ "$(get "$eurooffice/healthcheck" || true)" == "true" ]]; then
  pass euro-office "$eurooffice"
else
  fail euro-office "$eurooffice/healthcheck did not return true"
fi

echo "$failures failure(s)"
exit "$failures"
