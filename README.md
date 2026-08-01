# Codex Advisor

A Codex CLI skill that lets a smaller primary model consult a stronger,
read-only model at crucial technical decisions.

The advisor evaluates:

- What is being done correctly
- What is wrong or unverified
- What should be done instead
- Risks and trade-offs
- Whether to proceed, revise, or stop

The primary agent publishes the evaluation, applies the advice, and continues.

## Requirements

- A current Codex CLI release with subagent support
- Access to `gpt-5.6-sol`
- Support for `max` reasoning effort

If `gpt-5.6-sol` is unavailable, edit `.codex/agents/advisor.toml` and select
the strongest model exposed by `/model`.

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

cp .codex/agents/advisor.toml \
  ~/.codex/agents/advisor.toml
```

## Usage

Open Codex CLI and enter `/skills`. Select `advisor`, or invoke it directly:

```text
$advisor Review the current decision, publish your evaluation, apply the advice, and continue.
```

The skill may also activate automatically at crucial decision points.

## Security

The advisor runs read-only and should not modify project files.

## License

MIT. See [LICENSE](LICENSE).
