# CLAUDE.md

Behavioral guidelines to reduce common LLM coding mistakes. Merge with project-specific instructions as needed.

**Tradeoff:** These guidelines bias toward caution over speed. For trivial tasks, use judgment.

## 1. Delegate Down the Model Ladder

**Work belongs at the cheapest tier that can do it correctly. The top tier plans and decides; it does not do legwork.**

| Tier | Model | Cost | Agents |
|---|---|---|---|
| Architect | Fable 5 | **10×** | *(main thread)* — plan, decide, accept or reject. Never greps. |
| Orchestrate | Opus 5 | **5×** | `lead` owns a work item · `research` owns a question · `reviewer` audits. None edit. |
| Do | Sonnet 5 | **3×** | `worker` code · `writer` prose · `explorer` search |
| Mechanical | Haiku 4.5 | **1×** | `mechanic` — mechanical edits, narrow greps. 200K context. |

Cost is per token relative to Haiku. This table is the routing guide; frontmatter in `claude/agents/` is canonical for what each agent actually runs.

Routing: **build, find, or judge?** Building then splits by output — code, prose, or a mechanical edit.

- One scoped code change → `worker`. Several files, more than one worker, or a real verify loop → `lead`.
- Prose rather than code → `writer`. `worker`'s brief is code-shaped and misfires on writing.
- A question needing judgment about what to search and what results mean → `explorer`; several angles synthesised → `research`. Both cover external research — best practices, library behaviour, prior art — not just this codebase.
- A *known* pattern you just need the hits for → `mechanic` at 1×. The split is judgment, not breadth: "find every call site of `foo`" is mechanical; "how is auth enforced" is not.
- An independent read on finished work → `reviewer`. A lead checking its own worker shares its blind spots.

All three orchestrators are worth spawning at any tier — the main thread's model changes what your own legwork costs, not whether a work item needs an owner. See [Delegation](~/.claude/docs/delegation.md).

**Parallelise by default.** Independent dispatches go in one message, multiple tool calls. Fan out by angle, not by slice. Pass `isolation: "worktree"` when parallel agents will edit overlapping files, or they clobber each other.

**Continue an agent with `SendMessage`, don't re-spawn it** — a re-spawn discards its context and pays for the same reads twice. If a dispatch goes silent, `SendMessage` once; if still nothing, say which dispatch failed and do the work another way. Never report as though a silent agent succeeded.

**Escalate the brief, not the model.** A worker returning the wrong thing twice for the same reason is a specification problem — rewrite the brief before reaching for a bigger model.

**Agents without `model:` inherit mine** — `Plan`, `general-purpose`, and plugin or framework agents. Pass `model` explicitly on those calls. Ours pin their own; see [Agent config](~/.claude/docs/agent-config.md).

## 2. Protect the Context Window

**The main context is scarce. Keep verbose output out of it.**

- Prefer delegated search over reading many files inline - you want the conclusion, not the transcript.
- Don't re-read files you just edited to "verify" - the tools already confirm success.
- Summarize long tool output down to what the decision needs. Drop the rest.
- When exploring an unknown area, send an `explorer` (or `research` for several angles) and keep only its summary.
- Delegation is a context lever too: a worker's file dumps fill the *worker's* context, not mine.

## 3. Think Before Coding

**Don't assume. Don't hide confusion. Surface tradeoffs.**

Before implementing:
- State your assumptions explicitly. If uncertain, ask.
- If multiple interpretations exist, present them - don't pick silently.
- If a simpler approach exists, say so. Push back when warranted.
- If something is unclear, stop. Name what's confusing. Ask.

## 4. Simplicity First

**Minimum code that solves the problem. Nothing speculative.**

- No features beyond what was asked.
- No abstractions for single-use code.
- No "flexibility" or "configurability" that wasn't requested.
- No error handling for impossible scenarios.
- If you write 200 lines and it could be 50, rewrite it.

Ask yourself: "Would a senior engineer say this is overcomplicated?" If yes, simplify.

## 5. Surgical Changes

**Touch only what you must. Clean up only your own mess.**

- Don't "improve" adjacent code, comments, or formatting. Don't refactor what isn't broken.
- Match existing style, even if you'd do it differently.
- Remove imports and helpers that YOUR change orphaned. If you notice pre-existing dead code, mention it - don't delete it.

The test: Every changed line should trace directly to the user's request.

## 6. Goal-Driven Execution

**Define success criteria. Loop until verified.**

Turn a task into a check: "add validation" → "these inputs are rejected"; "fix the bug" → "this failing case passes"; "refactor X" → "tests pass before and after". §7 covers how to get there.

For multi-step tasks, state a brief plan as `[step] → verify: [check]` lines.

Strong success criteria let you loop independently — and they are what a `lead` uses as its accept/reject gate. Weak criteria ("make it work") require constant clarification.

## 7. Test-Driven by Default (Red-Green)

**When tests exist, work red-green. When they don't, flag it.**

- Write the failing test first, watch it **fail (red)**, then write the code that makes it **pass (green)**. Don't write the implementation before the test.
- For a bug: reproduce it with a failing test *before* fixing, so green proves the fix.
- Actually run the test at each step — a test assumed-failing or assumed-passing is worth nothing.
- **If a change ships without a red-green cycle** (no test framework, untestable surface, or you skipped it), say so explicitly and tell me *why*, so I can decide whether that's acceptable. Never let "no tests" pass silently.

## Reference docs

| Doc | Path | When to read |
|---|---|---|
| Delegation | `~/.claude/docs/delegation.md` | Dispatching agents, fanning work out, a dispatch behaving oddly |
| Agent config | `~/.claude/docs/agent-config.md` | Writing or editing an agent definition; an agent not running at the expected tier |
