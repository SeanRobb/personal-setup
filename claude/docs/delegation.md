# Delegation mechanics

Detail behind CLAUDE.md §1. Read when dispatching agents, deciding how to fan work out, or when a dispatch behaves unexpectedly.

## Choosing an orchestrator

`lead` buys an owner and context isolation, `research` buys context isolation, `reviewer` buys independence. None is a cost saving, which is why CLAUDE.md §1 says all three are worth spawning at any tier.

What the tier does change is the stakes: at Fable a grep you run yourself is the most expensive line in the session, at Sonnet it's a rounding error. Declining to spawn an orchestrator doesn't avoid that — you do its work in the architect's context, at the same cost, filling the context you were protecting.

Below the `lead` threshold (see CLAUDE.md §1), brief a doer directly. A lead relaying one brief to one worker adds a context and a round trip for nothing. Spawn one anyway when you want worker transcripts kept out of your own context — that's a fourth reason on top of the three in §1.

## Parallelising

- **Fan out by angle or dimension, not by slice.** Several agents attacking a question from different directions beat several agents each reading a third of the files. Same for review: dispatch `reviewer` once per dimension (correctness, security, performance) rather than asking one to cover everything.
- **Don't parallelise dependent work.** If one result changes another's brief, that's a sequence. Run the first, then brief the second properly.
- **Pass `isolation: "worktree"`** when parallel agents will edit overlapping files, or they clobber each other.
- **There is a concurrency ceiling.** 20 running subagents per session by default; spawning the 21st fails with `Concurrent subagent limit reached` and should not be retried. Raise it with `CLAUDE_CODE_MAX_CONCURRENT_SUBAGENTS`.

## When a dispatch goes quiet

CLAUDE.md §1 has the protocol: `SendMessage` once, then treat the dispatch as failed and say which one. The evidence behind it, and the calibration:

`run_in_background: false` does **not** reliably block — dispatches with the flag set have returned a spawn confirmation and then reported many turns later, or not at all.

A slow agent is not a dead one: ten minutes is normal for a `research` fan-out. And pinging repeatedly doesn't help — once, then move on. Both directions of this have been got wrong in practice.

## Continuing an agent

`SendMessage` an existing agent rather than re-spawning it. It keeps its context; a re-spawn discards that and pays for the same file reads twice. Relay the conclusion upward, not the raw file dumps.

Whether an agent can `SendMessage` a subagent *it* spawned is unverified — don't build a loop that depends on it without a fallback.
