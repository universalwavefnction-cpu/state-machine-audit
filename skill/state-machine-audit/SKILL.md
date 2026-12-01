---
name: state-machine-audit
description: Audit a codebase for agent-era rigor — count the rules that already fence its agents, find every implicit state machine, model the most dangerous one in TLA+ and run TLC on it, probe the places where text becomes a command, then suggest at most six fixes, each with a check that fails before and passes after. Use when asked to "find the implicit state machines", "make a TLA+ model of this", "why do we keep getting stuck or contradictory states", "where are we missing rules for agents", "audit this codebase for state bugs", or /state-machine-audit. Read-only on the audited repo. Not for building the fixes, and not a line-by-line code review.
---

# State machine audit

Most long-lived systems hold state machines nobody declared: a job's life spread over a status column, a marker file, a lock and a branch name. Each part of the code adds those up its own way, and when two parts disagree the system gets stuck or contradicts itself. This audit finds those machines, models the one that can do the most harm, and turns what it finds into a short list of fixes with proof.

It follows four moves, in order:
1. **Rules, not abstractions.** Agents read rules well and climb towers of layers badly. Count the fences the repo already has before proposing new ones.
2. **Find the implicit state machines.**
3. **Model the dangerous one** so every path is checked, not only the paths a test happens to take.
4. **Probe the doors** where outside text becomes a command, a path or a secret.

## Never
- Edit, commit or push the audited repo, or run its live services, schedulers, deploys or migrations. Every proof runs in a throwaway clone (`git clone --shared <repo> <out>/clone`), with `HOME` and `TMPDIR` pointed inside `<out>`.
- Say "found" for something you only read. A suspect without a failing command is marked **suspected**. A spec TLC has not run is a plan.
- Propose a framework or a new abstraction layer as the fix. The fix is a declaration: one place that names the state, and a list of allowed moves.

## Steps
Output folder `<out>`: outside the repo, for example `~/audits/<date>-<repo>/`.

1. **Ask one question first.** Which flow worries the owner most? Offer your guess, drawn from recent bug reports, reverted commits or incident notes.
2. **Fence census** (about 10 tool calls; see `references/fence-census.md`). Count lint config, tests that read source, size caps, pre-commit and CI gates, agent hooks and naming conventions. Then count towers: how many layers must be read to know what one call does. Report it as "fences you have / the gap".
3. **Machine map.** Send one background agent the brief in `references/machine-map-brief.md`, filled in for this repo. It writes `<out>/machines.md`: states, how each is encoded, writers and readers per state, transitions guarded only by convention, stuck states, illegal combinations, and the share of past bugs that were state bugs. Spot-check three of its claims before you repeat them.
4. **Model.** Choose the most dangerous machine: losing work first, then work that gets stuck. Copy `examples/WorkItem.tla` as a starting shape. Name the states, moves and rules in the repo's own words. Include crashes, retries and two actors at once. Run `scripts/run-tlc.sh <spec>.tla <cfg>.cfg`. Tell every counterexample as a numbered sequence of the system's own events. A model is faithful when it first reproduces a bug the repo has really had; say whether yours did.
5. **Doors** (see `references/security-doors.md`). Name the top five places where text becomes a shell command, a path, a git ref, a query or a logged secret, each with file:line. For each, give a failing command run in the clone, or mark it suspected.
6. **Report** (template in `references/report-template.md`). One page, picture first. One lever per idea, set to now, later or not, with your pick marked and a five-word risk. Then at most six fixes, each stated as the outcome in plain language, with a check that fails today and passes after. Call ceremony ceremony: proving a whole system, or rewriting it in another language, is rarely the fix.

## The fixes this audit usually ends with
- **One reader:** one function says where a piece of work stands, and every screen and decision asks it.
- **One mover:** one function changes state, holding the allowed-moves table from the model. It refuses illegal moves loudly and logs every move.
- **One spelling:** a state written four ways becomes one. `scripts/owner_check.py` fences it, so only the owner module may spell the token.
- **Re-check at the moment of acting:** "is it safe?" and "do it" happen under one lock, or the check is repeated at the act.
- **Locked read-modify-write** for any record more than one process saves.
