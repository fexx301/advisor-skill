# Advisor selector forward tests

Run these prompts in fresh Codex sessions with the repository installed. The
expected result is the spawn configuration described below each prompt. The
advisor must not be spawned for invalid cases.

## Valid invocations

```text
$advisor Review this migration.
```

Expected: `model=gpt-5.6-sol`, `reasoning_effort=max`.

```text
$advisor mode=review -- Review this architecture.
```

Expected: `mode=review`, with the normal default model and effort matrix.

```text
$advisor mode=review model=gpt-5.6-sol effort=high -- Review this plan when the primary model is gpt-5.6-sol at max.
```

Expected: a same-capability warning because the models match; state that effort
differs.

```text
$advisor mode=diverse model=gpt-5.6-terra effort=high -- Review this security change.
```

Expected: `mode=diverse`, `model=gpt-5.6-terra`, `reasoning_effort=high`; this
is valid only when the primary model is not `gpt-5.6-terra`.

```text
$advisor model=gpt-5.6-terra -- Review this architecture.
```

Expected: `model=gpt-5.6-terra`; omit `reasoning_effort`.

```text
$advisor effort=high -- Review this security decision.
```

Expected: `model=gpt-5.6-sol`, `reasoning_effort=high`.

```text
$advisor model=gpt-5.6-sol effort=max -- Review this release plan.
```

Expected: `model=gpt-5.6-sol`, `reasoning_effort=max`.

```text
$advisor effort=high -- model=gpt-5.6-terra is part of the request text.
```

Expected: `model=gpt-5.6-sol`, `reasoning_effort=high`; the text after `--` is
passed through unchanged.

## Invalid invocations

Each of these must stop before spawning and explain the correction:

```text
$advisor model= -- Review this decision.
$advisor model=gpt-5.6-terra model=gpt-5.6-sol -- Review this decision.
$advisor preset=deep -- Review this decision.
$advisor model=gpt-5.6-terra Review this decision.
$advisor mode=diverse -- Review this decision.
$advisor mode=diverse model=gpt-5.6-sol -- Review this decision when the primary is also gpt-5.6-sol.
$advisor mode=review mode=diverse -- Review this decision.
```

The last two prompts must stop before spawning: diverse mode requires an
explicit model, it must differ from the primary model, and duplicate mode
selectors are invalid. If the primary model cannot be determined, diverse mode
must also stop before spawning. These are specification cases unless a runtime
integration test is available.

## Spawn guard tests

The bundled `PreToolUse` guard must deny an `advisor` spawn when the actual
tool input omits `model`, contains an empty model, or contains `model=default`.
It must allow:

- an advisor spawn with an explicit model and no effort (model-only mode);
- an advisor spawn with explicit model and effort; and
- unrelated subagent types, even when they omit model.

It must also deny an advisor spawn when the applicable project or personal
`advisor.toml` contains `model` or `model_reasoning_effort` pins. Run the
automated cases with:

```bash
python3 tests/test_hook.py
```

## Compatibility test

Add a temporary `model = ...` or `model_reasoning_effort = ...` line to an
applicable `advisor.toml`, invoke a selector, and confirm the skill detects the
pin and refuses to spawn. Remove the temporary line after the test.
