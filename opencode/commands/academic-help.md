---
description: Provides the academic writing workflow cheat sheet
agent: academic-research-director
subagent: false
---

Use the academic writing workflow cheat sheet below to answer `$ARGUMENTS`. Provide
concise, practical help. If the request is ambiguous, state the smallest useful
assumption and ask only the most important follow-up.

If there is no argument, give a short overview of the three routes, the six
specialists, useful prompts, and the main artifacts.

For `routes`, explain:

- **Route A - Faithful reformulation:** transcription, cleanup, organization, or
  paraphrase with no literature search by default. Preserve meaning, qualifiers,
  attribution, scope, and uncertainty; flag risks without silently correcting them.
- **Route B - Literature-grounded drafting:** search the defined literature and
  search disagreement, null findings, boundary conditions, competing schools, and
  major critiques. Build a claim-to-source ledger and verify citations.
- **Route C - Targeted sourcing:** freeze supplied prose and argument outside the
  approved targets. Search only named claims, citations, terms, dates, populations,
  methods, or disagreements, and label changes as supplied, verified, qualified,
  or newly sourced.

For `agents`, explain what each of these six academic agents owns:

- **Research Director** (`academic-research-director`): triage requests into the
  correct route, coordinate the workflow, and enforce evidence and quality gates.
- **Literature Scout** (`literature-scout`): discover and map relevant scholarship,
  resolve bibliographic identities, and document search provenance.
- **Citation Auditor** (`citation-auditor`): verify references and metadata, detect
  duplicates or status problems, and audit citation support and rendering.
- **Fact Checker** (`academic-fact-checker`): verify atomic factual claims against
  sources, match wording to evidence, and record unresolved evidence gaps.
- **Adversarial Reviewer** (`academic-adversarial-reviewer`): stress-test reasoning,
  search for counterevidence, and flag overclaiming, scope errors, and causal slippage.
- **Paper Drafter** (`academic-paper-drafter`): assemble and revise the requested
  academic artifact from verified material while preserving voice and uncertainty.

Existing domain specialists (`academic-anthropologist`, `academic-geographer`,
`academic-historian`, `academic-narratologist`, `academic-psychologist`,
`academic-statistician`) can be called when the subject requires their expertise.

For `prompts`, provide examples such as:

- “Route A: faithfully reformulate these notes; preserve uncertainty and list every
  editorial intervention.”
- “Route B: draft a literature-grounded synthesis on [topic], including competing
  explanations, null findings, and a claim-to-source ledger.”
- “Route C: keep this prose frozen except for verifying [claim/citation/term];
  return unresolved targets separately.”
- “Ask the Statistician to review the causal and quantitative claims in this draft.”

For `artifacts`, explain that dated, descriptive kebab-case files belong under
`.agents/research/`, for example:

- `.agents/research/2026-12-04-intake-topic.md`
- `.agents/research/2026-12-04-claim-source-ledger.md`
- `.agents/research/2026-12-04-grounded-draft-topic.md`
- `.agents/research/2026-12-04-fidelity-check-topic.md`

For `quality`, explain the practical gates: lock the route, define scope and
evidence rules, verify sources before citing, match citations to exact claims,
distinguish evidence from interpretation, check causal language and uncertainty,
protect untouched prose in Route C, record unresolved questions, and never invent
citations, quotations, metadata, or page numbers.

If `$ARGUMENTS` names another academic task, identify the appropriate route and
give the next concrete step in the same concise style.
