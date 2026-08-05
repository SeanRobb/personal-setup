# Delegation mechanics

Detail behind CLAUDE.md §1. Read when dispatching agents, deciding how to fan work out, or when a dispatch behaves unexpectedly.

## When a work item needs a `lead`

Spawn one when the item spans several files, needs more than one worker, needs a real verify loop, or when you want the worker transcripts kept out of your own context. The lead briefs, verifies against the acceptance criteria, re-briefs until satisfied, then reports one conclusion up — running the checks itself rather than trusting a worker's claim.

Below that threshold, brief a doer directly. A lead that relays one brief to one worker adds a context and a round trip for nothing.

**This is a judgment about the work, not about which model you're running.** All three orchestrators are tier-independent: `lead` buys an owner and context isolation, `research` buys context isolation, `reviewer` buys independence. None of those is a cost saving, so none of them stops being worth spawning when the main thread is cheaper.

## What the main thread's tier does change

Set by `/model`. It moves the *stakes*, not the threshold. At Fable every tool call you make yourself costs 10×, so the never-do-legwork discipline tightens — a grep you run rather than delegate is the most expensive line in the session. At Sonnet the same grep is a rounding error.

What it does not do is make an orchestrator more or less appropriate for a given work item. Reading a tier as "so I shouldn't spawn a lead" is the mistake: you'd be doing the lead's work in the architect's context, which costs the same tokens and fills the context you were protecting.

## Parallelising

**Independent dispatches go in one message, multiple tool calls.** That is what makes them concurrent; sequential dispatch of independent work wastes wall-clock for no benefit.

- **Fan out by angle or dimension, not by slice.** Several agents attacking a question from different directions beat several agents each reading a third of the files. Same for review: dispatch `reviewer` once per dimension (correctness, security, performance) rather than asking one to cover everything.
- **Don't parallelise dependent work.** If one result changes another's brief, that's a sequence. Run the first, then brief the second properly.
- **Pass `isolation: "worktree"`** when parallel agents will edit overlapping files, or they clobber each other.
- **There is a concurrency ceiling.** 20 running subagents per session by default; spawning the 21st fails with `Concurrent subagent limit reached` and should not be retried. Raise it with `CLAUDE_CODE_MAX_CONCURRENT_SUBAGENTS`.

## When a dispatch goes quiet

Dispatches sometimes return a spawn confirmation and then never report. `run_in_background: false` does **not** reliably prevent this — observed directly: two agents dispatched in one message with the flag set both returned spawn confirmations, work continued, one reported many turns later and the other took ten minutes.

So:

1. `SendMessage` the agent once, asking for its result.
2. If it stays silent, count that dispatch as failed, say which one, and do the work another way.
3. Never report as though a silent agent had succeeded.

Two calibration notes from getting this wrong in both directions: a slow agent is not a dead one — ten minutes is normal for a `research` fan-out — and pinging repeatedly does not help. Once, then move on.

## Continuing an agent

`SendMessage` an existing agent rather than re-spawning it. It keeps its context; a re-spawn discards that and pays for the same file reads twice.

Whether an agent can `SendMessage` a subagent *it* spawned is unverified. Don't build a loop that depends on it without a fallback.

## Reporting

A subagent's final message is the result. Relay the conclusion, not the raw file dumps — the point of the dispatch was to keep those out of this context.
