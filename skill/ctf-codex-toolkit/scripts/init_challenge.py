#!/usr/bin/env python3
"""Initialize a local CTF challenge workspace without overwriting existing work."""

from __future__ import annotations

import argparse
from pathlib import Path
from urllib.parse import urlparse


LOG_TEMPLATE = """# Solve Log

## Challenge

- Prompt/artifacts:
- Flag format:
- Declared scope:

## Inventory

- Pending

## Hypotheses

| ID | Status | Hypothesis | Evidence | Cheapest next test | Falsifier |
| --- | --- | --- | --- | --- | --- |
| H1 | NEW | Classify the dominant challenge category | Initial inventory | Inspect supplied inputs | A clear category is already stated |

## Findings

- No findings yet.

## Do Not Repeat

- None.
"""


def normalize_scope(value: str) -> str:
    value = value.strip()
    if not value:
        return ""
    parsed = urlparse(value)
    if parsed.scheme and parsed.hostname:
        port = f":{parsed.port}" if parsed.port else ""
        return f"{parsed.scheme}://{parsed.hostname}{port}"
    return value


def append_unique(path: Path, values: list[str]) -> None:
    existing = []
    if path.exists():
        existing = [line.strip() for line in path.read_text(encoding="utf-8").splitlines()]
    additions = [value for value in values if value and value not in existing]
    if not additions:
        return
    text = "\n".join([*existing, *additions]).strip()
    path.write_text(f"{text}\n", encoding="utf-8")


def main() -> int:
    parser = argparse.ArgumentParser()
    parser.add_argument("--workspace", default=".", help="Existing challenge workspace")
    parser.add_argument("--scope", action="append", default=[], help="Authorized URL, host, or host:port")
    args = parser.parse_args()

    workspace = Path(args.workspace).expanduser().resolve()
    workspace.mkdir(parents=True, exist_ok=True)
    for name in ("artifacts", "evidence", "work"):
        (workspace / name).mkdir(exist_ok=True)

    log_path = workspace / "solve_log.md"
    if not log_path.exists():
        log_path.write_text(LOG_TEMPLATE, encoding="utf-8")
        print(f"[+] created {log_path}")
    else:
        print(f"[=] preserved {log_path}")

    scopes = [normalize_scope(value) for value in args.scope]
    if any(scopes):
        scope_path = workspace / "scope.txt"
        append_unique(scope_path, scopes)
        print(f"[+] updated {scope_path}")

    print(f"[+] workspace ready: {workspace}")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
