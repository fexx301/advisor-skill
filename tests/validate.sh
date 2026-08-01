#!/bin/sh
set -eu

repo_dir=$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd)
skill="$repo_dir/.agents/skills/advisor/SKILL.md"
agent="$repo_dir/.codex/agents/advisor.toml"
metadata="$repo_dir/.agents/skills/advisor/agents/openai.yaml"
readme="$repo_dir/README.md"

test -f "$skill"
test -f "$agent"
test -f "$metadata"
test -f "$readme"
test -f "$repo_dir/LICENSE"

head -n 1 "$skill" | grep -qx -- '---'
sed -n '2,4p' "$skill" | grep -q '^name: advisor$'
sed -n '2,4p' "$skill" | grep -q '^description: '

if grep -Eq '^(model|model_reasoning_effort)[[:space:]]*=' "$agent"; then
  echo "advisor.toml must not pin model or effort" >&2
  exit 1
fi

grep -q '^sandbox_mode = "read-only"$' "$agent"
grep -q 'model=<exact-model-id>' "$skill"
grep -q 'effort=<exact-effort-id>' "$skill"
grep -q 'No selectors' "$skill"
grep -q 'Both selectors' "$skill"
grep -q 'missing delimiter' "$skill"
grep -q 'every applicable advisor configuration' "$skill"
grep -q 'model=gpt-5.6-terra --' "$readme"
grep -q 'model_reasoning_effort' "$readme"
grep -q 'allow_implicit_invocation: true' "$metadata"

if grep -R -Eiq '(/Users/|/var/|api[_-]?key|gho_|@gmail[.]com|password[[:space:]]*=)' "$repo_dir/.agents" "$repo_dir/.codex" "$readme"; then
  echo "possible private data found" >&2
  exit 1
fi

echo "advisor repository validation passed"
