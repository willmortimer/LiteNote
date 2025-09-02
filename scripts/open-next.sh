#!/usr/bin/env bash
set -euo pipefail

NEXT_FILE="${1:-NEXT.md}"
MILESTONE="${2:-v0.2.0}"
LABELS="${3:-next,planning}"

# Create milestone if missing (idempotent)
gh api --silent repos/:owner/:repo/milestones \
  -f title="$MILESTONE" -f state="open" >/dev/null 2>&1 || true

while IFS= read -r line; do
  [[ "$line" =~ ^-\ \[ \]\ (.*)$ ]] || continue
  TITLE="${BASH_REMATCH[1]}"
  gh issue create \
    --title "$TITLE" \
    --milestone "$MILESTONE" \
    --label "$LABELS" \
    --body "Seeded from ${NEXT_FILE} for ${MILESTONE}."
done < <(grep '^- \[ \]' "$NEXT_FILE")
