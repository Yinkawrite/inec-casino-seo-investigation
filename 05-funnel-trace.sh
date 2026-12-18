#!/usr/bin/env bash
# Record HTTP redirect responses one hop at a time using GET requests.
#
# Usage:
#   ./05-funnel-trace.sh <entry-url> [max-hops]
#
# Example:
#   ./05-funnel-trace.sh 'https://example.com/go/' 8
#
# This is a command-line HTTP trace. It does not execute JavaScript, preserve
# browser cookies, or necessarily reproduce geo-/session-dependent browser routes.

set -euo pipefail

URL="${1:?Usage: $0 <entry-url> [max-hops]}"
MAX_HOPS="${2:-8}"
UA="Mozilla/5.0 (X11; Linux x86_64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/120.0 Safari/537.36"

if ! [[ "$MAX_HOPS" =~ ^[0-9]+$ ]] || [[ "$MAX_HOPS" -lt 1 ]]; then
  echo "[!] max-hops must be a positive integer." >&2
  exit 2
fi

TMPDIR="$(mktemp -d)"
trap 'rm -rf "$TMPDIR"' EXIT
CURRENT="$URL"
declare -A SEEN=()

for ((HOP=1; HOP<=MAX_HOPS; HOP++)); do
  if [[ -n "${SEEN[$CURRENT]+x}" ]]; then
    echo "[!] Redirect loop detected; stopping."
    break
  fi
  SEEN["$CURRENT"]=1

  echo "=== Hop ${HOP} ==="
  echo "$CURRENT"

  : > "$TMPDIR/headers"
  if ! curl --silent --show-error --location-trusted=false \
    --max-time 30 --max-redirs 0 \
    -A "$UA" -D "$TMPDIR/headers" -o /dev/null "$CURRENT"; then
    echo "[!] Request failed or timed out."
    break
  fi

  STATUS="$(awk '/^HTTP\// {code=$2} END {print code}' "$TMPDIR/headers")"
  LOCATION="$(awk 'BEGIN{IGNORECASE=1} /^Location:/ {sub(/^[^:]*:[[:space:]]*/, ""); sub(/\r$/, ""); value=$0} END {print value}' "$TMPDIR/headers")"

  echo "HTTP status: ${STATUS:-unknown}"

  if [[ -z "$LOCATION" ]]; then
    echo "[*] No Location header; no further HTTP redirect observed."
    break
  fi

  NEXT="$(python3 -c 'import sys; from urllib.parse import urljoin; print(urljoin(sys.argv[1], sys.argv[2]))' "$CURRENT" "$LOCATION")"
  echo "Location: $NEXT"
  echo

  CURRENT="$NEXT"
done

echo "[i] The trace records HTTP Location headers only. JavaScript navigation and browser-only"
echo "    behaviour may produce additional hops that this script will not show."
echo "[i] Review query strings before sharing logs; they may contain visitor or session identifiers."
