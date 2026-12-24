# Paper correction evidence

Base release: `c5d4552223a4db92a7359354a29c4eb4607c3ccd`. Native job: `HLRL-PAPER-EVIDENCE-REPAIR-20261023`.

These artifacts distinguish fresh execution, historical reports and unresolved historical provenance. Original candidate circuits remain preserved, including withdrawn claims. Private optimizer source is not distributed.

| Artifact | Evidence |
|---|---|
| `history-coverage.json` | Public/private refs and historical text searched, recovered dual-encoder logs and coverage limits |
| `citation-evidence.json` | Primary-source bibliographic metadata, versioned artifact sources and comparison limits |
| `cost-audit.json` and `.log` | Fresh recost of all 182 candidates and comparison bars; source/candidate hashes and limits |
| `external-baseline-proof.json` and `.log` | Ten external baselines checked exhaustively against both RevLib and our circuits; ten wrong-output controls rejected |
| `current-182-disposition.json` and `.tsv` | Byte-bound classification of all 182 formerly claimed rows: literal-compatible, source-reconciled, or required-output failure, with current proof status |
| `classical/` | Authoritative source-bound disposition index, portable source-to-public path map and complete hash manifest for the exhaustive, DRAT, source-contract and counterexample receipts; the top-level JSON is its readable mirror and the top-level TSV is joined to it by the gate |
| `current-scope-costs.json` | Deterministic cost join for the 130 retained rows; combined with the completed source-bound obligations, it supports the corrected scoped aggregate |
| `withdrawn-required-output-failures.tsv` | Exact 52-row withdrawal set, including candidate/reference hashes and counterexample status |
| `current-scope-manifest.sha256` | Hash custody for the current scope ledger, costs and withdrawal set |
| `family-manifest.json` | Complete membership for the four reported categories |
| `cp2024-fig11-decod24-enable.qc18.real` and truth-table JSON | Reconstructed lower decoder; attribution in `../../licenses/CP2024-Figure11-NOTICE.txt` |
| `phase-court.json` and `.log` | Fresh public multiplier proofs, T counts and negative controls, with input/source hashes |
| `phase-court-{sources,binaries,files}.sha256` | Source, executable and public-input identities for the refreshed phase court on delivered parser main |
| `feynman-current/` | Six current Feynman strategies on four GF inputs: exact build pin, patch, outputs, 48 equality proofs, 24 rejected controls and portable hash/structure replay |
| `feynver/` | Independent upstream Feynman-verifier inputs and raw results for four positive full-unitary comparisons; controls retain their actual non-accepting verdicts |
| `qcec-probes.json` and `.log` | Independent exact-check attempts: no benchmark equivalence established; corrupted candidates rejected |

## Original audit dispositions

| Audit findings | Correction and paper location |
|---|---|
| N1, N3, N4, N6, N7 | Removed unsupported denominator and typo count; distinguished historical identity/message/timing reports from measurements; corrected timeline and date conventions. Sections 1–3. |
| N2 | 126 verified optimized outputs comprise 124 numeric rows: 118 reductions, six ties and two missing counts. Section 5. |
| N5 | Incomplete top-N lists are explicitly selected examples. Section 6. |
| P01, P03, P06 | Disclosed shared verifier lineage, exact garbage interpretation and restricted NCV domain. Section 2. |
| P02, P08 | Four sampled rows are explicitly unclaimed; QC19 decoder withdrawn after independently verified QC18 comparison. Sections 6–8 and RECORDS.tsv. |
| P04 | Current replay uses the cache-identity repair already delivered at the base commit; no stale defect is attributed to current main. Section 7. |
| P05 | Recovered dual-encoder logs cover 77 of 81 SAT names without complete current byte bindings; historical full-replay hash/timing was not recovered. The current source-bound scope records all 130 retained obligations complete, including 30 checked DRAT proofs. Sections 7 and 10. |
| P07 | Borrowed-line and measured-block experiments have their own contracts. Section 5. |
| P09 | Cordic agrees on every allowed input under the intended reading and fails the strict reading; this distinction is explicit. Sections 2 and 4. |
| R1, R7, L7 | Added missed 2024–2026 primary literature and corrected date/version conventions; search remains bounded. Sections 1, 8 and references. |
| R2–R6 | Exact Feynman license, ATQ source and adaptation notice, CP transcription notice, original circuit authors, full bibliography and tool credits. Section 10, references and licenses/. |
| L1–L6 | Retained verified comparator numbers with explicit size, ancilla, decomposition, reported-cost and recost distinctions. Sections 4, 6 and 8. |
| L8, L9 | Names identify campaign implementations, not established priority for 21 principles; hwb has structure. Sections 5 and 6. |
| L10 | Independently reconstructed Wang circuits; distinguish reported costs from recosts. Section 8. |
| L11 | Historical Jung reproduction is explicitly historical; withdrawals retained. Section 7. |
| L12 | Removed untraceable URF4 68,933/different-function assertion. Section 8. |
| L13 | Removed unsupported optimality, universal literature-absence and unreconciled 13-row ranking assertions; retained qualified historical reports. Sections 3, 5 and 8. |

## Reproduction and limits

Run `make -f Makefile.paper proof` from the repository root for scope arithmetic, artifact identity, metadata controls, the portable PLA checker court and the retained Feynman evidence hashes. Run `make -f phase/Makefile.phase proof` for the public phase prover. The current disposition ledger records the 130 completed and 52 failed classical obligations separately; the released state also requires an independent review receipt bound to the exact classical manifest, scope ledger, paper, records ledger and gate bytes.

The consistency gate checks the complete classical manifest, joins the public scope TSV to the authoritative disposition TSV, and requires a hash-bound independent-review receipt before a released state can pass. It does not itself execute the SAT proof checker. The 30 checked-DRAT rows retain exact CNF, proof and checker hashes plus checker receipts/logs. Five earlier certificate files were deleted by the original runner after checking, and the other audit-time certificate bytes are not vendored, so the release does not claim a standalone replay of those proof bytes. Historical transcripts and private search implementations are not required for the public verification commands. The audit does not establish exhaustive literature coverage or independently recover every historical campaign statistic.
