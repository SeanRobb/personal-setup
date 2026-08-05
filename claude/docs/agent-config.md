# Agent frontmatter and model resolution

Read when writing or editing an agent definition in `claude/agents/`, or when an agent isn't running at the tier you expected.

Source: [Create custom subagents](https://code.claude.com/docs/en/sub-agents).

## The two fields that set tier

| Field | Values | Default |
|---|---|---|
| `model` | `sonnet`, `opus`, `haiku`, `fable`, a full model ID (`claude-opus-5`), or `inherit` | `inherit` |
| `effort` | `low`, `medium`, `high`, `xhigh`, `max` — *available levels depend on the model* | inherits from session |

Both are officially documented. Prefer the bare aliases over full model IDs — they survive model releases, and that's what community agent collections settle on.

## Resolution order

Highest precedence wins:

1. **`CLAUDE_CODE_SUBAGENT_MODEL`** env var — overrides everything below. If the whole roster is mysteriously running at one model, check this first.
2. **The `Agent` tool's `model` param** — per-dispatch override, useful for raising one call without editing a definition.
3. **Frontmatter `model:`**
4. **Inherit** from the main conversation.

There is no `settings.json` key for subagent model or effort. `settings.json` has `model` (main session only) and `effortLevel` (session-wide, which frontmatter can override). Per-agent frontmatter is the documented mechanism for per-role differentiation.

**The `Agent` tool has no `effort` param.** Effort is settable in frontmatter only — which is why these agents are definition files rather than a call-site convention.

## Per-model caveats

- **Haiku 4.5 does not support `effort`.** The field is stripped from the request. That's why `mechanic.md` sets no `effort` — `low` would be inert, and `low` is what Haiku does anyway.
- **`Explore` is capped at Opus.** It inherits the main conversation's model but never exceeds Opus, so at Fable it runs at 5× rather than 10×. `Plan` and `general-purpose` have no such cap and inherit fully.
- **Launch-pinned models discard an agent's `effort`.** On Opus 4.7, Opus 4.8, and Fable 5, effort is pinned to the model's default and frontmatter cannot raise it — until an effort is explicitly chosen once (`--effort`, the `/model` slider, or `CLAUDE_CODE_EFFORT_LEVEL`), which unpins it. Opus 5 is not affected.
- **Integer effort values validate but are not forwarded.** Use the named levels.

## Failure modes to know about

**Unknown frontmatter keys are silently ignored** — no warning printed. A typo'd field name looks exactly like a working one. Invalid *values* on known keys go to `~/.claude/debug/`, not the terminal. So verify a field is doing something rather than assuming.

To check the effort an agent actually ran at: `claude --debug` shows `output_config` on the API request, and a `PreToolUse` hook logging `.agent_type` and `.effort.level` prints the resolved level per dispatch.

**Anthropic's own `plugin-dev` validator disagrees with Anthropic's docs.** Its `validate-agent.sh` treats `model` as required, allows only `inherit|sonnet|opus|haiku`, and doesn't know `effort` or `fable`. Expect false warnings if you lint these files with it.

## Fields we don't use

Documented and available, currently unused: `disallowedTools`, `maxTurns`, `permissionMode`, `memory`, `skills`, `mcpServers`, `hooks`, `background`, `color`. `isolation` is used per-dispatch via the `Agent` tool rather than in frontmatter.
