#!/bin/sh
# test_verify_all_identity.sh [VERIFY_ALL]: controls for tools/verify_all.sh's proof cache and DRAT gate. Each runs on a
# throwaway repository layout with one-bit circuits: the candidate is identity, while references are identity and NOT.
# It covers changed references, duplicate candidates, sequential/parallel order (including more than ten rows, numeric
# order), verifier/source/build/mode identity, REVVERIFY_MUTANT presence and value, solver and drat-trim identity,
# partial-run resume, a run killed partway (its decided rows in OUT.partial are reused, and the solver is not re-run
# for them), a short result that exits 3 and writes no OUT, missing inputs, and rejection of exit-20 with an empty proof.
# Last, the literal reading: what it excuses, what it still compares, and that a candidate cannot change the contract.
set -u
here=$(cd "$(dirname "$0")/.." && pwd); VA=${1:-$here/tools/verify_all.sh}
d=$(mktemp -d); trap 'rm -rf "$d"' EXIT
mkdir -p "$d/repo/tools" "$d/repo/verifier" "$d/repo/records/circuits" "$d/ref"
cp "$VA" "$d/repo/tools/verify_all.sh"; cp "$here/verifier/revverify.c" "$d/repo/verifier/revverify.c"
hdr='.version 1.0\n.numvars 1\n.variables a\n.inputs a\n.outputs a\n.constants -\n.garbage -\n.begin\n'
printf "${hdr}.end\n" > "$d/repo/records/circuits/c.real"
printf "${hdr}.end\n" > "$d/ref/id.real"; printf "${hdr}t1 a\n.end\n" > "$d/ref/not.real"
printf '#!/bin/sh\n[ -n "${3:-}" ] && printf proof > "$3"\nexit 20\n' > "$d/solver1"
printf '#!/bin/sh\n# another build\n[ -n "${3:-}" ] && printf proof > "$3"\nexit 20\n' > "$d/solver2"
printf '#!/bin/sh\nexit 20\n' > "$d/solver-empty"
printf '#!/bin/sh\n[ -s "$2" ] && echo "s VERIFIED" || echo "s INVALID"\n' > "$d/drat1"
printf '#!/bin/sh\n# another checker build\n[ -s "$2" ] && echo "s VERIFIED" || echo "s INVALID"\n' > "$d/drat2"
chmod +x "$d/solver1" "$d/solver2" "$d/solver-empty" "$d/drat1" "$d/drat2"
H='function\tlines_constants_garbage\tbest_published_qc\tbest_published_source\tours_qc\tours_gates\tours_file\trevlib_reference\tverified\tclaimed\n'
row() { printf '%s\t1_0_0\t1\trevlib:%s\t0\t0\trecords/circuits/c.real\t%s\t%s\tyes\n' "$1" "$2" "$2" "$3"; }
recs() { { printf "$H"; for r in "$@"; do row $r; done; } > "$d/repo/records/RECORDS.tsv"; }
va() { VERIFY_JOBS=${J:-1} sh "$d/repo/tools/verify_all.sh" "$d/ref" "${S:-}" "$1" "${D:-}" > /dev/null 2>&1; }
verdicts() { awk -F'\t' 'NR>1 {sub(/:.*/, "", $6); print $1 "=" $6}' "$1" | tr '\n' ' '; }
fails=0; checks=0
check() {
  checks=$((checks+1))
  if [ "$2" = "$3" ]; then echo "  ok   $1: $2"; else echo "  FAIL $1: got '$2' want '$3'"; fails=$((fails+1)); fi
}

# A cached pass is invalid after a reference changes; the resumed and clean results agree.
cp "$d/ref/id.real" "$d/ref/r.real"; recs "f r.real exact"; rm -f "$d/o.tsv"
va "$d/o.tsv"; check "resume first" "$(verdicts "$d/o.tsv")" "f=EQUAL_EVERY_INPUT "
cp "$d/ref/not.real" "$d/ref/r.real"; va "$d/o.tsv"; check "resume after reference change" "$(verdicts "$d/o.tsv")" "f=FAILED "
rm -f "$d/o2.tsv"; va "$d/o2.tsv"; check "resume clean run" "$(verdicts "$d/o2.tsv")" "f=FAILED "

