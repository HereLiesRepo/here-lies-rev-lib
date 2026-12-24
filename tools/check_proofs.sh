#!/bin/sh
# check_proofs.sh [--root DIR] [--selftest]: every claimed row is bound to the bytes it names and to a proof of those
# bytes. Two ledgers, one rule: records/RECORDS.tsv with records/PROOFS.tsv, and records/REPAIRED.tsv (circuits that
# replace withdrawn ones) with records/REPAIRED_PROOFS.tsv. For each claimed row:
#   - the circuit file exists, and its gate count and cost, recounted by verifier/revverify.c, are the ledger's;
#   - its cost is strictly below the published bar in the row;
#   - exactly one proof row names the file, with the file's SHA-256, the row's check and the row's reference;
#   - the reference's SHA-256 is the one the specification audit bound (paper-evidence/current-182-disposition.tsv);
#   - an exhaustive check says EQUAL_EVERY_INPUT, and a SAT check says UNSAT_DRAT_VERIFIED (a solver's exit code alone
#     is not a certificate), under a full obligation hash.
# A repaired row must also replace a row that RECORDS.tsv withdrew. This reads the results of tools/verify_all.sh; it
# does not run a solver. Prior work: the fail() idiom and control layout of tools/check_paper.sh (93a66c48ab3b), the
# result columns of tools/verify_all.sh.
set -eu
LC_ALL=C; export LC_ALL
root=.; mode=check
while [ "$#" -gt 0 ]; do
  case "$1" in
    --root) root=$2; shift 2;;
    --selftest) mode=selftest; shift;;
    *) echo "usage: $0 [--root DIR] [--selftest]" >&2; exit 2;;
  esac
done
script=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)/$(basename -- "$0")
root=$(CDPATH= cd -- "$root" && pwd)
tmp=$(mktemp -d); trap 'rm -rf "$tmp"' EXIT HUP INT TERM
fail() { echo "proof gate: $*" >&2; exit 1; }
tab=$(printf '\t')

ledger() { # LEDGER PROOFS
  awk -F'\t' 'NR>1 && $10=="yes"' "$1" > "$tmp/rows"
  [ -s "$tmp/rows" ] || fail "$1 claims nothing"
  cut -f7 "$tmp/rows" | while IFS= read -r f; do
    [ -f "$f" ] || fail "missing circuit $f"
    printf '%s\t%s\t%s\n' "$f" "$(sha256sum "$f" | cut -c1-64)" \
      "$("$tmp/rv" stat "$f" | sed -n 's/.*gates=\([0-9]*\) qc=\([0-9]*\) .*/\1\t\2/p')"
  done > "$tmp/files" || exit 1
  awk -F'\t' '
    function no(m) { print m; bad = 1; exit 1 }
    FILENAME==ARGV[1] { sha[$1] = $2; gates[$1] = $3; qc[$1] = $4; next }
    FILENAME==ARGV[2] { if (FNR > 1) refsha[$1] = $3; next }
    FILENAME==ARGV[3] { if (FNR > 1) { n[$3]++; psha[$3] = $4; chk[$3] = $5; v[$3] = $6; ref[$3] = $8; rsha[$3] = $9; ob[$3] = $13 } next }
    { f = $7
      if (gates[f] == "" || $6 != gates[f] || $5 != qc[f]) no(f ": ledger says " $6 " gates, cost " $5 "; the file has " gates[f] ", " qc[f])
      if ($5 + 0 >= $3 + 0) no(f ": cost " $5 " is not below the published " $3)
      if (n[f] != 1) no(f ": " n[f] + 0 " proof rows, want 1")
      if (psha[f] != sha[f]) no(f ": the proof is of other bytes")
      if (chk[f] != $9) no(f ": proved as " chk[f] ", claimed as " $9)
      if (ref[f] != $8) no(f ": proved against " ref[f] ", claimed against " $8)
      if (refsha[$8] == "" || rsha[f] != refsha[$8]) no(f ": the reference bytes are not the audited ones")
      want = $9 ~ /^exact_sat/ ? "UNSAT_DRAT_VERIFIED" : "EQUAL_EVERY_INPUT"
      if (v[f] != want) no(f ": verdict " v[f] ", want " want)
      if (length(ob[f]) != 64) no(f ": no obligation hash") }
    END { if (bad) exit 1 }' "$tmp/files" "$D" "$2" "$tmp/rows" > "$tmp/why" || fail "$(cat "$tmp/why")"
  wc -l < "$tmp/rows" | tr -d ' '
}

