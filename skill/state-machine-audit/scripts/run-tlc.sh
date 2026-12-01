#!/usr/bin/env bash
# Model-check a TLA+ spec with TLC.
#   run-tlc.sh Spec.tla [Config.cfg]
# Needs Java 11+ (`java` on PATH, or JAVA=/path/to/java). Fetches the official tla2tools.jar once
# into ${TLA_CACHE:-~/.cache/tla} (override the release with TLA_VERSION). Exit 0 = every rule held;
# exit 12/13 = a rule broke and TLC printed the path that breaks it, step by step.
set -euo pipefail

spec=${1:?usage: run-tlc.sh Spec.tla [Config.cfg]}
cfg=${2:-${spec%.tla}.cfg}
version=${TLA_VERSION:-v1.8.0}
cache=${TLA_CACHE:-$HOME/.cache/tla}
jar=$cache/tla2tools-$version.jar
java=${JAVA:-java}

if ! "$java" -version >/dev/null 2>&1; then
  echo "run-tlc: no working Java. Install a JRE 11+ (e.g. brew install --cask temurin, apt install default-jre)," >&2
  echo "         or point JAVA at a portable one: JAVA=/path/to/bin/java $0 $*" >&2
  exit 2
fi
if [ ! -s "$jar" ]; then
  mkdir -p "$cache"
  echo "run-tlc: fetching tla2tools.jar $version from github.com/tlaplus/tlaplus" >&2
  curl -fsSL -o "$jar.part" "https://github.com/tlaplus/tlaplus/releases/download/$version/tla2tools.jar"
  mv "$jar.part" "$jar"
fi

# TLC writes its state files next to the spec; keep them in a throwaway folder instead.
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT
cd "$(dirname "$spec")"
# -deadlock: finished work (merged, deleted) is allowed to stop; we check rules, not "always busy".
code=0
"$java" -XX:+UseParallelGC -cp "$jar" tlc2.TLC -workers auto -deadlock -noGenerateSpecTE \
  -metadir "$work" -config "$(basename "$cfg")" "$(basename "$spec")" || code=$?
exit "$code"
