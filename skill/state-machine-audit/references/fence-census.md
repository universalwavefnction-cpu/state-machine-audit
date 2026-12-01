# Fence census

Agents follow rules they cannot argue with. Before proposing new rules, count the ones the repo already has. Most teams have more fence than they think, and the gap is usually in one place: nothing guards *state*.

## Count these
| Fence | Where to look |
|---|---|
| Lint and format config | `pyproject.toml`, `ruff.toml`, `.eslintrc*`, `biome.json`, `.golangci.yml`, `clippy.toml` |
| Type strictness | `mypy.ini`, `tsconfig.json` (`strict`), `pyright` settings |
| Tests that read source | `grep -rl "ast.parse\|ast.walk" tests/`; tests that grep the tree; architecture tests (import-linter, dependency-cruiser, ArchUnit) |
| Size and shape caps | tests or CI steps that fail over N lines, N files, N dependencies |
| Gates | `.pre-commit-config.yaml`, CI workflows, required checks, merge queues |
| Agent rules | `CLAUDE.md` / `AGENTS.md`, agent hooks (`.claude/settings.json` `hooks`), command allowlists |
| Naming conventions | one file per unit of work, required headings, branch-name patterns |

## Count the towers
For three central calls, count how many files must be read before the call's real effect (I/O, retries, state change) is clear. Three or more is a tower an agent will misread.

## Report shape
"Fences you have" as a short list with counts, then "the gap" in one line. The usual gap is that nothing says which module may write a state, or which moves between states are allowed.

## Closing the usual gap: an owner fence
`scripts/owner_check.py` fails when a state's spelling appears outside its owner module:

```sh
python3 scripts/owner_check.py . --token '^\.cut$' --token '^(merged|cancelled)$' --owner app/state.py
```

To make it a test that holds for every future change, written by people or agents:

```python
import subprocess, sys
def test_only_the_state_module_spells_state():
    r = subprocess.run([sys.executable, "tools/owner_check.py", ".", "--token", r"^\.cut$",
                        "--owner", "app/state.py"], capture_output=True, text=True)
    assert r.returncode == 0, r.stdout
```

Land it as an *additive* fix. Write it first with today's trespassers listed as known exceptions, then shrink that list to zero one change at a time.
