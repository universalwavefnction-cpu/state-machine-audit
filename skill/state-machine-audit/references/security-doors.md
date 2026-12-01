# Security doors

A door is any place where text from outside the trust boundary becomes something with power. That outside text can come from a user, an issue, a commit message, a model's output, a file in a worker's checkout, or a web page. The power can be a shell command, a path, a git ref, a query, a template or a log line.

## Find candidates
```sh
# shell
rg -n "shell=True|os\.system|subprocess\.(run|call|Popen)\(\[?.*f['\"]|bash -c|eval\(|exec\(" --type py
rg -n "child_process|execSync|spawn\(|\`\$\{" --type js --type ts
# paths built from names
rg -n "Path\(.*(name|slug|title|branch)|os\.path\.join\(.*(name|slug|title)" 
# git refs and args built from text
rg -n "git.*(checkout|branch|push|fetch).*(\{|%|\+)" 
# files read back from an untrusted checkout (symlinks!)
rg -n "read_text|open\(|json\.load" | rg -i "worktree|checkout|clone|workspace"
# secrets that can reach logs
rg -n "(token|secret|password|api_key|Authorization)" | rg -i "print|log|write|echo"
```

## Rank
Rank each candidate on two axes: who controls the text (an anonymous user beats a model's output, which beats the repo owner), and what the power is (code execution beats file write, which beats file read, which beats a log). Keep the top five.

## Prove or mark
For each of the five, write one command that, run in the throwaway clone, shows the door opening:
- a name containing `;`, `$(…)`, `../`, a leading `-` (option injection), a newline, or a control byte;
- a symlink planted in a checkout that points outside it;
- a secret placed in an environment variable that then shows up in a log.

The command exits non-zero, or prints the leaked value, before the fix and passes after. If you cannot write one, the door stays **suspected**: say what would prove it.

Run nothing against live systems. Never print a real secret: use a planted fake.