# One candidate checked against two references retains both records in both orders and both job widths.
for J in 1 4; do
  recs "f1 id.real exact" "f2 not.real exact"; rm -f "$d/o.tsv"; va "$d/o.tsv"
  check "two J=$J" "$(verdicts "$d/o.tsv")" "f1=EQUAL_EVERY_INPUT f2=FAILED "
  recs "f2 not.real exact" "f1 id.real exact"; va "$d/o.tsv"
  check "two reversed J=$J resumed" "$(verdicts "$d/o.tsv")" "f2=FAILED f1=EQUAL_EVERY_INPUT "
done; J=1

# Plant a verdict in a cached row. An identical obligation reuses it; every changed identity rechecks it.
plant() { awk -F'\t' 'BEGIN{OFS="\t"} NR>1 {$6="FAILED:planted"} {print}' "$d/o.tsv" > "$d/p.tsv" && mv "$d/p.tsv" "$d/o.tsv"; }
recs "f id.real exact"; rm -f "$d/o.tsv"; va "$d/o.tsv"; plant; va "$d/o.tsv"
check "reuse unchanged" "$(verdicts "$d/o.tsv")" "f=FAILED "
plant; printf '\n/* rebuilt */\n' >> "$d/repo/verifier/revverify.c"; va "$d/o.tsv"
check "reuse verifier changed" "$(verdicts "$d/o.tsv")" "f=EQUAL_EVERY_INPUT "
plant; recs "f id.real exact_intended"; va "$d/o.tsv"
check "reuse mode changed" "$(verdicts "$d/o.tsv")" "f=EQUAL_EVERY_INPUT "
plant; printf "${hdr}t1 a\nt1 a\n.end\n" > "$d/ref/id.real"; va "$d/o.tsv"
check "reuse reference changed" "$(verdicts "$d/o.tsv")" "f=EQUAL_EVERY_INPUT "
S=$d/solver1; recs "f id.real exact_sat"; va "$d/o.tsv"; plant; va "$d/o.tsv"
check "reuse sat unchanged" "$(verdicts "$d/o.tsv")" "f=FAILED "
S=$d/solver2; va "$d/o.tsv"; check "reuse solver changed" "$(verdicts "$d/o.tsv")" "f=UNSAT_EQUAL "; S=
S=no-such-solver-on-path; va "$d/o.tsv"; plant; va "$d/o.tsv"; check "reuse solver unknown" "$(verdicts "$d/o.tsv")" "f=UNDECIDED "; S=
recs "f id.real exact"; rm -f "$d/o.tsv"; va "$d/o.tsv"; plant; va "$d/o.tsv"
check "reuse rebuild, same binary" "$(verdicts "$d/o.tsv")" "f=FAILED "
mkdir -p "$d/bin"; printf '#!/bin/sh\nfor a in "$@"; do [ "$a" = --version ] && exec %s --version; done\nexec %s "$@" -O0\n' "$(command -v cc)" "$(command -v cc)" > "$d/bin/cc"; chmod +x "$d/bin/cc"
plant; PATH="$d/bin:$PATH" va "$d/o.tsv"; check "reuse binary changed" "$(verdicts "$d/o.tsv")" "f=EQUAL_EVERY_INPUT "

# DRAT is part of the obligation. Exit 20 alone cannot pass when proof checking is enabled.
S=$d/solver1; D=$d/drat1; recs "f id.real exact_sat"; rm -f "$d/o.tsv"; va "$d/o.tsv"
check "drat verified" "$(verdicts "$d/o.tsv")" "f=UNSAT_DRAT_VERIFIED "
plant; va "$d/o.tsv"; check "reuse drat unchanged" "$(verdicts "$d/o.tsv")" "f=FAILED "
D=$d/drat2; va "$d/o.tsv"; check "reuse drat changed" "$(verdicts "$d/o.tsv")" "f=UNSAT_DRAT_VERIFIED "
S=$d/solver-empty; D=$d/drat1; rm -f "$d/o.tsv"; va "$d/o.tsv"
check "drat rejects empty proof" "$(verdicts "$d/o.tsv")" "f=DRAT_FAILED "; S=; D=

