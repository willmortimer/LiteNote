#!/bin/zsh
set -euo pipefail

NEXT_FILE="${1:-NEXT.md}"
MILESTONE="${2:-v0.2.0}"
LABELS="${3:-next,planning}"

# Create milestone if missing (idempotent)
gh api --silent repos/:owner/:repo/milestones \
  -f title="$MILESTONE" -f state="open" >/dev/null 2>&1 || true

# Ensure labels exist (create missing)
typeset -A label_colors
label_colors=(
  next      0366d6   # blue
  planning  6f42c1   # purple
  docs      0e8a16   # green
  ui        fbca04   # yellow
)

label_list=(${=${LABELS//,/ }})  # split on commas
for l in $label_list; do
  if ! gh label view "$l" >/dev/null 2>&1; then
    color="${label_colors[$l]:-ededed}"
    gh label create "$l" --color "$color" --description "auto-created by open-next.sh" >/dev/null
  fi
done

# Build repeated --label args
label_args=()
for l in $label_list; do
  label_args+=("--label" "$l")
done

# Extract unchecked items: "- [ ] Title" -> "Title"
while IFS= read -r TITLE; do
  [[ -z "$TITLE" ]] && continue
  gh issue create \
    --title "$TITLE" \
    --milestone "$MILESTONE" \
    "${label_args[@]}" \
    --body "Seeded from ${NEXT_FILE} for ${MILESTONE}."
done < <(sed -n 's/^- \[ \] \(.*\)$/\1/p' "$NEXT_FILE")
