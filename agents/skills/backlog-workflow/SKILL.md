# Backlog.md Workflow

Use this skill when a project contains a Backlog.md backlog or when work needs
durable planning, handoff, or progress tracking.

## Required command form

This skill targets Backlog.md CLI **v1.57.4**. Every command must use the
version-pinned form:

```bash
npx --yes backlog.md@1.57.4 <command>
```

Do not use `backlog`, `npx backlog`, or an unpinned package. Use `--plain` for
non-interactive text and `--json` for programmatic reads. Check unfamiliar
operations with:

```bash
npx --yes backlog.md@1.57.4 <command> --help
```

## Initialize non-interactively

Run from the project root, or set `BACKLOG_CWD` to the project directory:

```bash
npx --yes backlog.md@1.57.4 init "Project Name" \
  --defaults \
  --integration-mode cli \
  --agent-instructions agents
```

Use `--no-git` for a project without Git. `--defaults` is required so init
does not prompt. Afterward, read the installed guidance:

```bash
npx --yes backlog.md@1.57.4 instructions overview
```

## Core workflow

1. **Find existing work.** Search before creating a task:
   ```bash
   npx --yes backlog.md@1.57.4 search "query" --plain
   npx --yes backlog.md@1.57.4 task list --plain
   npx --yes backlog.md@1.57.4 task view TASK-123 --plain
   ```
2. **Create durable work.** Read the creation guide, then create an atomic
   task with context and testable acceptance criteria:
   ```bash
   npx --yes backlog.md@1.57.4 instructions task-creation
   npx --yes backlog.md@1.57.4 task create "Add project search" \
     -d "Finding work requires several separate searches." \
     --ac "Search returns matching tasks, documents, and decisions"
   ```
   Use drafts for uncertain work; promote a draft with
   `npx --yes backlog.md@1.57.4 draft promote TASK-123` when it is ready.
3. **Plan before implementation.** Read the execution guide, view the task,
   set its active status and assignee, research the repository, and record the
   plan:
   ```bash
   npx --yes backlog.md@1.57.4 instructions task-execution
   npx --yes backlog.md@1.57.4 task edit TASK-123 -s "In Progress" -a @your-name
   npx --yes backlog.md@1.57.4 task edit TASK-123 --plan "1. Implement; 2. Test"
   ```
4. **Record progress through the CLI.**
   ```bash
   npx --yes backlog.md@1.57.4 task edit TASK-123 \
     --append-notes "Implemented the parser and added tests."
   ```
   Update the plan with `--plan` or `--append-plan`; use `--comment` for review
   discussion. Never edit task, draft, document, decision, or milestone
   Markdown files directly.
5. **Finalize with evidence.** Read the finalization guide, verify each
   acceptance criterion and relevant check, record a final summary, then mark
   the task Done (or the configured final status):
   ```bash
   npx --yes backlog.md@1.57.4 instructions task-finalization
   npx --yes backlog.md@1.57.4 task edit TASK-123 --final-summary "Implemented and verified with tests."
   npx --yes backlog.md@1.57.4 task edit TASK-123 -s "Done"
   ```

## Goal hierarchy / initiative context

**When a user asks for an end state, sustained behavior, feature area, or
long-term goal that spans multiple tasks, establish the goal hierarchy before
creating implementation work.** Determine whether to create or reuse:

1. A durable Backlog document for the goal and its context.
2. A parent initiative task as the epic-equivalent.
3. A milestone when the goal is time- or release-bound.
4. Decision records for rationale that must remain durable.

Specific implementation tasks must link to the parent with `--parent` and link
to relevant context documents or decisions with `--add-doc` or `--add-ref`.
Their descriptions must explain how the subtask advances the parent goal.
Before implementing a subtask, inspect the parent and all linked context and
decisions; flag scope misalignment instead of silently proceeding. Reuse
existing records when they represent the same goal, and ask before creating
duplicates or changing the hierarchy.

## Lifecycle and maintenance

- Leave completed tasks on the board until periodic cleanup.
- Archive canceled, duplicate, invalid, or completed work with
  `npx --yes backlog.md@1.57.4 task archive TASK-123`; archived tasks retain
  their IDs, links, and history and are read-only.
- Restore before editing an archived task:
  `npx --yes backlog.md@1.57.4 task restore TASK-123`.
- Permanently delete only after archiving:
  `npx --yes backlog.md@1.57.4 task delete TASK-123`.
  Deletion releases the ID only when no branch or worktree still holds it and
  removes references other tasks or drafts hold to it.
- Run diagnostics with
  `npx --yes backlog.md@1.57.4 doctor`; use
  `npx --yes backlog.md@1.57.4 doctor --fix --yes` only when the reported
  repair is understood.
- Use `npx --yes backlog.md@1.57.4 doc ...` and
  `npx --yes backlog.md@1.57.4 decision ...` for document and decision
  lifecycle changes. Use `npx --yes backlog.md@1.57.4 config list` to inspect
  configuration.

If work changes scope, stop and ask whether to update the current task or
create follow-up work. Do not silently expand the task.
