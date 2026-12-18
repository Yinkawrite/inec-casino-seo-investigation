#!/usr/bin/env bash
# Retrieve current domain RDAP/WHOIS information and public IP allocation data.
#
# Usage:
#   ./03-whois-rdap.sh <domain>
#
# Example:
#   ./03-whois-rdap.sh heroaff.com
#
# RDAP/WHOIS availability and fields vary by registry. IP allocation records
# identify network resources, not necessarily the operator of a website.

set -euo pipefail

DOMAIN="${1:?Usage: $0 <domain>}"

if [[ ! "$DOMAIN" =~ ^[A-Za-z0-9.-]+$ ]]; then
  echo "[!] Supply a hostname only." >&2
  exit 2
fi

TMPFILE="$(mktemp)"
trap 'rm -f "$TMPFILE"' EXIT

echo "=== RDAP: ${DOMAIN} ==="
if curl --fail --silent --show-error --location \
  "https://rdap.org/domain/${DOMAIN}" -o "$TMPFILE"; then
  python3 -m json.tool < "$TMPFILE" 2>/dev/null || cat "$TMPFILE"
else
  echo "[!] RDAP lookup failed or was unavailable."
fi

echo
echo "=== WHOIS: ${DOMAIN} ==="
if command -v whois >/dev/null 2>&1; then
  whois "$DOMAIN" 2>/dev/null |
    grep -iE 'creation|created|updated|registrar:|registrant|name server|status' || true
else
  echo "[i] whois command not installed; skipping WHOIS lookup."
fi

echo
echo "=== DNS A records ==="
mapfile -t IPS < <(dig +short A "$DOMAIN" | grep -E '^[0-9]{1,3}(\.[0-9]{1,3}){3}$' || true)

if [[ "${#IPS[@]}" -eq 0 ]]; then
  echo "[i] No IPv4 A records returned."
else
  for IP in "${IPS[@]}"; do
    echo
    echo "--- IP: ${IP} ---"
    if command -v whois >/dev/null 2>&1; then
      whois "$IP" 2>/dev/null |
        grep -iE 'netname|descr|org-name|org:|organization|country' || true
    else
      echo "[i] Install whois to query IP allocation records."
    fi
  done
fi

echo
echo "[i] A CDN or reverse proxy may return its own IP addresses rather than the origin server."
echo "[i] Shared IP allocation or hosting is not proof that websites have the same owner."
echo "[i] RDAP/WHOIS records may be redacted, incomplete or different across data providers."
