#!/bin/bash
# score.sh [RESULTS...]: every RevLib realization against our best verified rewrite of it UNDER ITS OWN LIBRARY.
# beaten = some verified output of that circuit (same lines, same library) dominates it: gates <= and qc <=, one strictly.
# their beats = for each function, the realization(s) holding RevLib's best gates (non-EQ) and best quantum cost;
# a beat of their beat is a dominating rewrite of that record realization.
# Writes score.tsv; prints the tally (exact = every free-input assignment, or a SAT miter proof in results_prove.txt;
# sampled = 1,048,576 random ones).
cd "$(dirname "$0")"
awk -v OFS='\t' '
  FILENAME ~ /results_prove.txt$/ { if ($2 == "UNSAT_equivalent") sat[$1] = 1; next }
  FILENAME ~ /table.tsv$/ { split($0, t, "\t"); if (t[6] != "") { fn[t[6]] = t[8]; lb[t[6]] = t[2]
      F = t[8]; if (t[2] != "EQ" && (!(F in rg) || t[4] + 0 < rg[F])) rg[F] = t[4] + 0
      if (!(F in rq) || t[5] + 0 < rq[F]) rq[F] = t[5] + 0
      pg[t[6]] = t[4] + 0; pq[t[6]] = t[5] + 0 } next }
  {
    nw = split($0, w, " "); var = w[1]; f = ""; for (k = 2; k <= nw; ++k) if (w[k] ~ /\.real$/) { f = w[k]; break }
    sub(/.*\//, "", f); if (f == "" || !(f in lb)) { norow[f] = 1; next }   # no RevLib table row: no library, no record to beat
    seen[f] = 1
    if ($0 ~ /library_violation/) { viol[f]++; next }
    if (!match($0, /gates [0-9]+ -> [0-9]+/)) next; split(substr($0, RSTART, RLENGTH), a, " ")
    if (!match($0, /qc [0-9]+ -> [0-9]+/)) next; split(substr($0, RSTART, RLENGTH), b, " ")
    v = $0; sub(/.*equivalent=/, "", v); g0[f] = a[2] + 0; q0[f] = b[2] + 0
    out = (var == "fix" ? "fout/" : "lout/" var "/") f
    if (v == "sampled_1048576" && (out in sat)) v = "yes"   # SAT miter proved it on every input
    if (v != "yes" && v != "sampled_1048576") next
    g1 = a[4] + 0; q1 = b[4] + 0
    if (!(g1 <= g0[f] && q1 <= q0[f] && (g1 < g0[f] || q1 < q0[f]))) next
    ex = v == "yes"
    if (!(f in bg) || (ex && !bex[f]) || (ex == bex[f] && q1 + g1 < bq[f] + bg[f])) { bg[f] = g1; bq[f] = q1; bex[f] = ex; bvar[f] = var }
  }
  END {
    print "circuit", "library", "function", "gates", "qc", "gates_ours", "qc_ours", "variant", "verified", "record_holder" > "score.tsv"
    for (f in seen) {
      rec = (lb[f] != "EQ" && pg[f] == rg[fn[f]]) || pq[f] == rq[fn[f]]
      st = (f in bg) ? (bex[f] ? "exact" : "sampled") : (viol[f] ? "violation_only" : "-")
      print f, lb[f], fn[f], g0[f], q0[f], (f in bg ? bg[f] : "-"), (f in bq ? bq[f] : "-"), bvar[f], st, rec > "score.tsv"
      n++; if (f in bg) { nb++; if (bex[f]) ne++ }
      if (rec) { nr++; if (f in bg) { rb++; if (bex[f]) re++ } }
    }
    for (f in norow) nn++
    printf "circuits %d: beaten %d (%d exact, %d sampled); record holders %d: beaten %d (%d exact); excluded without a RevLib table row %d\n", n, nb, ne, nb - ne, nr, rb, re, nn
  }' results_prove.txt raw/table.tsv "${@:-results_lib.txt}"
