#!/usr/bin/env bash
# Fetch raw HTML and, if Chrome/Chromium is installed, a rendered DOM.
# Extract a small set of common page and analytics identifiers for comparison.
#
# Usage:
#   ./04-fingerprint.sh <url>
#
# Example:
#   ./04-fingerprint.sh https://example.com/
#
# This script loads a public page. It does not submit forms or authenticate.

set -euo pipefail

URL="${1:?Usage: $0 <url>}"
UA="Mozilla/5.0 (X11; Linux x86_64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/120.0 Safari/537.36"
TMPDIR="$(mktemp -d)"
trap 'rm -rf "$TMPDIR"' EXIT

echo "=== RAW HTML (JavaScript not executed) ==="
if curl --fail --silent --show-error --location --max-time 30 \
  -A "$UA" "$URL" -o "$TMPDIR/raw.html"; then
  echo "[*] Retrieved $(wc -c < "$TMPDIR/raw.html" | tr -d ' ') bytes."
  echo "[*] Selected fingerprints:"
  grep -oiE 'siteId.{0,30}|matomo.{0,40}|google.?tag.?manager.{0,40}|gtm-[A-Z0-9]+' \
    "$TMPDIR/raw.html" | sort -fu | head -n 80 || true
  grep -oiE '<title>[^<]*</title>' "$TMPDIR/raw.html" | head -n 5 || true
else
  echo "[!] Could not retrieve raw HTML." >&2
  exit 1
fi

echo
echo "=== RENDERED DOM (optional) ==="
CHROME_BIN="$(command -v google-chrome || command -v google-chrome-stable || command -v chromium || command -v chromium-browser || true)"

if [[ -z "$CHROME_BIN" ]]; then
  echo "[i] Chrome/Chromium not found; rendered-DOM check skipped."
else
  if "$CHROME_BIN" --headless --disable-gpu --disable-dev-shm-usage \
    --virtual-time-budget=12000 --dump-dom "$URL" \
    > "$TMPDIR/rendered.html" 2>"$TMPDIR/chrome.log"; then
    echo "[*] Rendered DOM contains $(wc -c < "$TMPDIR/rendered.html" | tr -d ' ') bytes."
    echo "[*] Selected fingerprints:"
    grep -oiE 'siteId.{0,30}|matomo.{0,40}|google.?tag.?manager.{0,40}|gtm-[A-Z0-9]+' \
      "$TMPDIR/rendered.html" | sort -fu | head -n 80 || true
    grep -oiE '<title>[^<]*</title>' "$TMPDIR/rendered.html" | head -n 5 || true
  else
    echo "[!] Browser rendering failed; see browser diagnostics on your system."
  fi
fi

echo
echo "[i] Compare identifiers across sites as leads, not proof of common ownership."
echo "[i] A difference between raw HTML and rendered DOM may indicate client-side changes,"
echo "    but inspect the relevant page source and network requests before drawing conclusions."
