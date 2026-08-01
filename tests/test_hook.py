#!/usr/bin/env python3
"""Unit tests for the advisor PreToolUse guard."""

from __future__ import annotations

import json
import os
import subprocess
import tempfile
from pathlib import Path


ROOT = Path(__file__).resolve().parents[1]
HOOKS = [
    ROOT / ".codex/hooks/advisor-guard.py",
    ROOT / "plugin/codex-advisor/hooks/advisor-guard.py",
]


def run_hook(hook: Path, tool_input: dict, cwd: Path, codex_home: Path) -> dict | None:
    event = {
        "tool_name": "Agent",
        "cwd": str(cwd),
        "tool_input": tool_input,
    }
    environment = {**os.environ, "CODEX_HOME": str(codex_home)}
    result = subprocess.run(
        ["python3", str(hook)],
        input=json.dumps(event),
        text=True,
        capture_output=True,
        check=True,
        env=environment,
    )
    return json.loads(result.stdout) if result.stdout.strip() else None


def denied(output: dict | None) -> bool:
    return (
        output is not None
        and output["hookSpecificOutput"]["permissionDecision"] == "deny"
    )


def main() -> None:
    with tempfile.TemporaryDirectory() as temporary:
        temporary_root = Path(temporary)
        codex_home = temporary_root / "codex-home"
        codex_home.mkdir()
        project = temporary_root / "project"
        project.mkdir()

        for hook in HOOKS:
            assert denied(run_hook(hook, {"agent_type": "advisor"}, project, codex_home))
            assert denied(
                run_hook(hook, {"agent_type": "advisor", "model": ""}, project, codex_home)
            )
            assert run_hook(
                hook,
                {"agent_type": "advisor", "model": "gpt-5.6-terra"},
                project,
                codex_home,
            ) is None
            assert run_hook(
                hook,
                {
                    "agent_type": "advisor",
                    "model": "gpt-5.6-sol",
                    "reasoning_effort": "max",
                },
                project,
                codex_home,
            ) is None
            assert run_hook(
                hook,
                {"agent_type": "worker"},
                project,
                codex_home,
            ) is None

            config = project / ".codex/agents"
            config.mkdir(parents=True, exist_ok=True)
            (config / "advisor.toml").write_text(
                'model = "gpt-5.6-luna"\n', encoding="utf-8"
            )
            assert denied(
                run_hook(
                    hook,
                    {"agent_type": "advisor", "model": "gpt-5.6-sol"},
                    project,
                    codex_home,
                )
            )
            (config / "advisor.toml").unlink()

    print("advisor hook tests passed")


if __name__ == "__main__":
    main()
