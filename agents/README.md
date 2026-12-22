# Multi-Agent Configuration

Unified configuration and conventions for AI coding assistants (Claude Code, Gemini CLI, etc.).

## Structure

```
~/.config/agents/
├── AGENTS.md                           # Core conventions (READ THIS FIRST)
├── templates/                          # Reusable document templates
│   ├── spec-template.md               # Feature specification template
│   ├── plan-template.md               # Implementation plan template
│   └── adr-template.md                # Architecture decision record template
├── workflows/                          # Standard workflows
│   ├── feature-development.md         # Complete feature development process
│   └── bug-fix-workflow.md            # Systematic bug fixing process
└── platform-specific-configurations/  # Tool-specific configs
    ├── claude/
    │   ├── CLAUDE.md                  # Claude Code configuration
    │   └── settings-additions.json    # Permission suggestions
    └── gemini/
        ├── GEMINI.md                  # Gemini CLI configuration
        └── settings-additions.json    # Permission suggestions
```

## Quick Start

### First Time Setup

Run the setup script:
```bash
~/.config/agents/setup.sh
```

**How it works:**
- Keeps shadow copies in `.generated/` to track changes
- Auto-updates configs when AGENTS.md changes (if you haven't customized)
- Detects conflicts when both you and AGENTS.md changed
- Interactive merge when conflicts occur

Safe to run multiple times (idempotent).

Supported tools: Claude Code, Gemini CLI, OpenClaw, Cursor, Aider, Windsurf

### Using in Projects

Agents will automatically create `.agents/` and subdirectories when writing documentation. If agents aren't creating documentation and you want them to, you can manually create the directory as a hint:

```bash
mkdir .agents
```

That's it! No symlinks, no per-project scripts needed.

## Backlog.md Workflow

Backlog.md is CLI-first. When a project has a Backlog.md backlog, use the
version-pinned command below for **every** Backlog command:

```bash
npx --yes backlog.md@1.57.4 <command>
```

Never use a bare `backlog` command or `npx backlog`; they are not valid
substitutes for the pinned CLI. Use `--plain` for human-readable
non-interactive output and `--json` for scripts or machine-readable output.
Run `npx --yes backlog.md@1.57.4 <command> --help` before using an unfamiliar
operation.

### Initialization

Initialize from the project root (or set `BACKLOG_CWD` for the target
directory). Initialization must be non-interactive:

```bash
npx --yes backlog.md@1.57.4 init "Project Name" --defaults --integration-mode cli --agent-instructions agents
```

Use `--no-git` when the project is not Git-backed. After initialization,
inspect the generated workflow with:

```bash
npx --yes backlog.md@1.57.4 instructions overview
```

### Lifecycle Rules

- Search before creating work: `search`, `task list`, and `task view`.
- Before creating or splitting work, read
  `npx --yes backlog.md@1.57.4 instructions task-creation`.
- Before planning, changing status or assignee, adding notes, or implementing,
  read `npx --yes backlog.md@1.57.4 instructions task-execution`.
- Before checking acceptance criteria, writing a final summary, or marking
  work finished, read
  `npx --yes backlog.md@1.57.4 instructions task-finalization`.
- Keep the task as the plan of record. Update it through `task edit`; never
  edit task, draft, document, decision, or milestone Markdown directly.
- Mark verified work Done (or the configured final status) and leave it on the
  board until cleanup. Archive with `task archive` when it should leave the
  board; delete only after archiving and only when the record should be
  permanently removed.

See the reusable `skills/backlog-workflow/SKILL.md` for the command reference
and end-to-end workflow.

### Goal hierarchy / initiative context

**For a user request describing an end state, sustained behavior, feature area,
or long-term goal across multiple tasks, determine the planning hierarchy
first.** Create or reuse, as applicable:

1. A durable Backlog document for the goal and context.
2. A parent initiative task as the epic-equivalent.
3. A milestone when the goal is time- or release-bound.
4. Decision records for rationale that should persist.

Every specific implementation task must link to its parent with `--parent` and
to its context documents or decisions with `--add-doc` or `--add-ref`. The task
description must state how the subtask advances the parent goal. Before
implementing a subtask, inspect the parent and linked context and decisions;
flag any scope misalignment rather than silently proceeding. Reuse matching
records, and ask before creating duplicates or changing the hierarchy.

## Documentation Hierarchy

Both Claude and Gemini will check for documentation in this order:

1. **Project-specific**: `./.agents/` - Documentation for this specific project
2. **Project conventions**: `./.agents/AGENTS.md` - Project-specific conventions (optional)
3. **Global conventions**: `~/.config/agents/AGENTS.md` - Your personal working style
4. **Templates**: `~/.config/agents/templates/` - Starting points for new documents

## Key Files

### AGENTS.md
Contains all your working conventions, code style, communication preferences, and documentation structure. Both Claude and Gemini read this file to understand how you work.

### Platform-Specific Configurations
- **CLAUDE.md**: Claude Code-specific tool usage (Agent tool, Skills, etc.)
- **GEMINI.md**: Gemini CLI-specific tool usage (skills, extensions, etc.)

These contain ONLY technical instructions for using each tool's features. All style and conventions are in AGENTS.md.

## Templates

### spec-template.md
Use for new feature specifications. Copy to project `.agents/specs/` and fill in.

### plan-template.md
Use for implementation plans. Copy to project `.agents/plans/` and track progress.

### adr-template.md
Use for architecture decision records. Copy to project `.agents/decisions/` and number sequentially (001-, 002-, etc.).

## Workflows

### feature-development.md
Complete workflow from planning through deployment for new features.

### bug-fix-workflow.md
Systematic approach to investigating and fixing bugs.

## Design Philosophy

### Single Source of Truth
- `AGENTS.md` is the canonical source for conventions
- Templates provide starting points, not rigid rules
- Project `.agents/` directories override global settings when needed

### Tool-Agnostic
- Avoid naming conflicts ("agents" vs "skills")
- Core conventions work with any AI coding assistant
- Tool-specific configs only cover technical features

### Zero Project Setup
- Just create `.agents/` directory in project
- No symlinks required
- No per-project scripts

### Minimal and Clean
- Tool configs are brief (reference AGENTS.md for details)
- Templates are comprehensive but not prescriptive
- Workflows provide structure without rigidity

## Maintenance

### Updating Conventions
Edit `AGENTS.md` directly, then run:
```bash
~/.config/agents/setup.sh
```

This will:
- Auto-update tool configs you haven't modified
- Preserve tool configs you have customized
- Prompt for merge if both you and AGENTS.md changed

### Shadow Copy System
The setup script uses `.generated/` to track which configs are auto-generated vs user-customized:

- **Auto-generated configs**: Get automatic updates when AGENTS.md changes
- **User-customized configs**: Preserved (won't be overwritten)
- **Conflicts**: When both changed, script offers interactive merge options

To reset a customized config to auto-generated:
```bash
rm ~/.claude/CLAUDE.md  # or ~/.gemini/GEMINI.md
~/.config/agents/setup.sh
```

### Updating Tool Configs
- **Auto-generated**: Don't edit directly - changes will be lost. Edit AGENTS.md or the template in `platform-specific-configurations/`
- **User-customized**: Edit `~/.claude/CLAUDE.md` or `~/.gemini/GEMINI.md` directly. You own these files.

### Adding Templates
Add new `.md` files to `templates/` directory. Reference them in AGENTS.md or tool configs as needed.

### Adding Workflows
Add new `.md` files to `workflows/` directory. These serve as reference documentation.

## Troubleshooting

### Agent not following conventions
1. Check that tool config references `~/.config/agents/AGENTS.md`
2. Verify AGENTS.md is readable (check permissions)
3. Ask agent directly: "Have you read ~/.config/agents/AGENTS.md?"

### Can't find templates
1. Verify `~/.config/agents/templates/` exists
2. Check file permissions
3. Templates are references, not auto-loaded - you need to copy them to projects

### Project .agents/ not being used
1. Verify `.agents/` directory exists in project root
2. Check that documentation files exist in `.agents/docs/`, `.agents/specs/`, etc.
3. Explicitly reference files in conversations: "Check .agents/specs/feature-name.md"

## Further Customization

### Project-Specific Conventions
Create `.agents/AGENTS.md` in your project with project-specific rules. This supplements (or overrides) global AGENTS.md.

### Custom Templates
Copy templates to your project and modify them. Or create new templates in `~/.config/agents/templates/` for reuse.

### Tool-Specific Overrides
Edit `~/.claude/CLAUDE.md` or `~/.gemini/GEMINI.md` directly for tool-specific customizations.
