#!/bin/sh
set -eu

repo_dir=$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd)
skill="$repo_dir/.agents/skills/advisor/SKILL.md"
agent="$repo_dir/.codex/agents/advisor.toml"
metadata="$repo_dir/.agents/skills/advisor/agents/openai.yaml"
readme="$repo_dir/README.md"
plugin="$repo_dir/plugin/codex-advisor"
plugin_skill="$plugin/skills/advisor/SKILL.md"
plugin_metadata="$plugin/skills/advisor/agents/openai.yaml"
manifest="$plugin/.codex-plugin/plugin.json"
hook="$repo_dir/.codex/hooks/advisor-guard.py"
hooks_config="$repo_dir/.codex/hooks.json"
personal_hooks="$repo_dir/config/personal-hooks.json"
plugin_hook="$plugin/hooks/advisor-guard.py"
plugin_hooks_config="$plugin/hooks/hooks.json"

test -f "$skill"
test -f "$agent"
test -f "$metadata"
test -f "$readme"
test -f "$repo_dir/LICENSE"
test -f "$plugin_skill"
test -f "$plugin_metadata"
test -f "$manifest"
test -f "$hook"
test -f "$hooks_config"
test -f "$personal_hooks"
test -f "$plugin_hook"
test -f "$plugin_hooks_config"
test -f "$repo_dir/tests/test_hook.py"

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
grep -q 'mode=review' "$skill"
grep -q 'mode=diverse' "$skill"
grep -q 'same-capability' "$skill"
grep -q 'mode=diverse' "$readme"
grep -q 'No selectors' "$skill"
grep -q 'Both selectors' "$skill"
grep -q 'missing delimiter' "$skill"
grep -q 'every applicable advisor configuration' "$skill"
grep -q 'model=gpt-5.6-terra --' "$readme"
grep -q 'model_reasoning_effort' "$readme"
grep -q 'allow_implicit_invocation: true' "$metadata"
grep -q 'PreToolUse' "$readme"
grep -q 'model-inheritance guard' "$readme"
cmp -s "$skill" "$plugin_skill"
cmp -s "$metadata" "$plugin_metadata"
cmp -s "$hook" "$plugin_hook"

python3 "$repo_dir/tests/test_hook.py"

python3 - "$manifest" <<'PY'
import json
import re
import sys

with open(sys.argv[1], encoding="utf-8") as fh:
    manifest = json.load(fh)

assert set(manifest) == {
    "name", "version", "description", "author", "homepage", "repository",
    "license", "keywords", "skills", "hooks", "interface",
}
assert manifest["name"] == "codex-advisor"
assert re.fullmatch(r"[0-9]+\.[0-9]+\.[0-9]+(?:-[0-9A-Za-z.-]+)?(?:\+[0-9A-Za-z.-]+)?", manifest["version"])
assert manifest["version"] == "0.5.0"
assert manifest["description"]
assert manifest["author"]["name"] == manifest["interface"]["developerName"]
assert manifest["author"]["url"].startswith("https://")
assert manifest["homepage"].startswith("https://")
assert manifest["repository"].startswith("https://")
assert manifest["skills"] == "./skills/"
assert manifest["hooks"] == "./hooks/hooks.json"
assert manifest["license"] == "MIT"
assert manifest["interface"]["displayName"] == "Codex Advisor"
prompts = manifest["interface"]["defaultPrompt"]
assert isinstance(prompts, list) and 0 < len(prompts) <= 3
assert all(isinstance(prompt, str) and 0 < len(prompt) <= 128 for prompt in prompts)
print("plugin manifest validation passed")
PY

if grep -R -Eiq '(/Users/|/var/|api[_-]?key|gho_|@gmail[.]com|password[[:space:]]*=)' "$repo_dir/.agents" "$repo_dir/.codex" "$repo_dir/plugin" "$readme"; then
  echo "possible private data found" >&2
  exit 1
fi

echo "advisor repository validation passed"
