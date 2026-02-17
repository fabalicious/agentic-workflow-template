# Agentic Workflow Template

A reusable scaffold for running automated coding workflows with Claude Code. Provides a file-based Kanban system, an orchestrator for parallel agent execution, and conventions that keep everything predictable.

## Quick Start: New Project

### Option A: GitHub Template

If this repo is set up as a GitHub template:

1. Click **"Use this template"** on GitHub to create your new repo.
2. Clone it locally.
3. Start working — the workflow structure is ready.

### Option B: From an Existing Project

Clone the template and copy what you need:

```bash
git clone git@github.com:<your-org>/agentic-workflow-template.git /tmp/template
cp -r /tmp/template/{CLAUDE.md,tasks,specs,scripts,.claude,.gitignore} ./
rm -rf /tmp/template
```

## How It Works

### File-Based Kanban

Tasks are markdown files. Their directory is their status:

```
tasks/
├── backlog/        → Queued
├── in-progress/    → An agent is working on it
├── review/         → Done, needs human/automated review
├── done/           → Shipped
└── blocked/        → Stuck, needs attention
```

Create a new task by copying the template:

```bash
cp tasks/_template.md tasks/backlog/TASK-001.md
# Edit the file with your task details
```

### Writing Specs

Larger features start as a spec in `specs/`:

```bash
cp specs/_template.md specs/my-feature.md
# Write the design, then ask Claude Code:
# "Break specs/my-feature.md into tasks in tasks/backlog/"
```

### Running the Orchestrator

The orchestrator picks up tasks from `backlog/`, creates git worktrees, and spawns Claude Code agents:

```bash
# Preview what would happen
./scripts/orchestrator.sh --dry-run

# Run with up to 3 parallel agents
MAX_PARALLEL=3 ./scripts/orchestrator.sh
```

Each agent:
1. Reads its task spec.
2. Follows the rules in `CLAUDE.md`.
3. Implements, tests, and commits.
4. Moves the task to `review/` when done.

### Agent Behavior

All agents follow the rules defined in `CLAUDE.md`. Edit that file to change how agents work — commit conventions, testing requirements, what to do when stuck, etc.

## Improving the Workflow

When you improve `CLAUDE.md`, task templates, or the orchestrator in a project, sync the changes back to this template repo:

```bash
# From your project directory:
./scripts/sync-to-template.sh /path/to/agentic-workflow-template

# Then in the template repo:
cd /path/to/agentic-workflow-template
git diff                    # review changes
git commit -am "improve: better failure handling"
git push
git tag v1.2               # tag if it's a meaningful milestone
```

This keeps the template as the canonical source while letting you iterate in real projects.

## Pulling Template Updates Into an Existing Project

When the template has improvements you want in an existing project, copy them manually:

```bash
cd /path/to/agentic-workflow-template && git pull
cp CLAUDE.md /path/to/your-project/CLAUDE.md
cp scripts/orchestrator.sh /path/to/your-project/scripts/orchestrator.sh

cd /path/to/your-project
git diff                    # review what changed
git commit -am "update workflow from template v1.2"
```

There is no automatic sync — this is intentional. You want to review changes before they affect a live project.

## Structure

```
├── CLAUDE.md                 # Workflow rules (agents read this)
├── .claude/
│   └── settings.json         # Claude Code permissions
├── tasks/
│   ├── _template.md          # Task card template
│   ├── backlog/              # Tasks waiting to be picked up
│   ├── in-progress/          # Tasks being worked on
│   ├── review/               # Tasks awaiting review
│   ├── done/                 # Completed tasks
│   └── blocked/              # Stuck tasks
├── specs/
│   └── _template.md          # Feature spec template
├── scripts/
│   ├── orchestrator.sh       # Agent dispatch loop
│   └── sync-to-template.sh   # Sync improvements back to template
└── .gitignore
```

## Tips

- **Start manually.** Before using the orchestrator, try running single agents on single tasks to build confidence.
- **Review CLAUDE.md often.** It is the single most impactful file. When agents misbehave, the fix is almost always a clearer instruction there.
- **Tag your template versions.** Makes it easy to track which workflow version a project is using.
- **Keep tasks small.** Agents work best with well-scoped tasks that take minutes, not hours.
