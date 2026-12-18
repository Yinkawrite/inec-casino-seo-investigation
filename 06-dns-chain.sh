#!/usr/bin/env bash
# Display DNS CNAME, A and AAAA answers for a hostname.
#
# Usage:
#   ./06-dns-chain.sh <hostname>
#
# Example:
#   ./06-dns-chain.sh track.example.com
#
# DNS answers can vary by resolver, location and time.

set -euo pipefail

HOST="${1:?Usage: $0 <hostname>}"

if [[ ! "$HOST" =~ ^[A-Za-z0-9.-]+$ ]]; then
  echo "[!] Supply a hostname only." >&2
  exit 2
fi

echo "=== CNAME answer: ${HOST} ==="
dig +noall +answer CNAME "$HOST" || true

echo
echo "=== A records: ${HOST} ==="
dig +noall +answer A "$HOST" || true

echo
echo "=== AAAA records: ${HOST} ==="
dig +noall +answer AAAA "$HOST" || true

echo
echo "[i] Record the resolver and collection time when comparing DNS results."
echo "[i] Shared CNAME targets or IP addresses may indicate shared infrastructure,"
echo "    but do not by themselves establish common ownership or control."
