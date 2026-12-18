#!/usr/bin/env bash
# Retrieve publicly indexed Certificate Transparency records from crt.sh.
#
# Usage:
#   ./02-cert-history.sh <domain>
#
# Example:
#   ./02-cert-history.sh artofdanube.org
#
# Certificate issuance can help build a timeline of observed TLS certificates.
# It does not establish domain registration, ownership, control or site activity.

set -euo pipefail

DOMAIN="${1:?Usage: $0 <domain>}"

if [[ ! "$DOMAIN" =~ ^[A-Za-z0-9.-]+$ ]]; then
  echo "[!] Supply a hostname only." >&2
  exit 2
fi

echo "[*] Fetching certificate records for ${DOMAIN} from crt.sh..."

curl --fail --silent --show-error --location \
  "https://crt.sh/?q=${DOMAIN}&output=json" |
python3 -c '
import json
import sys

try:
    records = json.load(sys.stdin)
except Exception as exc:
    print(f"[!] Could not parse crt.sh response: {exc}", file=sys.stderr)
    sys.exit(1)

seen = set()
rows = []
for item in records:
    row = (
        item.get("not_before", ""),
        item.get("not_after", ""),
        item.get("common_name", ""),
        item.get("issuer_name", "")
    )
    if row not in seen:
        seen.add(row)
        rows.append(row)

for not_before, not_after, common_name, issuer in sorted(rows):
    print(f"{not_before}  expires={not_after}  name={common_name}  issuer={issuer}")
'

echo
echo "[i] Compare certificate records with independent domain-registration and archive records."
echo "[i] A gap followed by new certificates may be worth investigating, but does not by itself"
echo "    prove that a domain was re-registered, revived or acquired by a particular party."
