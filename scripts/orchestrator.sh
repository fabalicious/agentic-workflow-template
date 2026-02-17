#!/bin/bash
# orchestrator.sh — Dispatch loop for agentic task execution.
#
# Picks up tasks from tasks/backlog/, checks dependencies,
# creates worktrees, and spawns Claude Code agents.
#
# Usage: ./scripts/orchestrator.sh [--dry-run]
# Env:   MAX_PARALLEL=2  POLL_INTERVAL=30

set -e

MAX_PARALLEL="${MAX_PARALLEL:-2}"
POLL_INTERVAL="${POLL_INTERVAL:-30}"
DRY_RUN=false

for arg in "$@"; do
  case $arg in
    --dry-run) DRY_RUN=true ;;
  esac
done

# Extract a YAML frontmatter field from a markdown file
extract_field() {
  local file="$1" field="$2"
  sed -n '/^---$/,/^---$/p' "$file" | grep "^${field}:" | sed "s/^${field}:[[:space:]]*//"
}

# Check if all dependencies for a task are in tasks/done/
deps_met() {
  local task="$1"
  local deps
  deps=$(extract_field "$task" "depends_on" | tr -d '[]' | tr ',' '\n' | sed 's/^ *//;s/ *$//')

  for dep in $deps; do
    [ -z "$dep" ] && continue
    if [ ! -f "tasks/done/${dep}.md" ]; then
      return 1
    fi
  done
  return 0
}

echo "=== Agentic Orchestrator ==="
echo "Max parallel agents: $MAX_PARALLEL"
echo "Poll interval: ${POLL_INTERVAL}s"
echo "Dry run: $DRY_RUN"
echo ""

while true; do
  RUNNING=$(jobs -r 2>/dev/null | wc -l | tr -d ' ')

  for task in tasks/backlog/*.md; do
    [ "$task" = "tasks/backlog/*.md" ] && break
    [ "$(basename "$task")" = "_template.md" ] && continue

    task_id=$(extract_field "$task" "id")

    if ! deps_met "$task"; then
      echo "[SKIP] $task_id — dependencies not met"
      continue
    fi

    if [ "$RUNNING" -ge "$MAX_PARALLEL" ]; then
      echo "[WAIT] $task_id — max parallel agents reached ($MAX_PARALLEL)"
      break
    fi

    worktree_name=$(extract_field "$task" "worktree")
    worktree_name="${worktree_name:-$task_id}"

    echo "[START] $task_id -> worktree: $worktree_name"

    if [ "$DRY_RUN" = true ]; then
      echo "  (dry run — would create worktree and spawn agent)"
      continue
    fi

    # Create worktree
    if [ ! -d "worktrees/$worktree_name" ]; then
      git worktree add "worktrees/$worktree_name" -b "$worktree_name" main 2>/dev/null || true
    fi

    # Move task to in-progress
    mv "$task" "tasks/in-progress/$(basename "$task")"
    git add -A && git commit -m "$task_id: move to in-progress" --quiet

    # Spawn agent in background
    task_basename=$(basename "$task")
    (
      claude -p "You are working on task $task_id.
Read tasks/in-progress/$task_basename for the full spec.
Work in worktrees/$worktree_name/. Follow the workflow rules in CLAUDE.md.
When done, move the task file to tasks/review/ and update its status." \
        --directory "worktrees/$worktree_name"

      echo "[DONE] Agent finished: $task_id"
    ) &

    RUNNING=$((RUNNING + 1))
  done

  sleep "$POLL_INTERVAL"
done
