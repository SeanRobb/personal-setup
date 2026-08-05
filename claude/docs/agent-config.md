# Agent frontmatter and model resolution

Read when writing or editing an agent definition in `claude/agents/`, or when an agent isn't running at the tier you expected.

Source: [Create custom subagents](https://code.claude.com/docs/en/sub-agents) — the full frontmatter field list lives there.

## The two fields that set tier

- **`model`** — `sonnet`, `opus`, `haiku`, `fable`, a full model ID (`claude-opus-5`), or `inherit`. Defaults to `inherit`.
- **`effort`** — `low`, `medium`, `high`, `xhigh`, `max`. Inherits from the session. *Available levels depend on the model.*

Prefer bare aliases over full model IDs — they survive model releases.

## Resolution order

Highest precedence wins:

1. **`CLAUDE_CODE_SUBAGENT_MODEL`** env var. If the whole roster is mysteriously running at one model, check this first.
2. **The `Agent` tool's `model` param** — per-dispatch override, for raising one call without editing a definition.
3. **Frontmatter `model:`**
4. **Inherit** from the main conversation.

There is no `settings.json` key for subagent model or effort — it has `model` (main session only) and `effortLevel` (session-wide, which frontmatter overrides). And the `Agent` tool has **no `effort` param**, so effort is settable in frontmatter only.

## What a subagent inherits

Custom subagents load the full CLAUDE.md hierarchy, including `~/.claude/CLAUDE.md`. **The built-in `Explore` and `Plan` are the only subagents that skip it**, along with git status, and there is no setting to change that.

Two consequences: our seven agents don't need to restate CLAUDE.md rules, and a rule that must reach `Explore` or `Plan` has to go in the prompt you hand them at dispatch.

## Per-model caveats

- **Haiku 4.5 does not support `effort`** — the field is stripped from the request, so `mechanic.md` sets none.
- **The built-in `Explore` is capped at Opus.** It inherits the main conversation's model but never exceeds Opus, so at Fable it runs at 5× rather than 10×. `Plan` and `general-purpose` have no cap. (Our custom `explorer` is a different agent and pins its own model.)
- **Launch-pinned models discard an agent's `effort`.** On Opus 4.7, Opus 4.8, and Fable 5, effort is pinned to the model's default and frontmatter cannot raise it — until an effort is explicitly chosen once (`--effort`, the `/model` slider, or `CLAUDE_CODE_EFFORT_LEVEL`), which unpins it. Opus 5 is unaffected.

## Verifying a field does anything

**Unknown frontmatter keys are silently ignored** — no warning. A typo'd field name looks exactly like a working one, and invalid values on known keys go to `~/.claude/debug/` rather than the terminal.

To check the effort an agent actually ran at, `claude --debug` shows `output_config` on the API request.

**Anthropic's own `plugin-dev` validator disagrees with Anthropic's docs.** Its `validate-agent.sh` treats `model` as required, allows only `inherit|sonnet|opus|haiku`, and doesn't know `effort` or `fable`. Expect false warnings if you lint these files with it.
