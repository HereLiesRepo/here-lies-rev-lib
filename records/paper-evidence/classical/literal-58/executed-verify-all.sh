#!/bin/sh
# verify_all.sh REVLIB_DIR [SAT_SOLVER] [OUT.tsv] [DRAT_TRIM]: re-check every claimed record with the public verifier alone.
#   REVLIB_DIR: a directory holding RevLib's .real files (records/RECORDS.tsv column 8 names the reference for each row).
#   SAT_SOLVER: any DIMACS solver that exits 20 on UNSAT and writes a DRAT proof to its second argument (kissat, cadical);
#   without one the SAT rows are skipped.
#   DRAT_TRIM: drat-trim. Given, a SAT row passes only as UNSAT_DRAT_VERIFIED, when drat-trim verifies the solver's proof
#   of the miter; without it a SAT row reports UNSAT_EQUAL, which is the solver's exit code and not a checked certificate.
#   Environment: VERIFY_JOBS (parallel checks, default 1), VERIFY_SAT_TIMEOUT (seconds per SAT proof, default none; a proof
#   that runs out is UNDECIDED, never passed).
# Each row is checked as labelled in column 9: exact -> equal on every input (strict garbage reading); exact_intended ->
# the same under the intended reading; exact_sat / exact_sat_intended -> the verifier's SAT miter under that reading is
# UNSAT. The result has one row per claimed record, in RECORDS.tsv order, and names everything the verdict depends on:
# the record file's SHA-256, the reference's name and SHA-256, the verifier identity (SHA-256 of the compiled verifier
# binary, of revverify.c, of the build command, of the compiler's version line and of REVVERIFY_MUTANT's presence and
# value), and the SAT solver and drat-trim
# binary identities. The obligation is the SHA-256 of those identities plus the check mode. Rerunning with the same OUT
# reuses a decided row only when its obligation is identical; an old row without an obligation is checked again. Each
# decided row is appended to OUT.partial as it finishes, so a killed run resumes where it stopped. Missing candidate and
# reference files are reported distinctly instead of being skipped.
# Builds on the DRAT gate of 87fd792bce53b4759aa8e9c1be191382541d734a and the file-and-bytes result cache of
# 259322a451224b8cad02f564b1efd05c34f6f686 (REVLIB-PROOF-IDENTITY-RECOVERY-20261023 extends that key to the obligation).
set -u
sha() { sha256sum "$1" | cut -c1-64; }
tool_id() {
  p=$(command -v "$1" 2>/dev/null) && [ -f "$p" ] && sha "$p" || printf unknown
}
if [ "${1:-}" = --one ]; then   # internal: one row (V REF SAT TMP in the environment), run in parallel by the main mode
  shift; idx=$1; fn=$2; key=$3; file=$4; h=$5; chk=$6; ref=$7; rh=$8; vid=$9; shift 9
  sid=$1; did=$2; ob=$3; s0=$(date +%s); iv=; case "$chk" in *intended) iv=--intended;; esac
  if [ "$h" = absent ]; then v=MISSING_CANDIDATE
  elif [ "$rh" = absent ]; then v=MISSING_REFERENCE
  else case "$chk" in
    exact|exact_intended) r=$($V $iv equiv "$REF/$ref" "$file" 2>&1 | tail -1); case "$r" in *=yes) v=EQUAL_EVERY_INPUT;; *) v="FAILED:$r";; esac ;;
    exact_sat|exact_sat_intended)
      if [ -z "$SAT" ]; then v=SKIPPED_NO_SOLVER
      else c=$TMP/m.$idx.cnf; p=; [ -n "$DRAT" ] && p=$TMP/m.$idx.drat
           $V $iv miter "$REF/$ref" "$file" "$c" > /dev/null 2>&1 && {
             if [ -n "${VERIFY_SAT_TIMEOUT:-}" ]; then
               if [ -n "$DRAT" ]; then timeout "$VERIFY_SAT_TIMEOUT" python3 /workspace/scratch/revlib-paper-repair-20261023/proof-search/literal-survivors-58/proof_tool_runner.py kissat -q "$c" "$p" > /dev/null 2>&1; else timeout "$VERIFY_SAT_TIMEOUT" python3 /workspace/scratch/revlib-paper-repair-20261023/proof-search/literal-survivors-58/proof_tool_runner.py kissat -q "$c" > /dev/null 2>&1; fi
             else
               if [ -n "$DRAT" ]; then python3 /workspace/scratch/revlib-paper-repair-20261023/proof-search/literal-survivors-58/proof_tool_runner.py kissat -q "$c" "$p" > /dev/null 2>&1; else python3 /workspace/scratch/revlib-paper-repair-20261023/proof-search/literal-survivors-58/proof_tool_runner.py kissat -q "$c" > /dev/null 2>&1; fi
             fi
             e=$?
           } || e=-1
           case $e in 20) v=UNSAT_EQUAL
                 # with a proof checker, UNSAT counts only when drat-trim verifies the solver's proof; the exit code alone is not a certificate
                 if [ -n "$DRAT" ]; then d=$(python3 /workspace/scratch/revlib-paper-repair-20261023/proof-search/literal-survivors-58/proof_tool_runner.py drat "$c" "$p" 2>&1 | tr -d '\r' | grep '^s ' | tail -1); [ "$d" = "s VERIFIED" ] && v=UNSAT_DRAT_VERIFIED || v="DRAT_FAILED:${d:-no verdict}"; fi ;;
             10) v=SAT_DIFFERENT;; *) v="UNDECIDED:$e";; esac; :; fi ;;
    *) v=SKIPPED_NOT_EXACT ;;
  esac; fi
  printf '%s\t%s\t%s\t%s\t%s\t%s\t%s\t%s\t%s\t%s\t%s\t%s\t%s\n' \
    "$fn" "$key" "$file" "$h" "$chk" "$v" "$(( $(date +%s)-s0 ))" "$ref" "$rh" "$vid" "$sid" "$did" "$ob" > "$TMP/r.$idx"
  case "$v" in EQUAL_EVERY_INPUT|UNSAT_EQUAL|UNSAT_DRAT_VERIFIED|SAT_DIFFERENT|FAILED*) [ -n "${PARTIAL:-}" ] && cat "$TMP/r.$idx" >> "$PARTIAL";; esac
  exit 0
