#!/usr/bin/env bash
# Download the Dev set ZIMs (see docs/CONTENT.md) into ZIM_DIR.
#
# For each book name, finds the newest dated release in the Kiwix download
# listing, downloads it with resume, verifies its SHA-256 (from the mirror's
# .sha256, falling back to .meta4), then moves it into place atomically.
#
# Usage: scripts/fetch-dev-set.sh [--dest DIR] [--base URL] [BOOK ...]
#   BOOK   e.g. wikipedia_en_100_mini (default: the Dev set)
#   --dest defaults to ZIM_DIR from stack/.env, else stack/data/zim
#   --base defaults to https://download.kiwix.org/zim/wikipedia
set -euo pipefail

repo_root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
base="https://download.kiwix.org/zim/wikipedia"
dest=""
books=()

while [[ $# -gt 0 ]]; do
  case "$1" in
    --dest) dest="$2"; shift 2 ;;
    --base) base="${2%/}"; shift 2 ;;
    -h|--help) sed -n '2,13p' "$0"; exit 0 ;;
    *) books+=("$1"); shift ;;
  esac
done

if [[ ${#books[@]} -eq 0 ]]; then
  books=(wikipedia_en_100_mini wikipedia_en_ray_charles_maxi)
fi

if [[ -z "$dest" ]]; then
  env_zim=""
  if [[ -f "$repo_root/stack/.env" ]]; then
    env_zim="$(grep -E '^ZIM_DIR=' "$repo_root/stack/.env" | tail -n1 | cut -d= -f2- || true)"
  fi
  dest="${env_zim:-./data/zim}"
  # Relative paths in .env are relative to stack/.
  [[ "$dest" = /* ]] || dest="$repo_root/stack/$dest"
fi
mkdir -p "$dest"

log() { printf '%s\n' "$*" >&2; }

# Print the expected sha256 for URL $1, or nothing if unavailable.
expected_sha256() {
  local url="$1" sum
  if sum="$(curl -fsSL "$url.sha256" 2>/dev/null)"; then
    sum="${sum%% *}"
    if [[ "$sum" =~ ^[0-9a-f]{64}$ ]]; then printf '%s\n' "$sum"; return; fi
  fi
  if sum="$(curl -fsSL "$url.meta4" 2>/dev/null)"; then
    sum="$(printf '%s' "$sum" | grep -oE '<hash type="sha-256">[0-9a-f]{64}</hash>' \
      | head -n1 | sed -E 's/.*>([0-9a-f]{64})<.*/\1/')"
    [[ -n "$sum" ]] && printf '%s\n' "$sum"
  fi
}

listing="$(curl -fsSL "$base/")"

for book in "${books[@]}"; do
  file="$(printf '%s' "$listing" \
    | grep -oE "${book}_[0-9]{4}-[0-9]{2}\.zim\"" | tr -d '"' | sort -uV | tail -n1 || true)"
  if [[ -z "$file" ]]; then
    log "ERROR: no release of '$book' found at $base/"
    exit 1
  fi

  if [[ -f "$dest/$file" ]]; then
    log "OK    $file already present"
    continue
  fi

  url="$base/$file"
  sha="$(expected_sha256 "$url")"
  if [[ -z "$sha" ]]; then
    log "ERROR: no checksum published for $file (.sha256 / .meta4); refusing to install"
    exit 1
  fi

  log "GET   $file"
  rc=0
  curl -fL --retry 5 --retry-delay 5 -C - -o "$dest/$file.part" "$url" || rc=$?
  if [[ $rc -eq 33 ]]; then
    # Server refused the byte range: restart the download from scratch.
    log "WARN  server does not support resume; restarting $file"
    rm -f "$dest/$file.part"
    rc=0
    curl -fL --retry 5 --retry-delay 5 -o "$dest/$file.part" "$url" || rc=$?
  fi
  if [[ $rc -ne 0 ]]; then
    log "ERROR: download of $file failed (curl exit $rc); partial file kept for resume"
    exit 1
  fi

  actual="$(sha256sum "$dest/$file.part" | cut -d' ' -f1)"
  if [[ "$actual" != "$sha" ]]; then
    log "ERROR: checksum mismatch for $file (expected $sha, got $actual); removing partial file"
    rm -f "$dest/$file.part"
    exit 1
  fi
  mv -f "$dest/$file.part" "$dest/$file"
  chmod a+r "$dest/$file"   # kiwix-serve runs as a non-root user
  log "OK    $file (sha256 verified)"

  # Remove older releases of the same book.
  for old in "$dest/${book}"_????-??.zim; do
    [[ -e "$old" && "$(basename "$old")" != "$file" ]] || continue
    log "PRUNE $(basename "$old")"
    rm -f "$old"
  done
done

log "Done. Restart kiwix to load new files: (cd stack && docker compose restart kiwix)"
