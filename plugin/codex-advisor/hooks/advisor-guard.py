#!/usr/bin/env python3
"""Fail closed when the advisor custom agent would inherit its model."""

from __future__ import annotations

import json
import os
import sys
import tomllib
from pathlib import Path
from typing import Any


SPAWN_TOOL_NAMES = {
    "Agent",
    "spawn_agent",
    "multi_agent_v1__spawn_agent",
}
PIN_KEYS = {"model", "model_reasoning_effort"}


def deny(reason: str) -> int:
    print(
        json.dumps(
            {
                "hookSpecificOutput": {
                    "hookEventName": "PreToolUse",
                    "permissionDecision": "deny",
                    "permissionDecisionReason": reason,
                }
            }
        )
    )
    return 0


def project_agent_config(cwd: Path) -> Path | None:
    for directory in (cwd, *cwd.parents):
        candidate = directory / ".codex" / "agents" / "advisor.toml"
        if candidate.is_file():
            return candidate
    return None


def personal_agent_config() -> Path | None:
    codex_home = os.environ.get("CODEX_HOME")
    directory = Path(codex_home).expanduser() if codex_home else Path.home() / ".codex"
    candidate = directory / "agents" / "advisor.toml"
    return candidate if candidate.is_file() else None


def pinned_keys(path: Path) -> set[str]:
    try:
        with path.open("rb") as handle:
            values: dict[str, Any] = tomllib.load(handle)
    except (OSError, tomllib.TOMLDecodeError):
        return set()
    return {key for key in PIN_KEYS if key in values}


def main() -> int:
    try:
        event = json.load(sys.stdin)
    except (json.JSONDecodeError, OSError):
        # An unreadable hook event is not an advisor-specific call. Let Codex
        # report the malformed event rather than blocking unrelated tools.
        return 0

    if event.get("tool_name") not in SPAWN_TOOL_NAMES:
        return 0

    tool_input = event.get("tool_input")
    if not isinstance(tool_input, dict):
        return 0

    if tool_input.get("agent_type") != "advisor":
        return 0

    model = tool_input.get("model")
    if not isinstance(model, str) or not model.strip() or model == "default":
        return deny(
            "Advisor spawn blocked: pass an explicit resolved model. "
            "For the default policy use model=gpt-5.6-sol; do not allow the "
            "advisor to inherit the parent session model."
        )

    effort = tool_input.get("reasoning_effort")
    if effort is not None and (not isinstance(effort, str) or not effort.strip()):
        return deny(
            "Advisor spawn blocked: reasoning_effort cannot be empty. "
            "Omit it only for a model-only invocation."
        )

    config_paths = []
    cwd_value = event.get("cwd")
    if isinstance(cwd_value, str) and cwd_value:
        project_config = project_agent_config(Path(cwd_value).expanduser())
        if project_config:
            config_paths.append(project_config)
    personal_config = personal_agent_config()
    if personal_config:
        config_paths.append(personal_config)

    for config_path in dict.fromkeys(config_paths):
        keys = pinned_keys(config_path)
        if keys:
            joined = ", ".join(sorted(keys))
            return deny(
                f"Advisor spawn blocked: {config_path} pins {joined}. "
                "Remove those pins so spawn-time model and effort selectors "
                "can take effect."
            )

    return 0


if __name__ == "__main__":
    raise SystemExit(main())