fi
REF=$1; SAT=${2:-}; OUT=${3:-/dev/stdout}; DRAT=${4:-}; cd "$(dirname "$0")/.."
V=/workspace/scratch/revlib-paper-repair-20261023/proof-search/literal-survivors-58/tmp/revverify.$$; build='cc -std=c11 -O2'; $build -o "$V" verifier/revverify.c || exit 2
TMP=/workspace/scratch/revlib-paper-repair-20261023/proof-search/literal-survivors-58/tmp/verify_all.$$; mkdir -p "$TMP"
# REVVERIFY_MUTANT is read at run time by the verifier (any value, even empty, turns on a broken encoder), so its presence
# and value belong to the identity: a mutant run's rows cannot be reused by a clean run, or the reverse
if [ "${REVVERIFY_MUTANT+x}" = x ]; then mut="set:$REVVERIFY_MUTANT"; else mut=unset; fi
vid=$(printf '%s\n%s\n%s\n%s\nmutant=%s\n' "$(sha "$V")" "$(sha verifier/revverify.c)" "$build" "$(cc --version 2>&1 | head -1)" "$mut" | sha256sum | cut -c1-64)
sid=none; [ -n "$SAT" ] && sid=$(tool_id "$SAT")
did=none; [ -n "$DRAT" ] && did=$(tool_id "$DRAT")
: > "$TMP/done"
PARTIAL=; [ "$OUT" != /dev/stdout ] && PARTIAL="$OUT.partial"
for f in "$OUT" "$PARTIAL"; do
  [ -n "$f" ] && [ -f "$f" ] && [ "$f" != /dev/stdout ] &&
    awk -F'\t' '$1!="function" && NF>=13 && $13!="" && ($6=="EQUAL_EVERY_INPUT" || $6=="UNSAT_EQUAL" || $6=="UNSAT_DRAT_VERIFIED" || $6=="SAT_DIFFERENT" || $6 ~ /^FAILED/) {print $13 "\t" $6 "\t" $7}' "$f" >> "$TMP/done"
done
export V REF SAT DRAT TMP PARTIAL
tail -n +2 records/RECORDS.tsv | awk -F'\t' '$10=="yes" {print NR "\t" $0}' | while IFS="$(printf '\t')" read idx fn key pq psrc oq og file ref chk cl; do
  if [ -f "$file" ]; then h=$(sha "$file"); else h=absent; fi
  if [ -f "$REF/$ref" ]; then rh=$(sha "$REF/$ref"); else rh=absent; fi
  case "$chk" in exact_sat*) s=$sid; d=$did;; *) s=none; d=none;; esac
  ob=$(printf '%s\t%s\t%s\t%s\t%s\t%s\t%s\n' "$h" "$ref" "$rh" "$chk" "$vid" "$s" "$d" | sha256sum | cut -c1-64)
  cached=; case "$h$rh$s$d" in *absent*|*unknown*) ;; *) cached=$(awk -F'\t' -v o="$ob" '$1==o {print $2 "\t" $3; exit}' "$TMP/done");; esac
  if [ -n "$cached" ]; then
    printf '%s\t%s\t%s\t%s\t%s\t%s\t%s\t%s\t%s\t%s\t%s\t%s\n' "$fn" "$key" "$file" "$h" "$chk" "$cached" "$ref" "$rh" "$vid" "$s" "$d" "$ob" > "$TMP/r.$idx"
  else
    printf '%s\t%s\t%s\t%s\t%s\t%s\t%s\t%s\t%s\t%s\t%s\t%s\n' "$idx" "$fn" "$key" "$file" "$h" "$chk" "$ref" "$rh" "$vid" "$s" "$d" "$ob"
  fi
done > "$TMP/todo"
SELF="$(pwd)/tools/verify_all.sh"
while IFS="$(printf '\t')" read idx fn key file h chk ref rh vid2 s d ob; do
  printf '%s\0' "$idx" "$fn" "$key" "$file" "$h" "$chk" "$ref" "$rh" "$vid2" "$s" "$d" "$ob"
done < "$TMP/todo" | xargs -0 -r -n 12 -P "${VERIFY_JOBS:-1}" sh "$SELF" --one
n=$(tail -n +2 records/RECORDS.tsv | awk -F'\t' '$10=="yes"' | wc -l); got=0
for f in "$TMP"/r.*; do [ -f "$f" ] && got=$((got+1)); done
{ printf 'function\tlines_constants_garbage\tfile\tsha256\tcheck\tverdict\tseconds\treference\treference_sha256\tverifier\tsolver\tdrat_trim\tobligation\n'
  for f in "$TMP"/r.*; do [ -f "$f" ] && printf '%s\n' "${f##*/r.}"; done | sort -n | while read i; do cat "$TMP/r.$i"; done
} > "$TMP/out"
[ "$got" = "$n" ] || { echo "verify_all: $got results for $n claimed rows" >&2; rm -f "$V"; exit 3; }
[ "$OUT" = /dev/stdout ] && cat "$TMP/out" || { cp "$TMP/out" "$OUT"; rm -f "$PARTIAL"; awk -F'\t' 'NR>1{print $6}' "$OUT" | sed 's/:.*//' | sort | uniq -c; }
rm -f "$V"
