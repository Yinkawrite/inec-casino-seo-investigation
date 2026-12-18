#!/usr/bin/env bash
# Query the Internet Archive CDX API for archived URLs under a domain.
#
# Usage:
#   ./01-archive-enumerate.sh <domain> [keyword-filter-regex]
#
# Example:
#   ./01-archive-enumerate.sh inecnigeria.org 'casino|slot|instant|france'
#
# This enumerates matching archived URL keys returned by CDX. It does not
# establish when pages were published or whether they were live simultaneously.

set -euo pipefail

DOMAIN="${1:?Usage: $0 <domain> [keyword-filter-regex]}"
FILTER="${2:-casino|slot|instant|france}"

if [[ ! "$DOMAIN" =~ ^[A-Za-z0-9.-]+$ ]]; then
  echo "[!] Supply a hostname only (no scheme, path or query string)." >&2
  exit 2
fi

OUTFILE="${DOMAIN//[^a-zA-Z0-9]/_}_archive_urls.txt"
TMPFILE="$(mktemp)"
trap 'rm -f "$TMPFILE"' EXIT

echo "[*] Querying the Internet Archive CDX API for ${DOMAIN}..."
curl --fail --silent --show-error --location --get \
  --data-urlencode "url=${DOMAIN}/*" \
  --data-urlencode "output=txt" \
  --data-urlencode "fl=timestamp,original" \
  --data-urlencode "collapse=urlkey" \
  "https://web.archive.org/cdx/search/cdx" > "$TMPFILE"

if [[ -s "$TMPFILE" ]]; then
  grep -iE -- "$FILTER" "$TMPFILE" | sort -k1,1 > "$OUTFILE" || true
else
  : > "$OUTFILE"
fi

COUNT="$(wc -l < "$OUTFILE" | tr -d ' ')"
echo "[*] ${COUNT} matching archived URL records written to ${OUTFILE}"

if [[ "$COUNT" -gt 0 ]]; then
  echo "[*] Earliest matching capture:"
  head -n 1 "$OUTFILE"
  echo "[*] Latest matching capture:"
  tail -n 1 "$OUTFILE"
else
  echo "[i] No matching URLs were returned for this query."
fi

echo
echo "[i] The result depends on archive coverage, CDX parameters and the keyword filter."
echo "[i] A CDX capture timestamp is not necessarily the page's publication date."