# A decided partial row resumes, a no-work rerun is complete, and missing inputs are distinct.
recs "f id.real exact"; rm -f "$d/o.tsv"; va "$d/o.tsv"; awk -F'\t' 'BEGIN{OFS="\t"} NR>1 {$6="FAILED:planted"; print}' "$d/o.tsv" > "$d/o.tsv.partial"; rm -f "$d/o.tsv"
va "$d/o.tsv"; check "resume from partial" "$(verdicts "$d/o.tsv") $([ -e "$d/o.tsv.partial" ] && echo left || echo gone)" "f=FAILED  gone"
recs "f1 id.real exact" "f2 not.real exact"; rm -f "$d/o.tsv"; va "$d/o.tsv"; va "$d/o.tsv"; r=$?
check "nowork exit and rows" "$r $(verdicts "$d/o.tsv")" "0 f1=EQUAL_EVERY_INPUT f2=FAILED "
recs "f1 id.real exact" "f2 gone.real exact"; va "$d/o.tsv"
check "missing reference" "$(verdicts "$d/o.tsv")" "f1=EQUAL_EVERY_INPUT f2=MISSING_REFERENCE "
mv "$d/repo/records/circuits/c.real" "$d/c.real"; va "$d/o.tsv"
check "missing candidate" "$(verdicts "$d/o.tsv")" "f1=MISSING_CANDIDATE f2=MISSING_CANDIDATE "

# A solver test double. CALLS logs the CNF of every proof it is asked for. With KILLFILE present, from call number
# $(cat KILLFILE) on it kills its worker before any row is written (and with KILLMAIN also the run, then removes TMP).
cat > "$d/solver-log" <<'EOF'
#!/bin/sh
echo "${2##*/}" >> "$CALLS"
n=$(wc -l < "$CALLS" | tr -d ' ')
if [ -f "$KILLFILE" ] && [ "$n" -ge "$(cat "$KILLFILE")" ]; then
  if [ -f "$KILLMAIN" ]; then kill -TERM "${TMP##*.}"; kill -TERM "$PPID"; rm -rf "$TMP" "$V"; exit 1; fi
  kill -TERM "$PPID"; exit 1
fi
[ -n "${3:-}" ] && printf proof > "$3"
exit 20
EOF
chmod +x "$d/solver-log"; export CALLS=$d/calls KILLFILE=$d/killfile KILLMAIN=$d/killmain
rm -f "$KILLFILE" "$KILLMAIN"

# The rows below need the candidate back: the missing-candidate control above moved it aside.
mv "$d/c.real" "$d/repo/records/circuits/c.real"

# More than ten rows keep RECORDS.tsv order (numeric, not lexical).
{ printf "$H"; i=1; while [ $i -le 11 ]; do row "g$i" id.real exact; i=$((i+1)); done; } > "$d/repo/records/RECORDS.tsv"
rm -f "$d/o.tsv"; va "$d/o.tsv"
check "eleven rows in order" "$(awk -F'\t' 'NR>1 {printf "%s ", $1}' "$d/o.tsv")" "g1 g2 g3 g4 g5 g6 g7 g8 g9 g10 g11 "

# REVVERIFY_MUTANT is read by the verifier outside the binary. A mutant run's decided row must not be reused by a clean run.
S=$d/solver-log; : > "$CALLS"; recs "f id.real exact_sat"; rm -f "$d/o.tsv" "$d/o.tsv.partial"
REVVERIFY_MUTANT=1 VERIFY_JOBS=1 sh "$d/repo/tools/verify_all.sh" "$d/ref" "$S" "$d/o.tsv" "" > /dev/null 2>&1
plant; va "$d/o.tsv"; check "clean rerun after mutant rechecks" "$(verdicts "$d/o.tsv")" "f=UNSAT_EQUAL "
check "clean rerun after mutant solves again" "$(tr '\n' ' ' < "$CALLS")" "m.1.cnf m.1.cnf "
S=; rm -f "$d/o.tsv" "$d/o.tsv.partial"

# A killed run keeps its decided rows in OUT.partial; the rerun reuses them and proves only the rest.
S=$d/solver-log; : > "$CALLS"; echo 2 > "$KILLFILE"; touch "$KILLMAIN"
recs "f1 id.real exact_sat" "f2 not.real exact_sat"; rm -f "$d/o.tsv" "$d/o.tsv.partial"
va "$d/o.tsv"; rm -f "$KILLFILE" "$KILLMAIN"
check "killed run wrote no OUT" "$([ -e "$d/o.tsv" ] && echo yes || echo no)" "no"
check "killed run kept row one in partial" "$(awk -F'\t' '{printf "%s=%s ", $1, $6}' "$d/o.tsv.partial")" "f1=UNSAT_EQUAL "
va "$d/o.tsv"; check "resume verdicts" "$(verdicts "$d/o.tsv")" "f1=UNSAT_EQUAL f2=UNSAT_EQUAL "
check "resume proves only the unfinished row" "$(tr '\n' ' ' < "$CALLS")" "m.1.cnf m.2.cnf m.2.cnf "
S=; rm -f "$d/o.tsv" "$d/o.tsv.partial"

