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
```

## Compatibility test

Add a temporary `model = ...` or `model_reasoning_effort = ...` line to an
applicable `advisor.toml`, invoke a selector, and confirm the skill detects the
pin and refuses to spawn. Remove the temporary line after the test.
