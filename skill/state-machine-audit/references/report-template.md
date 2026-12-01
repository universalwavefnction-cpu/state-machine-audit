# Report template

One page; the picture comes first. If the reader can render HTML, make the picture an inline SVG drawn from one metaphor in the system's own world. One example: a railyard, where units of work are trains, states are switches thrown by hand, and the model is the interlocking. In a terminal, use ASCII.

## 1 · The finding, in one sentence
Example: "About half of all bug reports are one kind: work stuck, or two records disagreeing about where it is."

## 2 · Levers
Give one row per idea. Ring your pick, and give each row a tag (fix / standing check) and a five-word risk.

```
                                            now   later   not
1 One place says where work stands          (◉)━━━○━━━━━○   fix · risk: touches every reader
2 Model the dangerous machine, run TLC      (◉)━━━○━━━━━○   fix · risk: model drifts from code
3 Probe five doors in a throwaway clone     (◉)━━━○━━━━━○   standing check · risk: false alarms
4 Fewer settings, more naming conventions    ○━━━(◉)━━━━○   fix · risk: breaks local configs
5 Prove the whole system / rewrite it        ○━━━━○━━━━(◉)  — · risk: months of ceremony
```

## 3 · Fixes (at most six)
For each fix, give:
- **Outcome:** what changes for the person using the system, in plain language.
- **Proof:** a check that fails today and passes after, such as an owner fence, a TLC run that first reproduces a real past bug, or two real processes writing one record with nothing lost.
- **Order:** what can run in parallel (it touches different code) and what must run in a line (it touches the same state).
- **Additive first:** each fix adds before it removes, and lands alone.

## 4 · What you would cut
Name the ideas that are ceremony for this system, and say why.

## 5 · Unknowns
List what you did not read, what was not reproduced, and any model that has not been run.
