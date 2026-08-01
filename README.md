# Codex Advisor

A Codex CLI skill that lets a primary model consult an independent advisor at
crucial technical decisions, with explicit model and reasoning-effort controls.

The advisor evaluates:

- What is being done correctly
- What is wrong or unverified
- What should be done instead
- Risks and trade-offs
- Whether to proceed, revise, or stop

The primary agent publishes the evaluation, applies the advice, and continues.

## Requirements

- A current Codex CLI release with subagent support
- A model available to the current `spawn_agent` tool
- Support for the selected reasoning effort

The default policy requests `gpt-5.6-sol` with `max` effort. If those values
are unavailable, select compatible values explicitly at invocation.

## Project installation

Copy both hidden folders into the root of your project:

```bash
cp -R .agents /path/to/your/project/
cp -R .codex /path/to/your/project/
```

Then open Codex from that project directory.

## Personal installation

```bash
mkdir -p ~/.agents/skills/advisor ~/.codex/agents

cp .agents/skills/advisor/SKILL.md \
  ~/.agents/skills/advisor/SKILL.md

mkdir -p ~/.agents/skills/advisor/agents
cp .agents/skills/advisor/agents/openai.yaml \
  ~/.agents/skills/advisor/agents/openai.yaml

cp .codex/agents/advisor.toml \
  ~/.codex/agents/advisor.toml
```

Remove any older `model = ...` or `model_reasoning_effort = ...` lines from
the installed `advisor.toml`; those lines take precedence over invocation
selectors.

## Usage

Open Codex CLI and enter `/skills`. Select `advisor`, or invoke it directly:

```text
$advisor Review the current decision.
$advisor model=gpt-5.6-terra -- Review this architecture.
$advisor effort=high -- Review this security decision.
$advisor model=gpt-5.6-sol effort=max -- Review this release plan.
```

Selectors must appear immediately after `$advisor`, before `--`, and must use
exact model and effort values exposed by the current Codex session. Each
selector may appear once. Empty values, unknown selector keys, duplicate
selectors, and missing `--` fail closed; the advisor is not silently replaced
with a different configuration.

With no selectors, the skill requests `gpt-5.6-sol` at `max` effort. With only
a model selector, that model is selected and Codex resolves effort
independently. With only an effort selector, the default advisor model is used.

The skill may also activate automatically at crucial decision points.

## Security

The custom agent requests a read-only sandbox and instructs the advisor not to
modify files. Effective permissions are controlled by the parent runtime and
managed policy, so read-only is a requested default rather than a guaranteed
boundary.

## Compatibility

Custom-agent model and effort fields are intentionally omitted from
`.codex/agents/advisor.toml`. This allows explicit spawn-time selectors to take
effect. Before spawning, the skill checks applicable project and personal agent
files for older pins and stops if it finds them. Update those files when
upgrading.

## License

MIT. See [LICENSE](LICENSE).
