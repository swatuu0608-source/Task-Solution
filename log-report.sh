#!/usr/bin/env bash
set -euo pipefail

file="${1:-}"
limit="${2:-10}"

if [[ ! -r "$file" ]]; then
  echo "Usage: $0 <access-log> [max-5xx]" >&2
  exit 2
fi
if [[ ! "$limit" =~ ^[0-9]+$ ]]; then
  echo "max-5xx must be a number" >&2
  exit 2
fi

total=$(awk 'END {print NR}' "$file")
errors=$(awk '$9 ~ /^5[0-9][0-9]$/ {n++} END {print n+0}' "$file")

echo "Total requests: $total"
echo "5xx errors: $errors"
echo "Top 3 IPs:"
awk '{n[$1]++} END {for (ip in n) print n[ip], ip}' "$file" | sort -rn | awk 'NR<=3'

if (( errors > limit )); then
  echo "ALERT: 5xx errors above $limit"
  exit 1
fi
