# Codex Advisor

A Codex CLI skill that lets a primary model consult an independent advisor at
crucial technical decisions, with explicit model and reasoning-effort controls.

This repository provides both the complete manual-installation layout and a
skills-only plugin package.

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

## Model inheritance guard

The repository and plugin include a `PreToolUse` guard for advisor spawns. It
blocks an `advisor` call that omits its resolved `model`, which prevents Codex
from silently inheriting the primary session model. It also blocks stale
`model` or `model_reasoning_effort` pins in an applicable `advisor.toml`.

The guard intentionally allows `reasoning_effort` to be omitted when the user
selected only a model; that lets Codex resolve that model's normal effort. It
does not rewrite missing values because it cannot safely distinguish a default
review from a deliberate `mode=diverse` request.

## Project installation

Copy both hidden folders into the root of your project:

```bash
cp -R .agents /path/to/your/project/
cp -R .codex /path/to/your/project/
```

Then open Codex from that project directory. Review and trust the new hook with
`/hooks` when Codex asks.

## Personal installation

```bash
mkdir -p ~/.agents/skills/advisor ~/.codex/agents ~/.codex/hooks

cp .agents/skills/advisor/SKILL.md \
  ~/.agents/skills/advisor/SKILL.md

mkdir -p ~/.agents/skills/advisor/agents
cp .agents/skills/advisor/agents/openai.yaml \
  ~/.agents/skills/advisor/agents/openai.yaml

cp -i .codex/agents/advisor.toml \
  ~/.codex/agents/advisor.toml

cp .codex/hooks/advisor-guard.py ~/.codex/hooks/advisor-guard.py
```

Install the personal hook configuration only if `~/.codex/hooks.json` does not
already exist:

```bash
cp config/personal-hooks.json ~/.codex/hooks.json
```

If it already exists, merge the `PreToolUse` entry from
`config/personal-hooks.json` instead of replacing your existing hooks. Review
and trust the hook with `/hooks`.

Remove any older `model = ...` or `model_reasoning_effort = ...` lines from
the installed `advisor.toml`; those lines take precedence over invocation
selectors.

## Usage

Open Codex CLI and enter `/skills`. Select `advisor`, or invoke it directly:

```text
$advisor Review the current decision.
$advisor mode=review -- Review this architecture.
$advisor mode=diverse model=gpt-5.6-terra effort=high -- Review this security decision.
$advisor model=gpt-5.6-terra -- Review this architecture.
$advisor effort=high -- Review this security decision.
$advisor model=gpt-5.6-sol effort=max -- Review this release plan.
```

Selectors must appear immediately after `$advisor`, before `--`, and must use
exact model and effort values exposed by the current Codex session. Each
selector may appear once. Empty values, unknown selector keys, duplicate
selectors, and missing `--` fail closed; the advisor is not silently replaced
with a different configuration.

`review` is the default mode. It allows the advisor to use the same model and
effort as the primary, but emits a warning whenever the advisor model matches
the primary model. The result is a fresh critical pass, not model-diverse
validation; the output also states whether effort matches.

`diverse` mode requires an explicit advisor model different from the primary
model. It stops if that difference cannot be verified and never silently picks
another model. Use it for security reviews, irreversible changes, major
architecture decisions, or repeated failures.

With no selectors, the skill requests `gpt-5.6-sol` at `max` effort. With only
a model selector, that model is selected and Codex resolves effort
independently. With only an effort selector, the default advisor model is used.

The skill may also activate automatically at crucial decision points.

## Plugin distribution

The skills-only plugin is located at
[`plugin/codex-advisor`](plugin/codex-advisor). It packages the advisor skill
for plugin discovery and installation in Codex-compatible plugin surfaces.

Plugin skills use a namespaced identity: `codex-advisor:advisor`. Use the
plugin-qualified name shown by `/skills` when invoking the plugin version.

The plugin does not install project-scoped custom-agent configuration. For the
complete advisor capability, install the separate agent definition as well:

```bash
mkdir -p ~/.codex/agents
cp -i .codex/agents/advisor.toml ~/.codex/agents/advisor.toml
```

If an older `advisor.toml` contains `model = ...` or
`model_reasoning_effort = ...`, remove those pins so invocation selectors can
take effect. Do not assume that installing the plugin alone creates the
`advisor` custom agent.

The plugin does bundle the model-inheritance guard. Plugin hooks still require
review and trust through `/hooks`.

Choose either the manual distribution or the plugin distribution for normal
use. Installing both can expose duplicate or namespaced copies of the same
skill; keep both only when intentionally testing the two installation paths.

## Security

The custom agent requests a read-only sandbox and instructs the advisor not to
modify files. Effective permissions are controlled by the parent runtime and
managed policy, so read-only is a requested default rather than a guaranteed
boundary.

The guard is an enforcement aid, not a complete security boundary. Hooks can be
disabled or unavailable on older Codex releases, and model availability is still
validated by Codex when the spawn runs.

## Compatibility

Custom-agent model and effort fields are intentionally omitted from
`.codex/agents/advisor.toml`. This allows explicit spawn-time selectors to take
effect. Before spawning, the skill checks applicable project and personal agent
files for older pins and stops if it finds them. Update those files when
upgrading.

## License

MIT. See [LICENSE](LICENSE).
