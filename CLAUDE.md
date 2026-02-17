# Project Workflow Rules

## Task Lifecycle

Tasks live in `tasks/` as markdown files. Their location defines their status:

```
tasks/backlog/       → Queued, not yet started
tasks/in-progress/   → Actively being worked on
tasks/review/        → Implementation done, needs review
tasks/done/          → Reviewed, tested, merged
tasks/blocked/       → Cannot proceed, see notes in file
```

## Agent Workflow

When working on a task from `tasks/in-progress/`:

1. Read the full task spec before writing any code.
2. Work exclusively in your assigned worktree.
3. Implement in small, logical commits.
4. After each meaningful change, run tests.
5. If tests fail, fix before moving on.
6. When implementation is complete, run the full test suite.
7. Update the task frontmatter: `status: review`.
8. Move the task file to `tasks/review/`.
9. Commit the task file move separately from code changes.
10. Never merge to main — the orchestrator handles that.

## Commit Conventions

- Prefix commits with the task ID: `TASK-042: add auth middleware`
- Keep commits atomic — one logical change per commit.
- Separate code commits from task-status commits.

## When You're Stuck

- If blocked after 3 attempts on the same issue, move the task to `tasks/blocked/`.
- Add a `## Blocked` section to the task file explaining what went wrong.
- Do not silently skip acceptance criteria.

## Code Quality

- Write tests for new functionality.
- Follow existing patterns and conventions in the codebase.
- Do not introduce new dependencies without noting it in the task file.

## File References

- Task template: `tasks/_template.md`
- Spec template: `specs/_template.md`
- Orchestrator: `scripts/orchestrator.sh`