# A worker that dies before writing its row leaves the run short: exit 3, and no OUT.
S=$d/solver-log; : > "$CALLS"; echo 1 > "$KILLFILE"; rm -f "$KILLMAIN"
recs "f id.real exact_sat"; rm -f "$d/o.tsv" "$d/o.tsv.partial"
VERIFY_JOBS=1 sh "$d/repo/tools/verify_all.sh" "$d/ref" "$S" "$d/o.tsv" "" > /dev/null 2>&1; r=$?
rm -f "$KILLFILE"; S=
check "short result exits 3" "$r" "3"
check "short result writes no OUT" "$([ -e "$d/o.tsv" ] && echo yes || echo no)" "no"

# The literal reading (exact_literal): only the reference's own .garbage string excuses a line. Two lines a b, a marked.
lh='.version 1.0\n.numvars 2\n.variables a b\n.inputs a b\n.outputs a g\n.constants --\n.garbage 1-\n.begin\n'
printf "${lh}.end\n" > "$d/ref/lit.real"
printf "${lh}t1 a\n.end\n" > "$d/repo/records/circuits/c.real"   # differs only on the marked line
recs "f lit.real exact_literal" "s lit.real exact"; rm -f "$d/o.tsv"; va "$d/o.tsv"
check "literal excuses the marked line, strict does not" "$(verdicts "$d/o.tsv")" "f=EQUAL_EVERY_INPUT s=FAILED "
printf "${lh}t1 b\n.end\n" > "$d/repo/records/circuits/c.real"   # wrong on the kept line, which is named g
recs "f lit.real exact_literal"; rm -f "$d/o.tsv"; va "$d/o.tsv"
check "literal compares a kept output named g" "$(verdicts "$d/o.tsv")" "f=FAILED "
printf "${lh}.end\n" | sed 's/^.garbage 1-/.garbage 11/' > "$d/repo/records/circuits/c.real"
printf 't1 b\n' | sed -i '/^.begin/r /dev/stdin' "$d/repo/records/circuits/c.real"
rm -f "$d/o.tsv"; va "$d/o.tsv"; check "a candidate cannot widen the mask" "$(verdicts "$d/o.tsv")" "f=FAILED "
printf "${lh}.end\n" | sed 's/^.constants --/.constants 0-/' > "$d/repo/records/circuits/c.real"
rm -f "$d/o.tsv"; va "$d/o.tsv"; check "a candidate cannot fix an input" "$(awk -F'\t' 'NR>1{print $6}' "$d/o.tsv")" "FAILED:declarations"
printf "${lh}.end\n" > "$d/repo/records/circuits/c.real"; rm -f "$d/o.tsv"; va "$d/o.tsv"; plant
sed 's/"g" : "o" i/"g" : "p" i/' "$d/repo/tools/verify_all.sh" > "$d/v2" && cp "$d/v2" "$d/repo/tools/verify_all.sh"
va "$d/o.tsv"; check "literal reading changed rechecks" "$(verdicts "$d/o.tsv")" "f=EQUAL_EVERY_INPUT "
cp "$VA" "$d/repo/tools/verify_all.sh"
# another ledger, and a ledger that is not there
{ printf "$H"; row other lit.real exact_literal; } > "$d/repo/records/OTHER.tsv"; rm -f "$d/o.tsv"
VERIFY_RECORDS=records/OTHER.tsv sh "$d/repo/tools/verify_all.sh" "$d/ref" "" "$d/o.tsv" > /dev/null 2>&1
check "a second ledger is read" "$(verdicts "$d/o.tsv")" "other=EQUAL_EVERY_INPUT "
VERIFY_RECORDS=records/ABSENT.tsv sh "$d/repo/tools/verify_all.sh" "$d/ref" "" "$d/o.tsv" > /dev/null 2>&1; r=$?
check "a missing ledger exits 2" "$r" "2"

[ "$fails" = 0 ] && echo "verify_all identity: all $checks controls hold" || echo "verify_all identity: $fails of $checks controls failed"
[ "$fails" = 0 ]
