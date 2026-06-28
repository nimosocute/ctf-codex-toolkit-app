# Native Windows Runtime

Use this guide when running CTF work in Codex App on Windows.

## Command Selection

| Need | Prefer |
| --- | --- |
| Current directory | `Get-Location` |
| Find files | `Get-ChildItem -Recurse -File` |
| Search content | `rg` or `Select-String` |
| Find executable | `Get-Command <name>` or `where.exe <name>` |
| Python | `py -3`, then `python` if the launcher is unavailable |
| Virtual environment | `py -3 -m venv .venv` |
| Activate venv | `.\.venv\Scripts\Activate.ps1` |
| Run without activation | `.\.venv\Scripts\python.exe script.py` |
| Hash a file | `Get-FileHash -Algorithm SHA256 <file>` |
| Hex preview | `Format-Hex <file>` or Python `data[:N].hex()` |
| Base64 encode | `[Convert]::ToBase64String([IO.File]::ReadAllBytes($path))` |
| Download | `Invoke-WebRequest -OutFile`, `curl.exe -L -o`, or Python |
| Extract ZIP | `Expand-Archive` |
| TCP check | `Test-NetConnection` |

Use `curl.exe`, not bare `curl`, when PowerShell aliases could change behavior.

## Tool Installation Order

Install only tools needed for the active hypothesis.

1. Reuse an executable already on `PATH`.
2. Use a workspace `.venv` for Python dependencies.
3. Use a workspace `.tools\<tool>` directory for portable binaries.
4. Use a trusted package manager such as `winget`, `scoop`, `pipx`, `npm`, or `go install`.
5. Download a signed or checksummed release from the official upstream project.
6. Build from source in `.tools\src` if no suitable Windows release exists.
7. Use existing WSL or Docker only when a dependency is genuinely Linux-only.

Do not install a large inventory preemptively. Record the source URL, version, hash when available, and install path in `solve_log.md`.

## Python Packages

Create an isolated environment in the challenge workspace:

```powershell
py -3 -m venv .venv
.\.venv\Scripts\python.exe -m pip install --upgrade pip
.\.venv\Scripts\python.exe -m pip install requests pycryptodome z3-solver
```

Add packages only when needed. Prefer wheels from PyPI. If a package has no Windows wheel, look for an official binary or use an existing WSL environment rather than altering the global Python installation.

## Native Alternatives

- Use Ghidra, Cutter, x64dbg, WinDbg, Detect It Easy, or Binary Ninja when Linux RE tools are unavailable.
- Use Wireshark or TShark for PCAP work.
- Use Docker Desktop or an existing WSL distribution for Linux ELF runtime behavior, `gdb`, `pwntools`, SageMath, or filesystem tooling that cannot run natively.
- Keep the source artifacts and final exploit in the Windows challenge workspace even when a helper executes in WSL or a container.

## Paths And Quoting

- Use `-LiteralPath` for paths containing brackets or wildcard characters.
- Resolve paths with `[IO.Path]::GetFullPath(...)` before recursive moves or deletes.
- Pass arguments as arrays or direct process arguments; avoid constructing nested `cmd.exe` strings.
- Preserve exact HTTP bytes in Python `bytes` values rather than PowerShell strings.
- Do not lowercase or otherwise canonicalize a path for comparison and then reuse the modified spelling as the actual filesystem path.

## Binary-Safe Output

Prefer saving bytes:

```python
from pathlib import Path
import base64

Path("evidence/response.bin").write_bytes(body)
print(base64.b64encode(body).decode("ascii"))
```

For potentially sensitive content, inspect length, hash, Base64, and Hex before any text decode.
