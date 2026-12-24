#!/bin/sh
# Generate records/README.md from the public record and scope ledgers.
set -eu
LC_ALL=C; export LC_ALL
records=records/RECORDS.tsv
scope=records/paper-evidence/current-182-disposition.tsv
tmp=$(mktemp -d); trap 'rm -rf "$tmp"' EXIT HUP INT TERM
fail() { echo "records README: $*" >&2; exit 1; }
test -f "$records" || fail "missing $records"
test -f "$scope" || fail "missing $scope"
awk -F '\t' -v out="$tmp/joined.tsv" '
BEGIN {OFS="\t"}
FNR==1 {
  delete c
  for(i=1;i<=NF;i++) {if($i in c){print "duplicate column " $i > "/dev/stderr"; exit 1} c[$i]=i}
  if(FILENAME==ARGV[1]) split("reference ours_file candidate_sha256 original_selected_mode proof_status disposition",a," ")
  else split("function lines_constants_garbage best_published_qc best_published_source ours_qc ours_gates ours_file revlib_reference verified claimed",a," ")
  for(i in a) if(!(a[i] in c)){print "missing column " a[i] > "/dev/stderr"; exit 1}
  next
}
FILENAME==ARGV[1] {
  k=$(c["ours_file"]) SUBSEP $(c["reference"])
  if(k in disposition){print "duplicate scope key" > "/dev/stderr"; exit 1}
  disposition[k]=$(c["disposition"]); status[k]=$(c["proof_status"]); mode[k]=$(c["original_selected_mode"]); scope_rows++
  next
}
{
  k=$(c["ours_file"]) SUBSEP $(c["revlib_reference"])
  claim=$(c["claimed"]); class="other"; current="outside current 182-row audit"
  if(k in disposition) {
    matched++; current=status[k]
    if(mode[k]!=$(c["verified"])) {print "legacy mode mismatch: " $(c["ours_file"]) > "/dev/stderr"; exit 1}
    if(disposition[k]=="DISPROVED_REQUIRED_OUTPUT") class="failed"
    else if(status[k] ~ /MEMOUT|PENDING|BLOCKED/) class="pending"
    else class="completed"
  }
  if((class=="completed" || class=="pending") && claim!="yes") {print "potential row is not marked yes" > "/dev/stderr"; exit 1}
  if(class=="failed" && claim!="no:required-output-counterexample") {print "failed row is not withdrawn" > "/dev/stderr"; exit 1}
  ref=$(c["revlib_reference"]); sub(/\.real$/, "", ref)
  check=$(c["verified"])
  if(check=="exact_sat") check="historical exact (SAT)"
  else if(check=="exact_sat_intended") check="historical exact (SAT, selected mask)"
  else if(check=="exact_intended") check="historical exact (selected mask)"
  else check="historical " check
  print class,ref,$(c["function"]),$(c["lines_constants_garbage"]),$(c["best_published_qc"]),$(c["best_published_source"]),$(c["ours_qc"]),$(c["ours_gates"]),check,current > out
}
END {if(scope_rows!=182 || matched!=182){print "scope coverage is not exactly 182" > "/dev/stderr"; exit 1}}
' "$scope" "$records" || fail 'ledger join failed'
count() { awk -F '\t' -v k="$1" '$1==k{n++} END{print n+0}' "$tmp/joined.tsv"; }
completed=$(count completed); pending=$(count pending); failed=$(count failed); other=$(count other)
potential=$((completed + pending))
if [ "$pending" -eq 0 ]; then
  scope_status="All $completed retained rows have completed their scoped proof obligations. These are the corrected source-bound result set; the $failed failed rows remain excluded and preserved as repair obligations."
else
  scope_status="Of those, $completed have completed scoped proof obligations in the current snapshot and $pending remain pending or resource-blocked. A potentially retainable row is not a certified result while the publication hold remains in [PAPER.md](../PAPER.md)."
fi
rows() {
  awk -F '\t' -v want="$1" '$1==want {
    printf "| %s | %s | %s | %s (%s) | **%s** | %s | %s | %s |\n",$2,$3,$4,$5,$6,$7,$8,$9,$10
  }' "$tmp/joined.tsv" | sort
}
cat > records/README.md <<EOF2
# Audited RevLib comparison ledger

This directory preserves 216 comparison rows and the original circuit bytes. The specification audit covers the 182 rows that were previously claimed. It found $failed concrete required-output failures and leaves $potential rows under explicit literal or source-derived contracts. $scope_status

Generated from \`RECORDS.tsv\` and \`paper-evidence/current-182-disposition.tsv\` by \`tools/records_readme.sh\`. The \`verified\` column in \`RECORDS.tsv\` records the historical selected-mask check; current correctness comes from the byte-bound disposition and source-contract evidence.

Sources remain RevLib realizations, the collected Maslov benchmark files, Jung–Dalmeijer–Van Hentenryck CP 2024, and Lee et al.'s size-reduction circuits. Costs use the documented RevKit table. These sources are a collected comparison set, not an exhaustive literature ranking. Failed candidates, their original acceptance, and their counterexamples remain part of the repair ledger.

## Potentially retainable with completed scoped obligations: $completed

| reference | function | lines_constants_garbage | collected baseline (source) | ours qc | ours gates | historical mode | current status |
|---|---|---|---|---|---|---|---|
$(rows completed)

## Potentially retainable but pending or resource-blocked: $pending

| reference | function | lines_constants_garbage | collected baseline (source) | ours qc | ours gates | historical mode | current status |
|---|---|---|---|---|---|---|---|
$(rows pending)

## Required-output failures: $failed

These rows are marked \`no:required-output-counterexample\` and are excluded from any certified improvement count.

| reference | function | lines_constants_garbage | collected baseline (source) | ours qc | ours gates | historical mode | current status |
|---|---|---|---|---|---|---|---|
$(rows failed)

## Other unclaimed rows: $other

| reference | function | lines_constants_garbage | collected baseline (source) | ours qc | ours gates | historical mode | current status |
|---|---|---|---|---|---|---|---|
$(rows other)

The \`cc-by-nc-sa/\` directory contains circuits derived from Lee et al.'s CC BY-NC-SA 4.0 material; see its NOTICE. Other license and attribution details are in [licenses/](../licenses/).
EOF2
printf 'records/README.md: potential %s (completed %s, pending %s), failed %s, other unclaimed %s\n' "$potential" "$completed" "$pending" "$failed" "$other"
