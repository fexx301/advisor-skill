---
name: advisor
description: Consult an independent senior advisor at crucial technical decisions, with per-invocation review or diverse mode plus model and reasoning-effort selection. Use when the user invokes $advisor or when work involves architecture, APIs, security, sensitive data, destructive changes, major infrastructure choices, substantial uncertainty, repeated debugging failure, or final validation of a major implementation.
---

# Advisor

Use one independent custom agent named `advisor` as a critical-decision reviewer.

## Invocation controls

Support these forms:

```text
$advisor Review this migration.
$advisor mode=review -- Review this architecture.
$advisor mode=diverse model=gpt-5.6-terra effort=high -- Review this security decision.
$advisor model=gpt-5.6-terra -- Review this architecture.
$advisor effort=high -- Review this security decision.
$advisor model=gpt-5.6-sol effort=max -- Review this release plan.
```

Interpret selectors only when they are contiguous leading tokens after
`$advisor` and before `--`. Require `--` whenever a selector is present. Accept
each selector at most once, case-sensitively. Reject empty values, unknown
selector keys, duplicate selectors, and a missing delimiter. Treat everything
after `--` as request text:

- `mode=review` selects a fresh critical pass and allows the advisor to use the
  same model and effort as the primary.
- `mode=diverse` requires an explicitly selected advisor model different from
  the primary model.
- `model=<exact-model-id>` maps to the custom-agent spawn `model` field.
- `effort=<exact-effort-id>` maps to the spawn `reasoning_effort` field.

Do not invent or maintain a hard-coded model list. Use the currently exposed
`spawn_agent` choices when available. If the current client does not enumerate
choices but accepts the override field, pass the user's exact value once and
treat tool rejection as authoritative.

Resolve spawn fields using this matrix and pass the resolved fields exactly. Do
not pass empty strings, `default`, or inferred substitute values:

| Invocation | Spawn model | Spawn reasoning effort |
| --- | --- | --- |
| No selectors | `gpt-5.6-sol` | `max` |
| `model=...` only | Selected model | Omit; Codex resolves it independently |
| `effort=...` only | `gpt-5.6-sol` | Selected effort |
| Both selectors | Selected model | Selected effort |

If `mode` is omitted, use `mode=review`. In review mode, compare the resolved
advisor model and effort with the primary session when those values are
exposed. If the models match, publish a warning that this is a same-capability
independent review, not model-diverse validation, and state separately whether
the effort also matches.

In `mode=diverse`, require an explicit `model` selector. Compare it with the
primary session's model when exposed; if it matches, stop before spawning and
explain that diverse mode requires a different model. If the primary model
cannot be determined, stop rather than claiming diversity. Do not silently
choose another model. A different effort alone does not satisfy diverse mode.

For an invocation with no selectors, preserve the default advisor policy by
spawning with `model="gpt-5.6-sol"` and `reasoning_effort="max"`. If that
model or effort is unavailable, stop before spawning, report that consultation
did not occur, and show the available choices when known. Do not silently
downgrade. A caller can choose an available alternative explicitly.

If only `model` is selected, omit `reasoning_effort`; Codex resolves that field
using its normal precedence rules, which may use an `[agents]` default before
the selected model’s own default. If only `effort` is selected, use the default
advisor model (`gpt-5.6-sol`) with the requested effort; if that model is
unavailable, stop and ask for an explicit available model.

The actual `spawn_agent` call must include a non-empty `model` field. The
no-selector default is therefore an explicit `model="gpt-5.6-sol"` and
`reasoning_effort="max"` call, not an instruction to let Codex inherit the
parent model. If an installed PreToolUse guard blocks an advisor spawn for a
missing model, resolve the invocation again and retry with the explicit model;
never retry the unchanged call. The guard permits a missing effort only for a
model-only invocation.

Before spawning, inspect every applicable advisor configuration: the project
`.codex/agents/advisor.toml` and the personal or `CODEX_HOME` agent file. If an
applicable file defines `model` or `model_reasoning_effort`, report the pin and
stop before spawning. This prevents an older configuration from silently
overriding the requested selectors.

If a selector is malformed, duplicated, unavailable, incompatible with the
selected model, or blocked by an older pinned `advisor.toml`, do not spawn or
retry with a fallback. State that consultation did not occur and explain the
correction. In particular, `mode=diverse` without a different verified model
must stop before spawning. A project or personal agent file containing
`model` or `model_reasoning_effort` takes precedence over spawn-time values and
must be updated to this unpinned configuration.

Do not add aliases such as `fast`, `balanced`, or `deep`. If presets are added
later, namespace them as `preset=<name>`, document their exact resolution, and
keep them mutually exclusive with explicit selectors.

## Activation

Consult the advisor when either condition applies:

1. The user manually invokes `$advisor` or explicitly requests an advisor consultation.
2. The task reaches a crucial decision involving:
   - System architecture or core technology selection
   - Database schemas, migrations, or public APIs
   - Authentication, authorization, security, payments, or sensitive data
   - Destructive or difficult-to-reverse actions
   - Major dependency or infrastructure choices
   - Conflicting requirements or substantial uncertainty
   - Repeated implementation or debugging failure
   - Final validation of a major implementation

Manual invocation always triggers consultation, even when the parent agent
considers the decision routine.

Do not consult for trivial, local, or easily reversible decisions unless the
user invokes the skill manually.

## Consultation workflow

1. Parse and validate any leading invocation selectors before doing the work.
2. Pause before making or applying the crucial decision.
3. Spawn exactly one custom agent named `advisor`, passing the resolved
   `model` and/or `reasoning_effort` fields from the matrix above, after applying
   the selected review mode. The model field is mandatory in the actual tool
   call.
4. Give it:
   - The user’s objective
   - Relevant requirements and constraints
   - The proposed approach
   - Alternatives considered
   - Evidence gathered
   - Relevant files, diffs, errors, or test results
   - The precise decision requiring review
5. Ask it to determine:
   - What is being done correctly
   - What is wrong, unsafe, weak, or unproven
   - What should be done correctly
   - Relevant risks and trade-offs
   - Whether to PROCEED, REVISE, or STOP
6. Wait for the advisor’s private response.
7. Publish a concise, faithful evaluation to the user containing:
   - Advisor verdict
   - Resolved mode and model/effort when known
   - Same-capability warning when review mode matches the primary
   - What was done right
   - What was done wrong or remains unverified
   - Recommended corrections
   - Risks and trade-offs
   - How the parent agent will apply the advice
8. Apply the advice and continue working.

Do not hide, materially soften, or misrepresent important findings.

Do not reveal hidden reasoning or private chain-of-thought. Publish only the
advisor’s conclusions, evidence, recommendations, and decision-relevant
explanation.

If the verdict is REVISE, apply the corrections before continuing.

If the verdict is STOP, stop the unsafe or invalid approach. Continue only with
a safe corrected approach. Ask the user only when proceeding requires their
preference, authorization, credentials, destructive approval, or a material
scope change.

If the advisor agent or requested model is unavailable, state this clearly.
Never pretend that consultation occurred.

## Permissions and limitations

The custom agent requests `sandbox_mode = "read-only"`, but parent runtime
permissions and managed policy remain authoritative. Treat read-only as a
requested default, not an enforcement boundary. Do not claim that the advisor
was read-only unless the effective runtime permissions are known.

Model and effort selection does not change the advisor’s security boundary.

When operating as the advisor subagent itself, do not spawn another advisor.
