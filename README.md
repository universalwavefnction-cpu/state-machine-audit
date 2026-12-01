# state-machine-audit

A Claude Code skill (it also works with Codex) that audits a codebase for the bugs agents make worst: **implicit state machines**. A job's life ends up spread across a status column, a marker file, a lock and a branch name. Every part of the code adds those up its own way. When two parts disagree, work gets stuck, runs twice, or is deleted while it was the only copy.

The audit finds those machines and models the most dangerous one in TLA+. It runs the TLC model checker over every possible order of events, then hands you **at most six fixes**. Each fix has a check that fails today and passes after.

> "Just ask your AI: find all implicit state machines in this codebase … now make a TLA model for it to make sure that all the cases are specified."
> — Tobi Lütke, on David Senra's podcast (2026), paraphrasing his own advice. This repo turns that advice into a repeatable procedure.

## What it does

| Step | What you get |
|---|---|
| 1. Fence census | The rules that already constrain agents (linters, source-reading tests, gates, hooks) and the one gap, usually *state* |
| 2. Machine map | Every implicit state machine: states, encodings, writers and readers, stuck states, illegal combinations, and the share of past bugs they caused |
| 3. Model | A TLA+ spec of the most dangerous machine, checked by TLC. Counterexamples come back as numbered sequences of real events |
| 4. Doors | The top five places where outside text becomes a command, a path, a git ref or a logged secret, each proven in a throwaway clone or marked *suspected* |
| 5. Report | Now / later / not levers, plus ≤6 fixes, each with a fail-before / pass-after check |

It is read-only on the repo it audits.

## See it work in 30 seconds

`skill/state-machine-audit/examples/WorkItem.tla` models one unit of work: built, pushed, reviewed, merged or cut, with a sweeper that deletes cut checkouts. Two real bugs can be switched on:

```sh
cd skill/state-machine-audit
scripts/run-tlc.sh examples/WorkItem.tla examples/buggy-sweep.cfg   # exit 12: work lost
scripts/run-tlc.sh examples/WorkItem.tla examples/buggy-retry.cfg   # exit 13: review never ends
scripts/run-tlc.sh examples/WorkItem.tla examples/fixed.cfg         # exit 0: every rule holds
```

What TLC prints for `buggy-sweep`, retold:

1. The work is **cut** while its builder is still running.
2. The sweeper **checks**: everything is pushed, so it is safe to delete.
3. The builder, never stopped, makes **one more commit**.
4. The sweeper **deletes** the checkout. That commit existed nowhere else. `NoLostWork` is violated.

The fix is one line: re-check at the moment of deleting. A test that happened to run the steps in a friendlier order would never have seen this. TLC tries every order: 46 states, under a second.

## Install

```sh
git clone https://github.com/universalwavefnction-cpu/state-machine-audit
cp -r state-machine-audit/skill/state-machine-audit ~/.claude/skills/      # Claude Code
# Codex: cp -r state-machine-audit/skill/state-machine-audit ~/.codex/skills/
```

Then, inside any repo, type `/state-machine-audit` or ask "find the implicit state machines in this codebase".

**Requirements:**
- Java 11+ for TLC. `run-tlc.sh` downloads the official `tla2tools.jar` (pinned v1.8.0) on first use into `~/.cache/tla`. It accepts `JAVA=/path/to/java` for a portable JRE.
- Python 3.8+ for `owner_check.py`, stdlib only.

## The tools stand alone

- **`scripts/run-tlc.sh Spec.tla [Spec.cfg]`** model-checks any TLA+ spec. TLC's state files go to a temporary folder, not your repo.
- **`scripts/owner_check.py ROOT --token REGEX --owner path.py`** fails when a state's spelling (a marker name, a status string, a JSON key) appears outside the module that owns it. Run it as a test, and the fence holds for every future change, whether a person or an agent wrote it.

## What it found the first time

On a ~6,000-line Python agent orchestrator, the machine map found that **46 of 93 bug reports** were stuck-state or illegal-state bugs. Nine parts of the code each re-derived a job's state from files, and "cancelled" was spelled four different ways. The fixes it proposed:

- one reader;
- one mover with an allowed-moves table;
- one spelling;
- re-check at the moment of acting;
- locked read-modify-write.

None of them is a framework.

## Why rules, not abstractions

An abstraction pretends something is simpler than it is: it hides the retries, the busy database, the half-finished write. That trade paid when people wrote every line. Agents write code cheaply and read layers badly, and the hidden parts are exactly where the state machines live. So the audit's fixes are declarations and fences, never new layers.

## License

MIT
