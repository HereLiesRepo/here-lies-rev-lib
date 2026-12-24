#!/bin/sh
# Validate the byte-bound paper scope. This is a consistency gate, not a circuit prover.
set -eu
LC_ALL=C; export LC_ALL
root=.; mode=check
while [ "$#" -gt 0 ]; do
  case "$1" in
    --root) root=$2; shift 2;;
    --summary|--render|--selftest|--metadata|--metadata-selftest) mode=${1#--}; shift;;
    *) echo "usage: $0 [--root DIR] [--summary|--render|--selftest|--metadata|--metadata-selftest]" >&2; exit 2;;
  esac
done
script=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)/$(basename -- "$0")
tmp=$(mktemp -d); trap 'rm -rf "$tmp"' EXIT HUP INT TERM
fail() { echo "paper gate: $*" >&2; exit 1; }
metric() { awk -F '\t' -v k="$2" '$1==k{if(found++) exit 2; v=$2} END{if(!found) exit 1; print v}' "$1"; }
file_sha256() { sha256sum "$1" | awk '{print $1}'; }
extract_block() {
  prefix=$1; file=$2; out=$3
  awk -v start="<!-- ""$prefix"":start" -v stop="$prefix"":end -->" -v out="$out" '
    $0==start {if(open || seen++) exit 1; open=1; next}
    $0==stop {if(!open) exit 1; open=0; ended++; next}
    open {if($0 !~ /^[a-z_]+=[0-9A-Za-z_-]+$/) exit 1; split($0,a,"="); if(keys[a[1]]++) exit 1; print a[1] "\t" a[2] > out}
    END{if(seen!=1 || ended!=1 || open) exit 1}
  ' "$file" || fail "malformed $prefix block"
}
audit() (
  cd "$1"
  summary=$2
  scope=records/paper-evidence/current-182-disposition.tsv
  manifest=records/paper-evidence/current-scope-manifest.sha256
  test -f records/RECORDS.tsv || fail 'missing records/RECORDS.tsv'
  test -f "$scope" || fail "missing $scope"
  test -f "$manifest" || fail "missing $manifest"
  test -f PAPER.md || fail 'missing PAPER.md'
  awk 'NF!=2 || length($1)!=64 || $1 ~ /[^0-9a-f]/ || $2 !~ /^records\/paper-evidence\/[A-Za-z0-9_.+\/-]+$/ || $2 ~ /\.\./ || seen[$2]++ {exit 1}
       {paths[$2]=1} END {split("records/paper-evidence/current-182-disposition.json records/paper-evidence/current-182-disposition.tsv records/paper-evidence/current-scope-costs.json records/paper-evidence/withdrawn-required-output-failures.tsv records/paper-evidence/classical/MANIFEST.sha256",a," "); for(i in a) if(!paths[a[i]]) exit 1}' "$manifest" || fail 'unsafe, duplicate or incomplete scope manifest'
  sha256sum -c "$manifest" > "$tmp/manifest.log" 2>&1 || fail 'scope evidence manifest mismatch'
  classical=records/paper-evidence/classical
  test -f "$classical/MANIFEST.sha256" || fail 'missing authoritative classical manifest'
  awk 'NF!=2 || length($1)!=64 || $1 ~ /[^0-9a-f]/ || $2 !~ /^records\/paper-evidence\/classical\/[A-Za-z0-9_.+\/-]+$/ || $2 ~ /\.\./ || seen[$2]++ {exit 1}' "$classical/MANIFEST.sha256" || fail 'unsafe or duplicate authoritative classical manifest entry'
  find "$classical" -type f ! -path "$classical/MANIFEST.sha256" -print | LC_ALL=C sort > "$tmp/classical-actual.txt"
  awk '{print $2}' "$classical/MANIFEST.sha256" | LC_ALL=C sort > "$tmp/classical-listed.txt"
  cmp -s "$tmp/classical-actual.txt" "$tmp/classical-listed.txt" || fail 'authoritative classical manifest coverage mismatch'
  sha256sum -c "$classical/MANIFEST.sha256" > "$tmp/classical-hashes.log" 2>&1 || fail 'authoritative classical evidence hash mismatch'
  cmp -s records/paper-evidence/current-182-disposition.json "$classical/disposition.json" || fail 'readable disposition JSON is not the authoritative mirror'
  awk -F '\t' '
    function die(){exit 1}
    FNR==1 {
      delete c; for(i=1;i<=NF;i++){if($i in c) die(); c[$i]=i}
      if(FILENAME==ARGV[1]) split("reference disposition proof_status reference_sha256 candidate_sha256 scope",a," ")
      else split("reference reference_sha256 candidate_sha256 proof_status disposition scope",a," ")
      for(i in a) if(!(a[i] in c)) die(); next
    }
    FILENAME==ARGV[1] {
      k=$(c["reference"]); if(k in d) die()
      d[k]=$(c["disposition"]); s[k]=$(c["proof_status"]); rh[k]=$(c["reference_sha256"]); ch[k]=$(c["candidate_sha256"]); scope[k]=$(c["scope"]); n++; next
    }
    {
      k=$(c["reference"]); if(!(k in d) || seen[k]++) die()
      if($(c["disposition"])!=d[k] || $(c["proof_status"])!=s[k] || $(c["reference_sha256"])!=rh[k] || $(c["candidate_sha256"])!=ch[k] || $(c["scope"])!=scope[k]) die()
      got++
    }
    END {if(n!=182 || got!=182) die()}
  ' "$classical/disposition.tsv" "$scope" || fail 'scope TSV differs from authoritative classical disposition receipts'
  : > "$tmp/candidates.sha256"
  : > "$summary"
  awk -F '\t' -v out="$summary" -v hashes="$tmp/candidates.sha256" '
  BEGIN {OFS="\t"}
  function die(s){print "paper gate: " s > "/dev/stderr"; bad=1; exit 1}
  function need(list, a,i){split(list,a," "); for(i in a) if(!(a[i] in c)) die("missing TSV column " a[i])}
  function integer(v,n){return v ~ /^[0-9]+$/ ? v+0 : die("invalid integer " n)}
  function put(k,v){print k,v > out}
  FNR==1 {
    delete c
    for(i=1;i<=NF;i++){if($i in c) die("duplicate TSV column " $i); c[$i]=i}
    if(FILENAME==ARGV[1]) need("reference ours_file reference_sha256 candidate_sha256 original_selected_mode selected_mask_relation proof_status disposition scope")
    else need("function lines_constants_garbage best_published_qc best_published_source ours_qc ours_gates ours_file revlib_reference verified claimed")
    width=NF; next
  }
  NF!=width {die("malformed TSV row")}
  FILENAME==ARGV[1] {
    ref=$(c["reference"]); path=$(c["ours_file"]); rh=$(c["reference_sha256"]); ch=$(c["candidate_sha256"])
    if(ref !~ /^[A-Za-z0-9_.+-]+\.real$/ || ref ~ /\.\./) die("unsafe reference")
    if(path !~ /^records\/(circuits|cc-by-nc-sa)\/[A-Za-z0-9_.+\/-]+\.real$/ || path ~ /\.\./) die("unsafe candidate path")
    if(length(rh)!=64 || rh ~ /[^0-9a-f]/ || length(ch)!=64 || ch ~ /[^0-9a-f]/) die("invalid scope hash")
    k=path SUBSEP ref; if(k in disposition) die("duplicate scope key")
    mode=$(c["original_selected_mode"]); if(mode!="exact" && mode!="exact_intended" && mode!="exact_sat" && mode!="exact_sat_intended") die("invalid historical mode")
    rel=$(c["selected_mask_relation"]); if(rel!="same" && rel!="incomparable" && rel!="stronger_than_literal") die("invalid mask relation")
    d=$(c["disposition"]); s=$(c["proof_status"])
    if(d=="LITERAL_COMPATIBLE") literal++
    else if(d=="SOURCE_RECONCILED") source++
    else if(d=="DISPROVED_REQUIRED_OUTPUT") failed++
    else die("invalid disposition")
    if(d=="DISPROVED_REQUIRED_OUTPUT") {
      if(s!="CONCRETE_REFERENCE_CANDIDATE_COUNTEREXAMPLE" && s!="CONCRETE_SOURCE_COUNTEREXAMPLE") die("failed row lacks counterexample status")
    } else {
      potential++
      if(s=="EQUAL_EVERY_INPUT" || s=="UNSAT_DRAT_VERIFIED" || s=="EQUAL_EVERY_CARE_INPUT") complete++
      else if(s ~ /MEMOUT|PENDING|BLOCKED/) pending++
      else die("potential row lacks accepted or pending status")
      if(s=="EQUAL_EVERY_CARE_INPUT" && d!="SOURCE_RECONCILED") die("care-domain proof lacks source contract")
    }
    disposition[k]=d; status[k]=s; hash[k]=ch; hist[k]=mode; scope_rows++
    print ch "  " path >> hashes
    next
  }
  {
    path=$(c["ours_file"]); ref=$(c["revlib_reference"]); k=path SUBSEP ref
    if(k in records) die("duplicate record key"); records[k]=1; rows++
    claim=$(c["claimed"]); if(claim!="yes" && claim !~ /^no:.+/) die("invalid claimed value")
    if(k in disposition) {
      matched++
      if($(c["verified"])!=hist[k]) die("historical mode mismatch")
      if(disposition[k]=="DISPROVED_REQUIRED_OUTPUT") {if(claim!="no:required-output-counterexample") die("failed row is still claimed")}
      else {
        if(claim!="yes") die("potential row is not marked yes")
        p=integer($(c["best_published_qc"]),"baseline cost"); q=integer($(c["ours_qc"]),"candidate cost"); integer($(c["ours_gates"]),"gate count")
        if(p<=q) die("potential row is not a strict cost reduction")
        baseline+=p; candidate+=q; funcs[$(c["function"])]=1; modes[$(c["verified"])]++
        split($(c["best_published_source"]),src,":"); sources[src[1]]++
      }
    } else {if(claim=="yes") die("claimed row is absent from current 182-row scope"); outside++}
  }
  END {
    if(bad) exit 1
    for(k in disposition) if(!(k in records)) die("scope row missing from records ledger")
    for(k in funcs) fn++
    if(rows!=216 || scope_rows!=182 || matched!=182 || outside!=34) die("ledger coverage count mismatch")
    if(literal!=86 || source!=44 || failed!=52 || potential!=130) die("scope disposition count mismatch")
    if(fn!=111 || baseline!=2727773 || candidate!=1609456) die("potential-scope totals mismatch")
    if(modes["exact_intended"]!=91 || modes["exact_sat"]!=22 || modes["exact_sat_intended"]!=8 || modes["exact"]!=9) die("legacy mode counts mismatch")
    if(sources["revlib"]!=120 || sources["maslov"]!=6 || sources["lee2021"]!=4) die("source counts mismatch")
    put("ledger_rows",rows); put("audited",scope_rows); put("literal_compatible",literal); put("source_reconciled",source)
    put("required_output_failures",failed+0); put("potentially_retainable",potential+0); put("completed",complete+0); put("pending",pending+0)
    put("other_unclaimed",outside); put("function_names",fn); put("baseline_qc",baseline); put("candidate_qc",candidate)
  }' "$scope" records/RECORDS.tsv || exit 1
  sha256sum -c "$tmp/candidates.sha256" > "$tmp/candidates.log" 2>&1 || fail 'candidate bytes differ from disposition ledger'
  extract_block paper-scope PAPER.md "$tmp/paper-scope.tsv"
  for k in audited literal_compatible source_reconciled required_output_failures potentially_retainable completed pending; do
    [ "$(metric "$summary" "$k")" = "$(metric "$tmp/paper-scope.tsv" "$k")" ] || fail "PAPER.md scope marker mismatch: $k"
  done
  publication=$(metric "$tmp/paper-scope.tsv" publication)
  pending=$(metric "$summary" pending)
  case "$publication" in
    held)
      [ "$(grep -c '^<!-- paper-publication-status: held-pending-classical-obligations -->$' PAPER.md)" -eq 1 ] || fail 'held paper status marker missing or duplicated';;
    released)
      [ "$pending" -eq 0 ] || fail 'released paper still has pending obligations'
      [ "$(grep -c '^<!-- paper-publication-status: released-source-bound -->$' PAPER.md)" -eq 1 ] || fail 'released paper status marker missing or duplicated'
      review=records/paper-evidence/current-scope-independent-review.tsv
      test -f "$review" || fail 'released paper lacks hash-bound independent review receipt'
      awk -F '\t' '
        NF!=2 || seen[$1]++ || $1 !~ /^[a-z0-9_]+$/ {exit 1}
        {v[$1]=$2; n++}
        END {
          split("schema status classical_manifest_sha256 scope_manifest_sha256 scope_tsv_sha256 paper_sha256 records_sha256 gate_sha256 reviewer reviewed_utc",a," ")
          if(n!=10) exit 1
          for(i in a) if(!(a[i] in v) || v[a[i]]=="") exit 1
          if(v["schema"]!="current-scope-independent-review.v1" || v["status"]!="PASS") exit 1
          for(i=3;i<=8;i++) if(length(v[a[i]])!=64 || v[a[i]] ~ /[^0-9a-f]/) exit 1
          if(v["reviewer"] !~ /^[A-Za-z0-9_.+@-]+$/ || v["reviewed_utc"] !~ /^[0-9][0-9][0-9][0-9]-[0-9][0-9]-[0-9][0-9]T[0-9][0-9]:[0-9][0-9]:[0-9][0-9]Z$/) exit 1
        }
      ' "$review" || fail 'malformed independent review receipt'
      [ "$(metric "$review" classical_manifest_sha256)" = "$(file_sha256 "$classical/MANIFEST.sha256")" ] || fail 'independent review is stale for the classical manifest'
      [ "$(metric "$review" scope_manifest_sha256)" = "$(file_sha256 "$manifest")" ] || fail 'independent review is stale for the scope manifest'
      [ "$(metric "$review" scope_tsv_sha256)" = "$(file_sha256 "$scope")" ] || fail 'independent review is stale for the scope TSV'
      [ "$(metric "$review" paper_sha256)" = "$(file_sha256 PAPER.md)" ] || fail 'independent review is stale for PAPER.md'
      [ "$(metric "$review" records_sha256)" = "$(file_sha256 records/RECORDS.tsv)" ] || fail 'independent review is stale for the records ledger'
      [ "$(metric "$review" gate_sha256)" = "$(file_sha256 tools/check_paper.sh)" ] || fail 'independent review is stale for the paper gate';;
    *) fail 'invalid publication status';;
  esac
  grep -Fq "At this frozen snapshot, $(metric "$summary" completed) entries have completed" PAPER.md || fail 'paper completed count prose is stale'
  grep -Fq "and $(metric "$summary" pending) remain pending" PAPER.md || fail 'paper pending count prose is stale'
  grep -Fq '| Required-output failure | 52 |' PAPER.md || fail 'paper failure table is stale'
  if grep -Eq '^## Below the best published circuit: [0-9]+ claimed entries' README.md; then fail 'obsolete claimed-entry headline remains'; fi
)
root=$(CDPATH= cd -- "$root" && pwd)
make_fixture() {
  d=$1; mkdir -p "$d/records/paper-evidence" "$d/records" "$d/tools"
  cp "$root/PAPER.md" "$root/README.md" "$d/"
  cp "$root/records/RECORDS.tsv" "$root/records/README.md" "$d/records/"
  cp "$root/tools/records_readme.sh" "$root/tools/check_paper.sh" "$d/tools/"
  while read -r h p; do mkdir -p "$d/$(dirname "$p")"; cp "$root/$p" "$d/$p"; done < "$root/records/paper-evidence/current-scope-manifest.sha256"
  cp "$root/records/paper-evidence/current-scope-manifest.sha256" "$d/records/paper-evidence/"
  if test -f "$root/records/paper-evidence/current-scope-independent-review.tsv"; then
    cp "$root/records/paper-evidence/current-scope-independent-review.tsv" "$d/records/paper-evidence/"
  fi
  cp -a "$root/records/paper-evidence/classical/." "$d/records/paper-evidence/classical/"
  ln -s "$root/records/circuits" "$d/records/circuits"
  ln -s "$root/records/cc-by-nc-sa" "$d/records/cc-by-nc-sa"
}
refresh_manifest() { d=$1; (cd "$d" && awk '{print $2}' records/paper-evidence/current-scope-manifest.sha256 | xargs sha256sum > "$tmp/manifest.new" && mv "$tmp/manifest.new" records/paper-evidence/current-scope-manifest.sha256); }
refresh_classical_manifest() { d=$1; (cd "$d" && awk '{print $2}' records/paper-evidence/classical/MANIFEST.sha256 | xargs sha256sum > "$tmp/classical-manifest.new" && mv "$tmp/classical-manifest.new" records/paper-evidence/classical/MANIFEST.sha256); }
if [ "$mode" = selftest ]; then
  audit "$root" "$tmp/base-summary.tsv" > /dev/null
  for control in sampled-claim failed-reclaim candidate-hash reference-hash fake-complete missing-authoritative missing-scope duplicate-scope proof-mode paper-count; do
    d=$tmp/$control; make_fixture "$d"
    case "$control" in
      sampled-claim) awk 'BEGIN{x=0} !x && /\tsampled\tno:sampled$/ {sub(/no:sampled$/, "yes"); x=1} {print} END{if(!x) exit 2}' "$d/records/RECORDS.tsv" > "$d/r"; mv "$d/r" "$d/records/RECORDS.tsv";;
      failed-reclaim) awk 'BEGIN{x=0} !x && /\tno:required-output-counterexample$/ {sub(/no:required-output-counterexample$/, "yes"); x=1} {print} END{if(!x) exit 2}' "$d/records/RECORDS.tsv" > "$d/r"; mv "$d/r" "$d/records/RECORDS.tsv";;
      candidate-hash) awk -F '\t' 'BEGIN{OFS="\t"} NR==2 {$4=sprintf("%064d",0)} {print}' "$d/records/paper-evidence/current-182-disposition.tsv" > "$d/s"; mv "$d/s" "$d/records/paper-evidence/current-182-disposition.tsv"; refresh_manifest "$d";;
      reference-hash) awk -F '\t' 'BEGIN{OFS="\t"} NR==2 {$3=sprintf("%064d",0)} {print}' "$d/records/paper-evidence/current-182-disposition.tsv" > "$d/s"; mv "$d/s" "$d/records/paper-evidence/current-182-disposition.tsv"; refresh_manifest "$d";;
      fake-complete)
        if awk -F '\t' 'NR>1 && $7 ~ /MEMOUT|PENDING|BLOCKED/ {found=1} END{exit !found}' "$d/records/paper-evidence/current-182-disposition.tsv"; then
          awk -F '\t' 'BEGIN{OFS="\t"} NR>1 && !x && $7 ~ /MEMOUT|PENDING|BLOCKED/ {$7="UNSAT_DRAT_VERIFIED"; x=1} {print}' "$d/records/paper-evidence/current-182-disposition.tsv" > "$d/s"
          mv "$d/s" "$d/records/paper-evidence/current-182-disposition.tsv"
        else
          awk -F '\t' 'BEGIN{OFS="\t"} NR>1 && !x && $3=="UNSAT_DRAT_VERIFIED" {$3="DRAT_CHECK_MEMORY_BLOCKED"; x=1} {print} END{if(!x) exit 2}' "$d/records/paper-evidence/classical/disposition.tsv" > "$d/s"
          mv "$d/s" "$d/records/paper-evidence/classical/disposition.tsv"
          refresh_classical_manifest "$d"
        fi
        refresh_manifest "$d";;
      missing-authoritative) mv "$d/records/paper-evidence/classical/identity/fresh-identity-recomputation.json" "$d/missing-authoritative.json";;
      missing-scope) sed '$d' "$d/records/paper-evidence/current-182-disposition.tsv" > "$d/s"; mv "$d/s" "$d/records/paper-evidence/current-182-disposition.tsv"; refresh_manifest "$d";;
      duplicate-scope) tail -1 "$d/records/paper-evidence/current-182-disposition.tsv" >> "$d/records/paper-evidence/current-182-disposition.tsv"; refresh_manifest "$d";;
      proof-mode) awk -F '\t' 'BEGIN{OFS="\t"} NR==2 {$7="UNSAT_EQUAL"} {print}' "$d/records/paper-evidence/current-182-disposition.tsv" > "$d/s"; mv "$d/s" "$d/records/paper-evidence/current-182-disposition.tsv"; refresh_manifest "$d";;
      paper-count) awk 'BEGIN{x=0} !x && /^completed=/ {print "completed=999"; x=1; next} {print}' "$d/PAPER.md" > "$d/p"; mv "$d/p" "$d/PAPER.md";;
    esac
    if "$script" --root "$d" > "$tmp/$control.log" 2>&1; then fail "negative control accepted: $control"; fi
    printf 'negative control refused: %s (%s)\n' "$control" "$(head -1 "$tmp/$control.log")"
  done
  d=$tmp/released-valid; make_fixture "$d"
  base_completed=$(metric "$tmp/base-summary.tsv" completed); base_pending=$(metric "$tmp/base-summary.tsv" pending)
  if [ "$base_pending" -gt 0 ]; then
    old_verified=$(awk -F '\t' 'NR>1 && $3=="UNSAT_DRAT_VERIFIED" {n++} END{print n+0}' "$d/records/paper-evidence/classical/disposition.tsv")
    new_verified=$((old_verified + base_pending))
    sed -e 's/"proof_status": "DRAT_CHECK_MEMORY_BLOCKED"/"proof_status": "UNSAT_DRAT_VERIFIED"/g' -e "s/\"UNSAT_DRAT_VERIFIED\": $old_verified/\"UNSAT_DRAT_VERIFIED\": $new_verified/" -e "/\"DRAT_CHECK_MEMORY_BLOCKED\": $base_pending,/d" "$d/records/paper-evidence/classical/disposition.json" > "$d/classical.json"
    mv "$d/classical.json" "$d/records/paper-evidence/classical/disposition.json"
    cp "$d/records/paper-evidence/classical/disposition.json" "$d/records/paper-evidence/current-182-disposition.json"
    sed 's/DRAT_CHECK_MEMORY_BLOCKED/UNSAT_DRAT_VERIFIED/g' "$d/records/paper-evidence/classical/disposition.tsv" > "$d/classical.tsv"
    mv "$d/classical.tsv" "$d/records/paper-evidence/classical/disposition.tsv"
    sed 's/DRAT_CHECK_MEMORY_BLOCKED/UNSAT_DRAT_VERIFIED/g' "$d/records/paper-evidence/current-182-disposition.tsv" > "$d/scope.tsv"
    mv "$d/scope.tsv" "$d/records/paper-evidence/current-182-disposition.tsv"
    refresh_classical_manifest "$d"
  fi
  sed -e 's/held-pending-classical-obligations/released-source-bound/g' -e "s/completed=$base_completed/completed=130/g" -e "s/pending=$base_pending/pending=0/g" -e 's/publication=held/publication=released/g' -e "s/$base_completed entries have completed/130 entries have completed/g" -e "s/and $base_pending remain pending/and 0 remain pending/g" "$d/PAPER.md" > "$d/PAPER.changed"; mv "$d/PAPER.changed" "$d/PAPER.md"
  sed -e "s/completed=$base_completed/completed=130/g" -e "s/pending=$base_pending/pending=0/g" -e 's/publication=held/publication=released/g' "$d/README.md" > "$d/README.changed"; mv "$d/README.changed" "$d/README.md"
  (cd "$d" && sh tools/records_readme.sh > /dev/null)
  refresh_manifest "$d"
  review=$d/records/paper-evidence/current-scope-independent-review.tsv
  {
    printf 'schema\tcurrent-scope-independent-review.v1\nstatus\tPASS\n'
    printf 'classical_manifest_sha256\t%s\n' "$(file_sha256 "$d/records/paper-evidence/classical/MANIFEST.sha256")"
    printf 'scope_manifest_sha256\t%s\n' "$(file_sha256 "$d/records/paper-evidence/current-scope-manifest.sha256")"
    printf 'scope_tsv_sha256\t%s\n' "$(file_sha256 "$d/records/paper-evidence/current-182-disposition.tsv")"
    printf 'paper_sha256\t%s\n' "$(file_sha256 "$d/PAPER.md")"
    printf 'records_sha256\t%s\n' "$(file_sha256 "$d/records/RECORDS.tsv")"
    printf 'gate_sha256\t%s\n' "$(file_sha256 "$d/tools/check_paper.sh")"
    printf 'reviewer\tselftest\nreviewed_utc\t2026-10-23T00:00:00Z\n'
  } > "$review"
  "$script" --root "$d" > "$tmp/released-valid.log" 2>&1 || { cat "$tmp/released-valid.log" >&2; fail 'valid 130/0 release fixture was refused'; }
  "$script" --root "$d" --metadata > "$tmp/released-valid-metadata.log" 2>&1 || { cat "$tmp/released-valid-metadata.log" >&2; fail 'valid 130/0 release metadata fixture was refused'; }
  stale=$tmp/released-stale-review; cp -a "$d" "$stale"
  printf '\n' >> "$stale/records/paper-evidence/classical/evidence-index.json"
  (cd "$stale" && awk '{print $2}' records/paper-evidence/classical/MANIFEST.sha256 | xargs sha256sum > "$tmp/classical-manifest.stale" && mv "$tmp/classical-manifest.stale" records/paper-evidence/classical/MANIFEST.sha256)
  refresh_manifest "$stale"
  if "$script" --root "$stale" > "$tmp/released-stale-review.log" 2>&1; then fail 'released gate accepted review for stale authoritative evidence'; fi
  echo 'release controls: valid 130/0 fixture accepted; stale review refused'
  echo 'paper gate selftest: PASS'; exit 0
