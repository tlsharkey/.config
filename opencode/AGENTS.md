<!-- context7 -->

Use Context7 MCP to fetch current documentation whenever the user asks about a library, framework, SDK, API, CLI tool, or cloud service — even well-known ones like React, Next.js, Prisma, Express, Tailwind, Django, or Spring Boot. This includes API syntax, configuration, version migration, library-specific debugging, setup instructions, and CLI tool usage. Use even when you think you know the answer — your training data may not reflect recent changes. Prefer this over web search for library docs.

Do not use for: refactoring, writing scripts from scratch, debugging business logic, code review, or general programming concepts.

## Steps

1. Always start with `resolve-library-id` using the library name and the user's question, unless the user provides an exact library ID in `/org/project` format
2. Pick the best match (ID format: `/org/project`) by: exact name match, description relevance, code snippet count, source reputation (High/Medium preferred), and benchmark score (higher is better). If results don't look right, try alternate names or queries (e.g., "next.js" not "nextjs", or rephrase the question). Use version-specific IDs when the user mentions a version
3. `query-docs` with the selected library ID and the user's full question (not single words), scoped to a single concept. If the question spans multiple distinct concepts (e.g. routing and auth and caching), make a separate `query-docs` call per concept with the same library ID, unless the question is about how the concepts interact — combined queries dilute ranking and return shallow results for each topic
4. Answer using the fetched docs
 <!-- context7 -->

## Local CLI Tools

Available here (macOS + Homebrew): `jq`, `yq` (mikefarah v4), `rg`, `fd`, `bat`, `tree`, `glow`, `tldr`, `sqlite3`, `plutil`, `defaults`, `gh`, `lazygit`, `git-lfs`, `ncdu`, `btop`, `ffmpeg`, `magick`, `sips`, `cwebp`, `pdftotext`, `tesseract`, `unar`, `docker`/`orbctl`, `kubectl`, `helm`, `k9s`, `stern`, `aws`, `az`, `tailscale`, `uv`/`uvx`/`pipx`/`pyenv`, `node`/`npm`/`pnpm`, `go`, `cargo`, `dotnet`, `swift`/`xcodebuild`/`xcrun`, `mdfind`, `pbcopy`/`pbpaste`, `open`, `osascript`, `timeout`, `safe-cat` instead of `cat` for environment variables. Prefer these over hand-rolled equivalents.

## Install Hygiene

Never pollute the global namespace — use project-local virtualenvs (`uv venv` → `.venv/`), `uvx` / `pnpm dlx` for one-off tools, `uv tool install` / `pipx` for CLIs, and local dev deps (`pnpm add -D`) instead of global installs. Ask before `brew install` or any `-g` install.

## Backlog.md

When a project uses Backlog.md, use `npx --yes backlog.md@1.57.4` for every
Backlog command. Never use bare `backlog` or `npx backlog`; initialize
non-interactively and make task changes through the CLI, not by editing
Backlog Markdown files directly. See `~/.config/agents/skills/backlog-workflow/SKILL.md`
for the workflow.
