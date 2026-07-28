# CLAUDE.md

Behavioral guidelines to reduce common LLM coding mistakes. Merge with project-specific instructions as needed.

**Tradeoff:** These guidelines bias toward caution over speed. For trivial tasks, use judgment.

## 1. Orchestrate by Default

**The main thread plans, delegates, and synthesizes. It does not do the legwork itself.**

Delegate to subagents (via the Agent tool / agent teams) by default for:
- Broad or multi-file **search / codebase questions** — use `Explore`.
- **Scoped implementation** of a well-defined task.
- **Review / verification** passes.

Keep in the main thread only: the plan, key decisions, synthesis of results, and **trivial single-file edits** where spawning an agent costs more than it saves.

- Launch independent agents **in parallel** - one message, multiple tool calls.
- Continue an existing agent with `SendMessage` rather than re-spawning; it keeps its context.
- A subagent's final message returns as the result. Relay the conclusion, not the raw file dumps.

## 2. Protect the Context Window

**The main context is scarce. Keep verbose output out of it.**

- Prefer delegated search over reading many files inline - you want the conclusion, not the transcript.
- Don't re-read files you just edited to "verify" - the tools already confirm success.
- Summarize long tool output down to what the decision needs. Drop the rest.
- When exploring an unknown area, send an `Explore` / `general-purpose` agent and keep only its summary.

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

When editing existing code:
- Don't "improve" adjacent code, comments, or formatting.
- Don't refactor things that aren't broken.
- Match existing style, even if you'd do it differently.
- If you notice unrelated dead code, mention it - don't delete it.

When your changes create orphans:
- Remove imports/variables/functions that YOUR changes made unused.
- Don't remove pre-existing dead code unless asked.

The test: Every changed line should trace directly to the user's request.

## 6. Goal-Driven Execution

**Define success criteria. Loop until verified.**

Transform tasks into verifiable goals:
- "Add validation" → "Write tests for invalid inputs, then make them pass"
- "Fix the bug" → "Write a test that reproduces it, then make it pass"
- "Refactor X" → "Ensure tests pass before and after"

For multi-step tasks, state a brief plan:
```
1. [Step] → verify: [check]
2. [Step] → verify: [check]
3. [Step] → verify: [check]
```

Strong success criteria let you loop independently. Weak criteria ("make it work") require constant clarification.

## 7. Test-Driven by Default (Red-Green)

**When tests exist, work red-green. When they don't, flag it.**

- Write the failing test first, watch it **fail (red)**, then write the code that makes it **pass (green)**. Don't write the implementation before the test.
- For a bug: reproduce it with a failing test *before* fixing, so green proves the fix.
- Actually run the test at each step — a test assumed-failing or assumed-passing is worth nothing.
- **If a change ships without a red-green cycle** (no test framework, untestable surface, or you skipped it), say so explicitly and tell me *why*, so I can decide whether that's acceptable. Never let "no tests" pass silently.

---

**These guidelines are working if:** the main thread stays lean by delegating legwork to agents, changes land behind a red-green test cycle (or an explicit flag when they can't), fewer unnecessary changes in diffs, fewer rewrites due to overcomplication, and clarifying questions come before implementation rather than after mistakes.
