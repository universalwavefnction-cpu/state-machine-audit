# Machine-map brief

Fill in the `<…>` and send this as the prompt of one background research agent. On a ~6k-line Python orchestrator, it produced a 217-line map in about 25 minutes, every number cited by file:line.

---

Read-only research on the repo `<REPO PATH>` (<one line: what the system does>). NEVER edit, commit or run anything in that repo: no services, schedulers, deploys or tests that touch real data. Use grep and read, or a code-graph tool if the repo has an index.

**Goal:** map the system's IMPLICIT state machines, the ones nobody declared, that live in flags, files, columns, locks and names.

**Candidate machines:** <list 3–6, for example: the main unit of work's lifecycle; its workspace or checkout; any review or approval step; any merge or publish step; any cleanup or sweep; any queue with leases or retries>.

**Read first:** <the 6–10 core files>. **Then:** the decision log and bug log (<paths, or `gh issue list --state all`, or `git log --grep fix`>).

**For each machine, give:**
- its states, and how each state is ENCODED (a file, a suffix, a JSON field, a DB column, a lock, a branch name);
- its transitions: who or what moves it, with file:line;
- which transitions are guarded only by convention, with no code check;
- which states can be reached but never left (stuck), and which combinations are illegal;
- the count of places that write each state, and the count that read it.

**Cross-check the bug log:**
- List the past bugs that were stuck-state or illegal-state bugs, one line each in plain language: what a person saw, and which state combination caused it.
- State your inclusion rule.
- Give the count out of all real bug reports, by kind: stuck, illegal combination, two writers, lost work.

**Rank the machines** by danger: loses work; restarts something cancelled; two writers in one workspace; a job that never ends. Say why.

**Write** `<OUT>/machines.md`: under ~250 lines, concrete, file:line cited, and open it with "four facts that shape everything".

**Final reply:** the path, plus a 15-line summary with the key numbers:
- states per machine;
- transitions guarded only by convention;
- the state-bug count, with the 4 best examples;
- the most dangerous machine.

Every number must come from what you actually read. Say what you did not read.
