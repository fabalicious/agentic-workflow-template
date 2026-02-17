#!/bin/bash
# sync-to-template.sh
#
# Copies workflow files from the current project back to your
# local clone of the template repo so you can commit improvements.
#
# Usage: ./scripts/sync-to-template.sh [/path/to/template-repo]

set -e

TEMPLATE_DIR="${1:-$HOME/repos/agentic-workflow-template}"

if [ ! -d "$TEMPLATE_DIR" ]; then
  echo "Error: Template repo not found at $TEMPLATE_DIR"
  echo "Usage: $0 /path/to/agentic-workflow-template"
  exit 1
fi

FILES=(
  "CLAUDE.md"
  "tasks/_template.md"
  "specs/_template.md"
  "scripts/orchestrator.sh"
  "scripts/sync-to-template.sh"
)

echo "Syncing workflow files to $TEMPLATE_DIR ..."

for file in "${FILES[@]}"; do
  if [ -f "$file" ]; then
    mkdir -p "$TEMPLATE_DIR/$(dirname "$file")"
    cp "$file" "$TEMPLATE_DIR/$file"
    echo "  + $file"
  else
    echo "  - $file (not found, skipping)"
  fi
done

echo ""
echo "Done. Review changes:"
echo "  cd $TEMPLATE_DIR && git diff"
echo ""
echo "Then commit and push:"
echo "  git commit -am 'update workflow: <describe change>' && git push"
