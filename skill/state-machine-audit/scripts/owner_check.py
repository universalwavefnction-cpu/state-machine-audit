#!/usr/bin/env python3
"""Fail when a state's spelling appears outside the module that owns it.

Implicit state machines spread one fact across many files: a marker file name, a JSON key, a status
string. Each place that spells it becomes a reader or writer nobody listed. This check is the fence:
name the tokens that spell a state and the module(s) allowed to use them, and every other mention is
reported with file:line. Run it as a test, so the fence holds for agents as well as people.

    owner_check.py ROOT --token '\\.cut$' --token '^merged$' --owner app/state.py [--owner ...]
                   [--include-tests] [--glob '**/*.py']

A token is a regex matched against every string literal (and f-string piece) in Python source.
Exit 0: only owners spell the state. Exit 1: the list of trespassers. Python 3.8+, stdlib only.
"""
import argparse
import ast
import re
import sys
from pathlib import Path


def literals(tree):
    """Every string constant in the tree, with its line."""
    for node in ast.walk(tree):
        if isinstance(node, ast.Constant) and isinstance(node.value, str):
            yield node.lineno, node.value


def trespassers(root, tokens, owners, include_tests, pattern):
    found = []
    for path in sorted(root.glob(pattern)):
        rel = path.relative_to(root).as_posix()
        if rel in owners or any(part.startswith(".") for part in path.relative_to(root).parts):
            continue
        if not include_tests and (path.name.startswith("test_") or "/tests/" in f"/{rel}"):
            continue
        try:
            tree = ast.parse(path.read_bytes(), rel)
        except (SyntaxError, ValueError) as err:
            found.append(f"{rel}: cannot parse ({err})")
            continue
        for line, text in sorted(literals(tree)):
            for token in tokens:
                if token.search(text):
                    found.append(f"{rel}:{line}: {text!r} matches {token.pattern!r}")
    return found


def main(argv=None):
    ap = argparse.ArgumentParser(description=__doc__.splitlines()[0])
    ap.add_argument("root", type=Path)
    ap.add_argument("--token", action="append", required=True, help="regex for a string that spells the state")
    ap.add_argument("--owner", action="append", required=True, help="path (relative to root) allowed to spell it")
    ap.add_argument("--include-tests", action="store_true", help="also fence test files")
    ap.add_argument("--glob", default="**/*.py")
    a = ap.parse_args(argv)
    root = a.root.resolve()
    missing = [o for o in a.owner if not (root / o).is_file()]
    if missing:
        sys.exit(f"owner_check: no such owner file: {', '.join(missing)}")
    found = trespassers(root, [re.compile(t) for t in a.token], set(a.owner), a.include_tests, a.glob)
    for line in found:
        print(line)
    print(f"owner_check: {len(found)} mention(s) outside {', '.join(a.owner)}", file=sys.stderr)
    return 1 if found else 0


if __name__ == "__main__":
    sys.exit(main())
