#!/bin/sh
# Replay the exact upstream comparisons. No phase/ancilla relaxation options.
set -eu
[ "$#" -eq 2 ] || { echo 'usage: replay.sh FEYNVER_EXECUTABLE NEW_OUTPUT_DIRECTORY' >&2; exit 2; }
ver=$(command -v "$1")
case "$ver" in /*) ;; *) ver="$(pwd)/$ver";; esac
mkdir "$2"
out=$(cd "$2" && pwd)
cd "$(dirname "$0")"
sha256sum "$ver" > "$out/tool.sha256"
printf 'case\tverdict\n' > "$out/results.tsv"
for n in 7 8 9 10; do
    "$ver" "inputs/gf$n-reference-all-wires.qc" "inputs/gf$n-candidate-all-wires.qc" > "$out/gf$n.log" 2>&1
    grep -q '^Equal (took ' "$out/gf$n.log" || { echo "GF$n did not prove equality" >&2; exit 1; }
    printf 'gf%s\tEqual\n' "$n" >> "$out/results.tsv"
    "$ver" "inputs/gf$n-reference-all-wires.qc" "inputs/gf$n-candidate-dropT.qc" > "$out/dropT$n.log" 2>&1
    if grep -q '^Equal (took ' "$out/dropT$n.log"; then echo "GF$n deletion control falsely accepted" >&2; exit 1; fi
    if grep -q '^Not equal (took ' "$out/dropT$n.log"; then verdict='Not equal'
    elif grep -q '^Inconclusive (took ' "$out/dropT$n.log"; then verdict=Inconclusive
    else echo "GF$n deletion control produced no recognized verdict" >&2; exit 1; fi
    printf 'dropT%s\t%s\n' "$n" "$verdict" >> "$out/results.tsv"
done