fi
audit "$root" "$tmp/summary.tsv"
if [ "$mode" = summary ]; then
  awk -F '\t' 'BEGIN{print "{"} {printf "%s  \"%s\": %s",(NR>1?",\n":""),$1,$2} END{print "\n}"}' "$tmp/summary.tsv"; exit 0
fi
if [ "$mode" = render ]; then
  echo '<!-- paper-scope:start'; awk -F '\t' '$1 ~ /^(audited|literal_compatible|source_reconciled|required_output_failures|potentially_retainable|completed|pending)$/ {print $1 "=" $2}' "$tmp/summary.tsv"; echo 'publication=held'; echo 'paper-scope:end -->'; exit 0
fi
if [ "$mode" = metadata ] || [ "$mode" = metadata-selftest ]; then
  work=$tmp/generated; mkdir -p "$work/records/paper-evidence" "$work/tools"
  cp "$root/records/RECORDS.tsv" "$work/records/"
  cp "$root/records/paper-evidence/current-182-disposition.tsv" "$work/records/paper-evidence/"
  cp "$root/tools/records_readme.sh" "$work/tools/"
  (cd "$work" && sh tools/records_readme.sh > /dev/null) || fail 'records README generator failed'
  cmp -s "$work/records/README.md" "$root/records/README.md" || fail 'records/README.md differs from generated output'
  extract_block release-scope "$root/README.md" "$tmp/release-scope.tsv"
  for k in audited literal_compatible source_reconciled required_output_failures potentially_retainable completed pending; do
    [ "$(metric "$tmp/summary.tsv" "$k")" = "$(metric "$tmp/release-scope.tsv" "$k")" ] || fail "README.md scope marker mismatch: $k"
  done
  [ "$(metric "$tmp/release-scope.tsv" publication)" = "$(metric "$tmp/paper-scope.tsv" publication)" ] || fail 'README/PAPER publication status mismatch'
  if [ "$mode" = metadata-selftest ]; then
    d=$tmp/stale-readme; make_fixture "$d"; printf '\nchanged\n' >> "$d/records/README.md"
    if "$script" --root "$d" --metadata > "$tmp/stale-readme.log" 2>&1; then fail 'metadata gate accepted stale generated README'; fi
    d=$tmp/stale-root; make_fixture "$d"
    sed '0,/completed=/{s/completed=[0-9][0-9]*/completed=999/;}' "$d/README.md" > "$d/README.changed"; mv "$d/README.changed" "$d/README.md"
    if "$script" --root "$d" --metadata > "$tmp/stale-root.log" 2>&1; then fail 'metadata gate accepted stale root scope marker'; fi
    echo 'metadata negative controls refused: stale generated README, stale root scope marker'
  fi
  echo 'paper metadata gate: PASS'; exit 0
fi
printf 'paper gate: PASS (held/released state and byte-bound scope consistent; no proof execution)\n'
