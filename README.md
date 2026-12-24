# HereLiesRevLib

Circuits from [RevLib](https://www.revlib.org) (Bremen), re-optimized under the documented comparison rules: same lines, same gate
library (MCT, NCT, MCT+P, MCF, MCT+MCF, NCV), same quantum-cost table (RevKit). A record counts when its **quantum cost
is strictly lower** than the published bar. Gate count is not part of that rule: 42 of the 130 records use more gates than
the RevLib file they beat. (Until 2026-12-22 this paragraph said a win also needs no more gates; that is the rule of the
historical tally below, not of the records.)

**[RELEASE.nfo](RELEASE.nfo)**: the release notes, the State of the RevLib Address and the hour-by-hour clock (what the owner asked, what ran on its own).

## Historical tally (`results/score.sh`, 2026-10-20; predates later withdrawals)

| | circuits | beaten | exact | sampled |
|---|---|---|---|---|
| every realization with a RevLib table row | 415 | 191 | 103 | 88 |
| RevLib's best realization per function | 225 | 71 | 41 | 30 |

- **exact**: equivalent on every free-input assignment (`verifier/revverify.c`), or proven equal on every input by a SAT miter (`verifier/revverify.c` miter + a SAT solver such as kissat, UNSAT). A dropped control is caught as `equivalent=NO` / SAT.
- **sampled**: equal on 1,048,576 random assignments. Evidence, not proof; listed apart and never mixed in.
- Six circuit files have no row in RevLib's table, so no library and no record: excluded.

<!-- release-scope:start
audited=182
literal_compatible=86
source_reconciled=44
required_output_failures=52
potentially_retainable=130
completed=130
pending=0
publication=released
release-scope:end -->
## Current audited scope: 130 source-bound completed comparisons

> **Corrected release:** all 130 retained rows have complete source-bound proof obligations. The 52 failed candidates are withdrawn and remain preserved as circuit-repair obligations.

The specification audit covers all 182 rows that were previously claimed. It retains 86 literal-compatible and 44 source-reconciled rows as potential results, and withdraws 52 candidates with concrete required-output failures. The failed bytes, their earlier selected-mask acceptance, and the counterexamples remain in the repair ledger. [PAPER.md](PAPER.md) states each comparison contract and limitation; [records/README.md](records/README.md) is generated from the byte-bound disposition ledger.

The earlier 182-row and 45.2% aggregate claims are withdrawn. For the corrected 130-row scope, collected baseline cost falls from 2,727,773 to 1,609,456, a 41.0% reduction under the stated contracts and cost table. The repository still preserves the historical acceptance so that the corrected paper does not erase the underlying circuit-repair obligations.

### Repaired since: 39 of the 52 withdrawn circuits

<!-- repaired-scope:start
repaired=39
repaired-scope:end -->
39 of the 52 withdrawn candidates have been replaced by new circuits that meet the requirement the old ones failed. They
are in [records/repaired/](records/repaired/), listed in [records/REPAIRED.tsv](records/REPAIRED.tsv), with one proof row
each in [records/REPAIRED_PROOFS.tsv](records/REPAIRED_PROOFS.tsv): RevLib's original against ours, ignoring a line only
when the original's own `.garbage` string marks it. 38 are checked DRAT certificates and one (`cpu_pc_427`) is exhaustive.
They are **not** added to the 130, which stays the audited scope of the paper. The other 13 have no complete proof and
are not claimed. The withdrawn files stay in `records/circuits/` as they were. Headers and comments in the repaired files
are RevLib's; the gates are ours.

## Checking it yourself

`make check` needs a C compiler and a shell: it recounts every claimed circuit, binds it to its proof row, and shows that
each gate can fail. `make replay REVLIB=DIR SAT=SOLVER DRAT=DRAT_TRIM` proves every claimed row again from RevLib's own files.

### Four GF multipliers against six current Feynman strategies

On the same all-wire Clifford+T inputs, all six measured Feynman strategies (`-O2`, `-O3`, `-O4`, `-apf`, `-qpf`, `-ppf`) returned the same T counts: 217, 264, 351 and 410 for GF(2^7) through GF(2^10). The release circuits use 103, 113, 139 and 177 T gates, a 57.2% reduction in the four-circuit sum. Public path-sum and upstream Feynman-verifier receipts establish equality with global phase retained; first-T-deletion controls do not pass as equal.

| n | ours | Feynman, each measured strategy | AlphaTensor-Quantum, no gadgets |
|---:|---:|---:|---:|
| 7 | **103** | 217 | 104 |
| 8 | **113** | 264 | 123 |
| 9 | **139** | 351 | 161 |
| 10 | **177** | 410 | 196 |

The exact build pin, compatibility patch, inputs, outputs, hashes, counts and portable replay commands are in [records/paper-evidence/feynman-current/](records/paper-evidence/feynman-current/). The separate [Feynman verifier bundle](records/paper-evidence/feynver/) preserves its four positive comparisons and the reported control outcomes.

The optimized candidates were produced with **Witchcraft(TM)**, our private optimizer and compiler toolchain. Upstream seed decompositions and circuit sources are credited in the paper. Witchcraft is not in this repository and its recipe is not described here. What this repository does
publish includes the circuits, verdict ledgers, verifier and replay commands. Historical verdicts are not retained proof certificates; current evidence and limitations are in [PAPER.md](PAPER.md) and [records/paper-evidence/](records/paper-evidence/). "Rebuilt" means Witchcraft generated the circuit from the function's truth table; "optimized" means it
started from the published circuit. The claim list can shrink when verification or a literature comparison defeats a row; the current paper records 28 withdrawals, including the QC18 decoder in Jung et al. (CP 2024).

Prior work we build on, credited (the papers are theirs; the selection, the engineering and the records are ours):
Bernasconi, Berti, Ciriani, Del Corso & Fulginiti, IEEE TCAD 42(6), 2023 (doi:10.1109/TCAD.2022.3213214); Keren, Levin &
Stankovic; Mishchenko & Perkowski, RM Workshop 2001; Meinel, Somenzi & Theobald, DAC 1997 and IEEE TCAD 19(5), 2000;
Stankovic & Astola 2002; Karpovsky, Stankovic & Astola, IEEE TC 52(5), 2003; Chen & Stade, SAS 2023; Jang et al.,
Quantum 6, 798 (2022); Kuehlmann et al. (SAT sweeping); for the line-reuse candidates, Wille, Soeken & Drechsler, DAC 2010 (line reduction by merging garbage
outputs with constant inputs), Paler, Wille & Devitt, Phys. Rev. A 94, 042337 (2016) (wire recycling), Parent, Roetteler & Svore
(REVS, arXiv:1510.00377), Meuli et al., DATE 2019 (reversible pebbling) and Bennett 1973; and the owner's own ring-parity construction (checkmate) and
SpaceTime #7, which had no published match in our search.

## Techniques

All named by the owner. All of them live in Witchcraft(TM). How they work is ours; what they did is in the tables.

- **Battle Royale**: the tournament. Every candidate is judged on every input, a planted cheater has to be caught every
  round, last circuit standing wins.
- **Holy Water**: blesses a pile of rules until there are fewer of them.
- **Speed Dating**: picks a partner the expensive way, by actually going out with every one.
- **Don't Ask, Don't Tell**: ignores what can never be seen.
- **Allegedly (Confirmed)**: guesses, then proves. A guess that fails the proof never happened.
- **I Think This Is XOR Math (Nailed It)**: it was XOR math.
- **Richard**: the phase optimizer. It beat Feynman. It has 0 records ([phase/](phase/README.md)).
- **Field of Dreams**: we built it, and the multipliers came. Four of them, all under AlphaTensor-Quantum's no-gadget counts.
- **Kevin Gates**: has opinions about gates that never had a chance.
- **Etch A Sketch**: draws a circuit, shakes it, and nobody is upset.
- **Through the Looking Glass**: finds what was always on the other side.
- **Maury: You Are NOT the Circuit**: the reason every record here is proven. We run the test; the answer is on the card.
- **Victoria's Secret**: reveals there was less underneath than advertised.
- **Uno Reverse Card**: when a gate is about to cost you, play it back.
- **Tunnel Vision**: ignores everything off to the side, and wins anyway.
- **Goodwill Hunting**: took modinv-point-add under a million Toffolis. It was not our fault. It's not your fault either.
- **Google Translate**: speaks fluent Clifford+T, and we checked it didn't lose anything in translation.
- **Tetris**: packs the pieces. The lines clear.
- **Last Dance**: the party winds down and the circuit goes home smaller.
- **The phase lane's records**: gf2^7_mult 103 T, gf2^8_mult 113, gf2^9_mult 139, gf2^10_mult 177, under
  AlphaTensor-Quantum's no-gadget 104, 123, 161 and 196, built from AlphaTensor-Quantum's own small-field decompositions (credit theirs), proven
  EQUAL ([phase/records/](phase/records/RECORDS.tsv)). Richard still has 0; a different spell did these.

The paper lists 21 named techniques plus Witchcraft(TM), the toolchain; all names were chosen by the owner.

## What this is NOT (read before quoting it)

RevLib collects realizations from multiple publication years. Later papers beat many listed circuits, so **beating a RevLib table entry does not establish a world record**. Szyprowski and Kerntopf (arXiv:1105.5831) report mini-alu QC16 and Modulo10Counter QC21 using optimized decompositions; matching their cost conventions requires care. Our QC26 and QC25 candidates are unclaimed. CP 2024 Figure 11 gives a same-embedding QC18 decoder, so our QC19 is also withdrawn. The current comparisons against collected equivalent files, including Lee-derived urf1/2/3/5, are scoped in [PAPER.md](PAPER.md); no exhaustive literature-ranking claim is made.

## Historical exact-search reports (`proofs/mitm_receipts.txt`)

| circuit | library | RevLib qc | reported optimum |
|---|---|---|---|
| toffoli_double_4 | MCT | 10 | **7** |
| rd32-v1_68 | MCT | 13 | **10** |
| rd32-v1_69 | MCT+P | 9 | 9 (RevLib's is already optimal) |

The three retained lines report OPTIMAL and a searched cost bound. They do not contain the full state census or an independently replayable completeness certificate, so these are historical search reports, not independently established optimality proofs.

## RevLib best-per-function realizations we beat exactly

Snapshot of `results/score.tsv` before the later withdrawals; the seven files withdrawn for the checker defect
(hwb7_302, hwb8_303, hwb9_304, cycle10_293, plus63mod4096_309, plus63mod8192_310, plus127mod8192_308) are removed.
Some rows here beat RevLib's own circuit but are not records (4gt10, mod10, urf6, mini_alu); records/README.md is the record list.

| circuit | library | function | gates | quantum cost |
|---|---|---|---|---|
| 0410184_169.real | NCT | 0410184 | 46 → **45** | 90 → **89** |
| 4gt10-v1_81.real | MCT | 4greaterthan10 | 6 → **6** | 34 → **26** |
| 4gt4-v1_74.real | MCT | 4greaterthan4 | 5 → **5** | 57 → **53** |
| alu2_199.real | MCT | alu2 | 157 → **156** | 5654 → **5649** |
| alu4_201.real | MCT | alu4 | 1063 → **1061** | 55388 → **55386** |
| apex4_202.real | MCT | apex4 | 5376 → **5374** | 237963 → **237961** |
| arb8_323.real | MCT+MCF | Arbiter(with8clients) | 24 → **22** | 746 → **537** |
| bw_291.real | MCT | bw | 307 → **305** | 943 → **933** |
| cnt3-5_179.real | MCT | TernaryCounter | 25 → **20** | 65 → **60** |
| dc2_222.real | MCT | dc2 | 75 → **74** | 1886 → **1881** |
| decod24-enable_125.real | MCT | Decod24withenable | 9 → **8** | 21 → **20** |
| ex5p_296.real | MCT | ex5p | 647 → **640** | 1843 → **1824** |
| example2_231.real | MCT | example2 | 157 → **156** | 5654 → **5649** |
| in0_235.real | MCT | in0 | 338 → **334** | 20031 → **20027** |
| miller_11.real | MCT | Millergate | 5 → **5** | 17 → **9** |
| mini_alu_305.real | MCT | mini-alu | 20 → **19** | 60 → **59** |
| mod10_176.real | MCT | Modulo10Counter | 7 → **7** | 43 → **35** |
| pdc_307.real | MCT | pdc | 2080 → **2045** | 6500 → **6413** |
| sf_275.real | MCT | SampleFunction | 11 → **8** | 51 → **44** |
| spla_315.real | MCT | spla | 1709 → **1696** | 5925 → **5864** |
| sqr6_259.real | MCT | sqr6 | 81 → **80** | 1033 → **1012** |
| sqrt8_260.real | MCT | sqrt8 | 40 → **39** | 622 → **621** |
| urf1_278.real | MCT | UnstructuredReversibleFunction1 | 6761 → **6401** | 17030 → **16658** |
| urf2_154.real | MCT | UnstructuredReversibleFunction2 | 620 → **620** | 16152 → **16144** |
| urf2_277.real | MCT | UnstructuredReversibleFunction2 | 3144 → **3004** | 7111 → **6963** |
| urf3_279.real | MCT | UnstructuredReversibleFunction3 | 14075 → **13346** | 37631 → **36882** |
| urf4_187.real | MCT | UnstructuredReversibleFunction4 | 32004 → **31245** | 160020 → **155817** |
| urf5_280.real | MCT | UnstructuredReversibleFunction5 | 5097 → **4781** | 14607 → **14255** |
| urf6_281.real | MCT | UnstructuredReversibleFunction6 | 5088 → **4720** | 17161 → **16793** |
| x2_267.real | MCT | x2 | 38 → **38** | 625 → **609** |

## Layout

- `circuits/exact/`, `circuits/sampled/`: our .real files, named as RevLib's originals.
- `results/score.tsv`: every circuit, ours vs theirs; `results/revlib_table.tsv`: RevLib's table as scraped.
- `proofs/`: verifier output and exact-search receipts. `verifier/revverify.c`: standalone C11, `cc -O2`.
- `notes/clock.txt`: the UTC timeline.

Tools: our optimizer (private). The checking is public: `verifier/revverify.c` and `tools/verify_all.sh` re-check every record.
Credit: RevLib, R. Wille, D. Große, L. Teuber, G. W. Dueck, R. Drechsler (ISMVL 2008).

Current paper consistency: `make -f Makefile.paper proof`. Third-party data and software notices are in [licenses/](licenses/); credits and precise verification limits are in [PAPER.md](PAPER.md).