check() {
  cd "$1"; D=records/paper-evidence/current-182-disposition.tsv
  cc -std=c11 -O2 -o "$tmp/rv" verifier/revverify.c || fail 'the verifier does not build'
  a=$(ledger records/RECORDS.tsv records/PROOFS.tsv) || exit 1
  b=$(ledger records/REPAIRED.tsv records/REPAIRED_PROOFS.tsv) || exit 1
  awk -F'\t' 'NR==FNR { if ($10 == "no:required-output-counterexample") w[$8] = 1; next }
    FNR > 1 && !($8 in w) { print $8; exit 1 }' records/RECORDS.tsv records/REPAIRED.tsv > "$tmp/why" ||
    fail "$(cat "$tmp/why") is listed as repaired but was never withdrawn"
  # the text says the same number
  grep -q "^repaired=$b\$" README.md || fail "README.md does not carry repaired=$b"
  echo "proof gate: PASS ($a records and $b repaired circuits, each bound to its bytes, reference and proof)"
}

if [ "$mode" = selftest ]; then
  sh "$script" --root "$root"
  control() { # NAME WANT COMMAND: the command breaks one thing in a copy; the gate must refuse it for that reason
    d=$tmp/c/$1; mkdir -p "$d/records/paper-evidence" "$d/verifier"
    cp "$root/README.md" "$d/"; cp "$root/verifier/revverify.c" "$d/verifier/"; cp "$root"/records/*.tsv "$d/records/"
    cp -r "$root/records/circuits" "$root/records/repaired" "$root/records/cc-by-nc-sa" "$d/records/"
    cp "$root/records/paper-evidence/current-182-disposition.tsv" "$d/records/paper-evidence/"
    ( cd "$d" && eval "$3" )
    if sh "$script" --root "$d" > "$tmp/log" 2>&1; then fail "negative control accepted: $1"; fi
    grep -q -F "$2" "$tmp/log" || fail "negative control $1 was refused for another reason: $(head -1 "$tmp/log")"
    printf 'negative control refused: %s (%s)\n' "$1" "$(head -1 "$tmp/log")"; rm -rf "$d"
  }
  edit() { sed "$1" "$2" > e && mv e "$2"; }
  c=records/circuits/cordic_218.real
  control changed-comment 'the proof is of other bytes' "echo '# edited' >> $c"
  control changed-gates 'the file has' "edit '/^t2/d' $c"
  control dropped-proof '0 proof rows' "grep -v cordic_218 records/PROOFS.tsv > e; mv e records/PROOFS.tsv"
  control doubled-proof '2 proof rows' "grep cordic_218 records/PROOFS.tsv > e; cat e >> records/PROOFS.tsv"
  control uncertified-solver 'want UNSAT_DRAT_VERIFIED' "edit 's/UNSAT_DRAT_VERIFIED/UNSAT_EQUAL/' records/REPAIRED_PROOFS.tsv"
  control other-reading 'proved as exact_intended' "edit '/cordic_218/s/exact_intended/exact/' records/RECORDS.tsv"
  control other-reference 'not the audited ones' "edit '/^cordic_218/s/\t[0-9a-f]\{64\}\t/\t0\t/' records/paper-evidence/current-182-disposition.tsv"
  control not-cheaper 'is not below the published' "edit '/cordic_218/s/\t349522\t/\t1778\t/' records/RECORDS.tsv"
  control never-withdrawn 'was never withdrawn' "edit '/lu_327/s/no:required-output-counterexample/no:sampled/' records/RECORDS.tsv"
  control wrong-count 'does not carry repaired=' "edit 's/^repaired=/repaired=9/' README.md"
  echo 'proof gate selftest: PASS'; exit 0
fi
check "$root"
