#!/bin/bash
# Run from the repository root. Both builds use the same optimizing compiler.
set -euo pipefail
swiftc --version
bin="$(mktemp -d)"
trap 'rm -f "$bin/baseline" "$bin/current"; rmdir "$bin"' EXIT

# The old package imports os unconditionally. Omit only that import and its
# Logger extension to benchmark the original print implementation on Linux.
git show 2.1.1:Sources/Table/Table.swift |
  sed -e '/^import os$/d' -e '/^\/\/ MARK: - Logger Extension/,$d' |
  swiftc -O -whole-module-optimization -parse-as-library - Benchmarks/Measure.swift -o "$bin/baseline"
swiftc -O -whole-module-optimization -parse-as-library -D TABLE_CURRENT \
  Sources/Table/*.swift Benchmarks/Measure.swift -o "$bin/current"

# Only the metrics go to stderr. Discard the table bytes without a terminal.
echo "2.1.1"
"$bin/baseline" > /dev/null
echo "Current checkout"
"$bin/current" > /dev/null
