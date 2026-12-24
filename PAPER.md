I Was Asleep for Most of This: RevLib and AlphaTensor-Quantum

# I Was Asleep for Most of This: Beating Six Feynman Strategies on Four GF Multipliers, and Auditing the RevLib Claims

Oct 23, 2026

> **Corrected scope:** all 130 retained classical comparisons have complete source-bound obligations. Fifty-two other previously claimed candidates fail on required outputs; they are withdrawn here and remain open circuit-repair obligations.

HereLiesScarlet (Michael David Brown), Lafayette, LA · here.lies.scarlet@gmail.com.
Affiliation: none, again. Last time nobody invited us. This time we brought employees, and they did not need to be invited either.

> A leaderboard that cannot lose entries is a press release.

*Sequel to “I Did Not Read the README” (doi:10.5281/zenodo.23486661). Technique numbers continue from that paper's #1 to #28.*

## Abstract

We report Clifford+T circuits using 103, 113, 139 and 177 T gates for GF(2^n), n = 7–10. On the same full-unitary inputs, six measured strategies in Matthew Amy’s Feynman return 217, 264, 351 and 410; our summed T-count is 57.2% lower. Our counts also improve AlphaTensor-Quantum’s published no-gadget counts of 104, 123, 161 and 196, under the stated wire and resource model. Public path-sum checks and the upstream Feynman verifier prove all four reference–candidate pairs equal with global phase retained. The classical audit changed the story: of 182 previously claimed RevLib comparisons, 52 have concrete failures on required outputs. Another 44 require explicit source-based contracts or repaired bindings, and 86 retain the outputs required by the literal file declaration. All 130 retained comparisons have completed their source-bound obligations: 98 exhaustive full-domain checks, 2 exhaustive care-domain checks and 30 checked DRAT proofs. Across this corrected set, collected baseline cost falls from 2,727,773 to 1,609,456, a 41.0% reduction under the stated contracts and cost table. We withdraw the previous blanket 182-entry and 45.2% aggregate claims. The original artifacts, acceptance records and counterexamples remain available as a repair ledger. The work used autonomous Claude and Codex agents; historical bookkeeping counted seven identities, without establishing a simultaneous-session count. The circuits and checkers are released; the compiler and search tools are not. Comparisons are against collected baselines, not an exhaustive certificate of the literature.

## 1. Introduction

RevLib (Wille et al., ISMVL 2008) is a standard library of reversible circuits. Each realization fixes its number of lines, constant inputs, garbage outputs and gate library. We price our comparisons with RevKit’s quantum-cost table. RevLib lists circuits from multiple publication years, including 2013; a publication date is not a cost-table update date. AlphaTensor-Quantum (Ruiz et al., Nature Machine Intelligence 2025) is Google DeepMind’s reinforcement-learning search for low T-count Clifford+T circuits. We compare its four published no-gadget multiplier results at n = 7 to 10, without claiming those are the only finite-field sizes it studied.

We ask two questions. How far below the published circuits can these two benchmarks go? And can we get there without the work being done by a person who understands it?

On the first, the multiplier improvements survive exact checks, cordic survives the literal-output audit, and 52 classical candidates fail on required outputs. A solver can prove the wrong specification perfectly. On the second, the answer is a long timeline (Section 3) in which the human mostly sleeps, names things and asks why it isn't running. In the first paper, the author did not read the README. He still has not. This time he did not read the proofs either; the agents did, and then they read each other's.

The author has no physics degree, no lab and no quantum computer, and worked from a chat window and a C compiler, as before. The author still cannot tell you what a qubit is. The SAT solver says UNSAT regardless.

## 2. Setup

**Files and comparison contracts.** We retain the downloaded `.real` bytes and their hashes. The original 182-row claim set is an audit input, not the current result count. A usable comparison fixes the free inputs and constants, required output functions, wire resources and gate-cost convention. The same function name or the same *lines_constants_garbage* triple is insufficient when the header binds the wrong outputs. We give no denominator for all distinct RevLib embeddings.

**What a win is.** Strictly lower cost than the collected comparison bar, together with an exact proof under an independently stated contract. Costs use RevKit’s quantum-cost table and the source gate-library restrictions. Constants and total wires stay fixed. For source-based corrections, both reference and candidate must satisfy the same named functions on the same care domain. A header repair cannot excuse a wrong required output.

**Literal declarations and source reconciliation.** RevLib’s [published format](https://www.revlib.org/doc/paper/08_ismvl_revlib.pdf), Section 3.1, associates garbage bits with outputs in their declared order; a `1` marks an ignored output. The old public verifier’s *strict* mode demanded both a garbage bit and the label `g`, sometimes comparing extra wires. Its *intended* mode chose a mask orientation using labels, constants and a small identity sample. Those rules were implementation choices, not evidence of author intent. An exhaustive or SAT proof under such a mask does not establish that the mask was right. The new classification starts with the literal contract and, where that conflicts with a published source function, requires an explicit source-derived obligation.

The 44 source-reconciled rows have recorded input/output bindings and explicit source-derived contracts. Most have exact checks of both circuits against the associated function. The two 32-bit bubblesort rows instead have checked reference–candidate miters on the 128 array outputs declared by the primary source; this proves pair equality on those required outputs, not separate execution of the source program. The set also includes a newly disclosed output permutation for `rd84_253`, not a claim that its old labels were correct. The original RevLib `in2` PLA could not be retrieved; that row uses the separately identified institutional MCNC artifact and an explicit positional binding, without claiming byte identity to the missing RevLib file. For `ex1010` and `inc`, proofs cover every specified care input for each output; behavior on source don’t-cares is unconstrained. The portable checker supports the binary `f`/`fd` subset used here, requires `.e`, and refuses other type values, unsupported directives and numeric aliases. Within that subset it follows the [original Espresso manual](https://www.cs.nthu.edu.tw/~cad/cad90/Problems/P5/espresso.5.pdf), page 2: `-` contributes to the don’t-care set under `fd`, `~` contributes to neither set, and don’t-care membership takes precedence over an overlapping on-set cube. The correction ledger records these contracts; neither a `g` label nor a convenient garbage count is sufficient justification.

**Cost evidence.** A fresh [cost audit](records/paper-evidence/cost-audit.json) reproduced all 182 original candidate costs and gate counts and their selected bars: 172 RevLib, six Maslov and four Lee sources. This remains valid arithmetic about those bytes, including the failed candidates; it does not make their functions correct. Separate [external-baseline checks](records/paper-evidence/external-baseline-proof.json) proved the six Maslov and four Lee comparisons under their recorded contracts and rejected ten final-output-NOT controls. Their use in a final result still depends on the contract classification in Section 6. Lee’s declaration lists use the reversed wire order stated in the public source notice, with gates and cost unchanged.

**Verifier.** `revverify` is one C file. Its parser, cost table and simulator share code lineage with the optimizer; the public miter encoder was separately written. It simulates every assignment of the free inputs when feasible, or writes a miter CNF. Within the supported classical or control-classical domain, an unsatisfiable miter establishes equality on the selected outputs. The restricted V/V+ model uses Z4 values and refuses unsupported superposed controls; a refusal is not a proof of physical non-equivalence. This is separate from full-unitary Clifford+T verification. Historical notes report a second private encoder, but the recovered dual-check ledgers are not bound to all current circuit bytes (Section 7). Current replay uses the public encoder, kissat and drat-trim; their exact versions and hashes belong in the replay receipt. For Clifford+T we use a path-sum verifier after Amy and the independent upstream Feynman implementation. QCEC is a separately recorded inconclusive attempt on the positive benchmark pairs, not additional proof.

**T-count benchmarks.** `gf2^n_mult.qc` from meamy/feynman at commit d2c382a2ab43a40a87f12f4255645bbb55f704f8: Clifford+T on exactly the benchmark's wires (21, 24, 27 and 30), no ancillas, no measurements, no gadgets, every wire an arbitrary input, equal as a full unitary; the completed checks retain global phase and report equality with phase factor 1.

### 2.1 The agents

Historical release bookkeeping counted five Claude identities and two manually recorded Codex agents. `tools/build_nfo.sh` counts distinct committing Claude identities in a two-hour window; a peak of three such identities is not a count or upper bound on simultaneous sessions. The historical account spans about 80 hours from 2026-10-20 01:11 UTC. Its 67-owner-message figure and operational timings are diary claims, not measurements independently reconstructed here. Some of the structure recorded in that account:

- **Autopilot, as the diary tells it.** After the owner asked "This is automation?" at 20:41 on 21 Oct, the notes report a loop by 20:42, repeated checks and a restart after the container reset at 23:42. These notes do not establish that an agent could recreate its own container or that it ran continuously without a session. They describe the intended recovery behavior: remember where the search was and resume when an environment is available.
- **The Manager admits work only through proofs.** The phase lane was landed on main through the project's manager, with its court passing (07508f0); five of a reviewer's bug reports were landed the same way (630a7a1), each with a test that the old code fails. Eleven board jobs closed with receipts, and the receipts got receipts.
- **Agents audit agents.** Codex-scarlet-v7 found two bugs in the Claude-built checker (a stale proof cache, and a cost that wraps at 63 controls). A reasoning agent found two bugs in the phase optimizer (a cheater that timed out was counted as caught). The checker's rewrite came with 16 tests; the old checker fails 14. The historical audit reports no affected files among 1,137 circuits tested.
- **Agents audit themselves.** The first fix for backwards garbage blessed an empty circuit as a 32-bit ALU (8 files); an agent noticed, and the rule was fixed. A later audit found the `g` bug that cost 17 rows (Section 7).
- **Leases.** One session's lease expired mid-task; another saved its branch by the rules and handed it back twelve minutes later.
- **The human.** The diary records questions of the form "why isn't it running". The container was, mostly, dead because nobody was talking to it. He also named the techniques, supplied the parity structure that took sym9 from 2,077 to 199 at the time, and asked for the white paper that this is.

## 3. The timeline, briefly

| when (UTC) | what happened |
|---|---|
| 20 Oct, hours 0-8 | RevLib cost discrepancies investigated; garbage orientation questioned; the diary reports four small-circuit optima, without recovered lower-bound receipts; owner and machine asleep |
| 20 Oct, hours 9-14 | first container restart at about T+08:49; first records; hwb7 to hwb9 beaten (the garbage-line versions were later taken back; the 0-garbage ones stand); 49, then 106 records |
| 20 Oct, hours 14-18 | second restart at about T+15:46; one agent finds a bug in another's work, fixed in six minutes; the owner's parity structure applied; historical count reaches 183 at about T+17:13 |
| 20 Oct, hour 18 | the diary reports dual-encoder SAT checks; recovered historical ledgers cover 77 of the 81 SAT names in the pre-reconciliation claim set, without binding those checks to every current artifact |
| 21-22 Oct | the autopilot; a second prover for Clifford+T; Richard, the phase optimizer, scores 0 records; the multipliers arrive (gf2^7 at 103 T at 20:31 on the 22nd, one T under AlphaTensor-Quantum, "the smallest margin we own") |
| 22-23 Oct | historical audit reports 27 withdrawals and a count of 183; the later CP 2024 comparison removes the decoder and leaves 182 for the specification audit; that audit then finds 52 required-output failures |

## 4. The headline: cordic, and the multipliers

**cordic.** The collected baseline costs 349,522; ours costs 1,778, a 99.5% reduction. The 25 wires include two fixed inputs. The new exhaustive check verifies the outputs required by the original forward literal garbage mask on all 2^23 free-input assignments, using header-only normalization to express that contract to the checker. The old strict mode compared additional wires and failed; that stronger implementation-specific test was not the published function contract. The corrected obligation, hashes and result belong to the retained audit evidence.

**The multipliers.** Under the rules of Section 2, the T-counts are:

| n | ours | AlphaTensor-Quantum, no gadgets | lower by | Vandaele, binary field + FastTODD | Vandaele, FastTODD |
|---|---:|---:|---:|---:|---:|
| 7 | **103** | 104 | 1 | 111 | 155 |
| 8 | **113** | 123 | 10 | 135 | 205 |
| 9 | **139** | 161 | 22 | 185 | 257 |
| 10 | **177** | 196 | 19 | 207 | 315 |

Our circuits start from AlphaTensor-Quantum’s published no-gadget finite-field decompositions; that starting material is theirs, and we cite it for the same reason a bank cites its customers. The pinned archive is `decompositions/multiplication_finite_fields_no_gadgets.npz` at commit `3def81a2a42666416a4a8041eea6e1bc98bc8e9f`, SHA-256 `281de9162aeeacb9316d974e957e3a9810130f328749e2874e1981df7f16528b`. The GF(2^7) construction adapts its 104-factor decomposition; the larger constructions use the small-field factors. Fresh public phase replay on 23 October 2026 returned EQUAL for all four full-unitary comparisons, confirmed the listed T-counts, and returned NOT_EQUAL after deleting the first T gate from each candidate. The source-bound [phase court receipt](records/paper-evidence/phase-court.json) and [raw log](records/paper-evidence/phase-court.log) record the checks. Fresh MQT QCEC 3.11.0 checks established no additional benchmark equivalence: all four ZX checks were inconclusive (`probably_not_equivalent` is not a proved counterexample), and exact decision-diagram attempts on n = 7 and 10 were externally stopped after 610 and 60 seconds (internal limits 599 and 59 seconds). Exact decision-diagram checks did distinguish each candidate from its first-T deletion. The [QCEC receipt](records/paper-evidence/qcec-probes.json) preserves all configurations and outcomes. T-count is the only quantity optimized; CNOT counts are not (1,276, 5,438, 10,083 and 3,903). Gate counts are 1,522, 5,679, 10,489 and 4,320.

## 5. Techniques

This paper continues the numbering of the first. **This work used 21 named techniques and implementations, #29 to #49, described below. The names do not establish that the underlying methods are new.** It also reused seven from the first paper: #2 The Kaitlyn Proposal, #7 What Big Parity Doesn't Want You to Know, #21 Toffolis Without Jurisdiction, #22 Musical Chairs, #23 Unsupervised Optimism, #25 Squatter's Rights and #28 Turning It Off and On Again (in the reversible-circuit lane; we found no use of the first paper's techniques in the Clifford+T lane). The ledger these descriptions come from, as it stood at commit 023d368 of our private repository, hashes to SHA-256 `ed40be4a2f38c612363654feb274be678b6a67e4abd561498e7a18574ae3cdb4`. Witchcraft(TM), the toolchain that contains them, is the register's other row and is not a technique. All 22 names, like the first paper's 28, were chosen by the author, on the principle that a name should be what a technique feels like. The agents were then asked what each one meant.

**Prior art.** The principles have published precedents; our contribution is the implementation, combination and checked artifacts described here, subject to the attribution below. Close published work we credit: iterated local search (Lourenco, Martin and Stutzle, 2003) for Etch A Sketch; exact and meet-in-the-middle synthesis (Grosse et al., 2009; Amy et al., 2013) and A* (Hart, Nilsson and Raphael, 1968) for Through the Looking Glass; EXORCISM-style cube moves (Mishchenko and Perkowski, 2001) and XOR-AND-XOR forms (Bernasconi et al., 2023) for I Think This Is XOR Math and Tunnel Vision; template matching (Maslov, Dueck and Miller, 2005) and SAT sweeping (Kuehlmann et al.) for Holy Water and Allegedly (Confirmed); phase-polynomial T-count optimization (T-par, Amy, Maslov and Mosca, 2014; TODD, Heyfron and Campbell, 2018) for Richard; the V and V+ decompositions of Barenco et al. (1995) for Victoria's Secret; temporary logical-AND with measurement-based uncompute (Gidney, 2018) for Goodwill Hunting; path sums (Amy, 2019), QCEC (Burgholzer and Wille, 2021), kissat and DRAT-trim for Maury; AlphaTensor-Quantum (Ruiz et al., 2025) as the starting material of Field of Dreams. Tournament selection is classical (Goldberg and Deb, 1991). The review behind these credits was a bounded literature search, not a proof that no other source exists. Uno Reverse Card’s displayed identity follows from C XOR (C AND x) = C AND NOT x and belongs alongside the mixed-polarity template and ESOP literature. A geometrically shrinking perturbation schedule does not by itself establish novelty for Last Dance. The full private algorithms have not received a complete prior-art comparison. Papakonstantinou (2026) also describes bounded-window synthesis, NCV optimization and local search. We make no priority claim for these principles.

| # | Technique | What it does |
|---|---|---|
| 29 | Field of Dreams | Builds a GF(2^n) multiplier through a tower of smaller fields, seeded with published small-field decompositions |
| 30 | Kevin Gates | Census of the states a circuit can reach: deletes gates that can never fire, demotes controls the reachable states make redundant, shares repeated AND products and recolours helper lines |
| 31 | Etch A Sketch | Iterated local search: swaps random commuting gates, re-converges, and keeps equal-cost moves |
| 32 | Through the Looking Glass | Exact A* search over windows of up to five lines, priced by the real cost table |
| 33 | Maury: You Are NOT the Circuit | The verification regime: public miter encoding, kissat and drat-trim, obligation hashes binding circuit, reference, interpretation and tools, and deliberately wrong controls; historical second-encoder checks are separately scoped |
| 34 | Victoria's Secret | Decomposes V and V+ gates into their square-root-of-NOT parts and merges powers of V |
| 35 | Uno Reverse Card | Rewrites T(C) and T(C+x) on one target as NOT x, T(C+x), NOT x |
| 36 | Tunnel Vision | Resynthesizes each output from its own cone and parity structure, ignoring the rest |
| 37 | Goodwill Hunting | Reuses a checked AND and rewrites blocks that are measured out, on the first paper's circuits |
| 38 | Google Translate | Compiles a classical record to Clifford+T; phase-free X/Toffoli outputs can use SAT, while phase-bearing outputs require a phase-aware proof route |
| 39 | Tetris | A lookup-table mapping method for large combinational circuits |
| 40 | Last Dance | A chirped schedule for the tournament: the perturbation shrinks by a constant ratio each round |
| 41 | Battle Royale | The tournament: every candidate is judged on every input, a planted cheater must be caught each round, the last circuit standing is kept |
| 42 | Richard | The phase optimizer for Clifford+T circuits |
| 43 | Parallax | A second view of the phases, placing each at the last occurrence of its parity |
| 44 | Speed Dating | Chooses a cut by building the real circuit for the best-scoring cuts and comparing |
| 45 | Don't Ask, Don't Tell | Rebuilds the visible phases at one cut and ignores unreachable input patterns |
| 46 | Allegedly (Confirmed) | Keeps a merge guessed from sampled agreement only if it is proven |
| 47 | The Old College Try Hard | The baseline pass with additional effort, reported as its own column |
| 48 | Holy Water | Reduces a rewrite-rule set to the rules that do work |
| 49 | I Think This Is XOR Math (Nailed It) | Rewrites arithmetic and symmetric structure as sums of AND-products over XOR |

Suggested usage: "We then used Speed Dating, followed by Last Dance." Retained RevLib comparisons must carry their corrected, explicit contract; this is not a rule for every experiment. Google Translate can introduce a borrowed line and test all-wire behavior, and Goodwill Hunting uses measured-block assumptions. These require their own resource and proof models. The historical producer ledger attributes the following results; each classical circuit now needs the contract status in Section 6: Holy Water produced 9symml (14,193 to 176) and sym9 (2,077 to 176); #7 took C7552 to 440; Field of Dreams produced the four multipliers; in the T-count lane, Speed Dating with Don't Ask, Don't Tell won on 16 of 33 circuits, Allegedly (Confirmed) on 6 (the Barenco family 224 to 72, which ties Maslov's 2016 construction and is not a record), The Old College Try Hard on 2 alone, Battle Royale's later rounds on 1 (hwb8, by one T), and Parallax on none of the 33. Richard holds zero records. We have no per-technique totals for the RevLib records and give none. Google Translate’s historical ledger records 175 equal results among 213 compilations. Of 126 optimized outputs marked equal, 124 have numeric T-counts: 118 strict reductions and six ties; two lack counts. Across the 124 numeric rows, the total falls from 306,978 T to 136,568 (55.5%). That ledger predates the withdrawals and specification reconciliation. A compiler-equivalence check can preserve an already wrong classical function; these figures do not certify source-function correctness or a win over Feynman. Section 6.2 is the separate direct Feynman experiment.

## 6. Results

The historical 182 candidates are retained as a repair ledger. They are classified by obligations and counterexamples, rather than by the selected masks that originally accepted them.

<!-- paper-publication-status: released-source-bound -->
<!-- paper-scope:start
audited=182
literal_compatible=86
source_reconciled=44
required_output_failures=52
potentially_retainable=130
completed=130
pending=0
publication=released
paper-scope:end -->

| disposition | entries | meaning |
|---|---:|---|
| Literal-compatible | 86 | Contract includes every output required by the original forward literal declaration; fresh proof status is tracked separately. |
| Source-reconciled | 44 | Explicit source-derived contract or repaired binding; row evidence either checks both circuits against the function or checks pair equality on source-declared required outputs. |
| Required-output failure | 52 | Concrete counterexample; excluded from any certified improvement count. |

At this frozen snapshot, 130 entries have completed their exact source-bound obligations and 0 remain pending. The completed set comprises 98 full-domain exhaustive checks, 2 care-domain exhaustive checks and 30 checked DRAT proofs. The source-bound [disposition ledger](records/paper-evidence/current-182-disposition.json) gives every candidate/reference hash, binding, verdict and receipt. Its deterministic join to the cost audit gives 2,727,773 for the collected baselines and 1,609,456 for the candidates, a 41.0% reduction under this exact scope. The former 14,391,789-to-7,891,129 total and 45.2% reduction included failed circuits and are withdrawn as a result claim.

Two different mistakes must stay separate. A malformed source header can be repaired by proving the specified function with an explicit binding. A candidate that returns the wrong value on a required output cannot. Fifty rows have legal-input reference–candidate witnesses on outputs required by the associated source; this does not independently prove that every reference implements its complete source program. The other two are `varops_16_350` and `varops_32_351`: on the all-zero input, the source and reference produce x = 65,534 and 4,294,967,294, respectively, while the candidates produce zero. The old large-ALU winner tables included required-output failures and are removed. The 32-bit ALU joke did not survive the output check.

### 6.1 Collected baselines

RevLib, the Maslov collection and Lee et al. remain credited for the exact comparison files. Their costs are not a complete catalogue of the literature. For hwb7, hwb8 and hwb9 without garbage outputs, the collected files reprice to 1,847, 5,136 and 12,707, and the candidate files cost 1,539, 4,451 and 12,047. Maslov maintains the collection; the selected constructions are credited to Zakablukov, whose paper reports different costs (1,728, 4,852 and 12,278). Page figures, author figures and artifact recosts must not be conflated, and inclusion in the retained result set still requires the completed scoped proof. For the multipliers, Vandaele’s FastTODD reports 155, 205, 257 and 315, and binary-field plus FastTODD reports 111, 135, 185 and 207. Our counts are lower by factors of 1.5–1.8 and 1.1–1.3, respectively, under the stated resources.

### 6.2 We actually ran Feynman

Richard Feynman wrote *Simulating physics with computers* in 1982 [45]. Matthew Amy wrote Feynman, the toolkit [32]. We named an optimizer Richard, and it contributed zero published records. The naming strategy did better than the optimizer. The four multiplier records came from Field of Dreams and its recorded construction lineage.

This time the comparison is with the software itself. We built Feynman at commit `d2c382a2ab43a40a87f12f4255645bbb55f704f8` and ran its `-O2`, `-O3`, `-O4`, `-apf`, `-qpf` and `-ppf` strategies on the same four reference circuits. The last three include Amy and Lunderville’s affine, quadratic and polynomial relational analyses [46]. The build needed one explicit `Control.Monad (liftM, msum)` import for GHC 9.6.6; the exact patch and dependency versions are in the receipt. Every strategy completed successfully.

| strategy | GF(2^7) T | GF(2^8) T | GF(2^9) T | GF(2^10) T |
|---|---:|---:|---:|---:|
| Feynman `-O2` | 217 | 264 | 351 | 410 |
| Feynman `-O3` | 217 | 264 | 351 | 410 |
| Feynman `-O4` | 217 | 264 | 351 | 410 |
| Feynman `-apf` | 217 | 264 | 351 | 410 |
| Feynman `-qpf` | 217 | 264 | 351 | 410 |
| Feynman `-ppf` | 217 | 264 | 351 | 410 |
| Field of Dreams / released circuits | **103** | **113** | **139** | **177** |

The best measured Feynman total is 1,242 T gates; ours is 532, a 57.2% reduction. We counted `T` and `T*` after checking that no undecomposed non-Clifford primitive escaped the count. All 3n wires are arbitrary inputs and observed outputs, with unchanged wire order and no extra ancillas or measurement. This explicitly strengthens the original benchmark headers, which list only the a and b registers as inputs. Our public path-sum checker proved all 24 optimized outputs equal to both the reference and our circuit, including global phase: 48 positive checks. Removing the first T gate from each optimized output gave 24 rejected controls. Separately, the current upstream `feynver` proved all four raw reference–candidate pairs equal with global phase retained. Its four deletion probes were inconclusive rather than accepted; the public checker establishes their inequality. The [comparison receipt](records/paper-evidence/feynman-current/feynman-current-comparison.json) preserves the commands, inputs, outputs, hashes, build patch and logs. This is a measured win on four selected circuits against six explicit strategies; it is not an optimality claim or a result for the entire Feynman suite.

## 7. Stricter evaluation: what we found wrong

Nobody caught these for us. Agents found these by auditing circuits, reference files and the literature, and then took the claims back. A leaderboard that cannot lose entries is a press release.

| finding | effect |
|---|---|
| **Required-output audit.** The selected garbage mask hid observable failures in 52 of the 182 remaining candidate files. Primary-source reconciliation established 44 other explicit contracts. | 52 excluded from certified improvements; original acceptance and counterexample records preserved. |
| **Verifier `g` bug.** The intended-reading check treated any output named `g` as a garbage marker. In 17 RevLib files `g` is an ordinary variable, so a line was never compared (plus63mod4096_163 differs from RevLib on 128 of 4,096 inputs). | 17 claims withdrawn: 4gt4-v0_73, ham7_106, ham7_299, ham15_109, ham15_298, hwb7_302, hwb8_303, hwb9_304, cycle10_2_110, cycle10_293, cycle17_3_112, and six plus63/127mod rows |
| **Jung2021-reachable.** Jung and Choi (2021), Tables 8 and 9, publish 19, 13, 18 and 22 for the 4gt family. Historical checks led to the withdrawals; we do not treat the old reproduction note as a fresh receipt. | 4gt4-v0_72, 4gt5_77, 4gt10-v1_81, 4gt12-v0_86 withdrawn |
| **Wang2015 hwb6 = 102.** Wang et al. give 102 in RevKit's table for a circuit we rebuilt and checked. Ours is 103. | hwb6_56 withdrawn |
| **rd32_271 is wrong against its source**, rd32_272. | rd32_271 withdrawn |
| **cpu_register sibling.** RevLib lists a same-size sibling at 2,232; our 9,716 could not be verified against an unobtainable file. | cpu_register_16_332 withdrawn |
| **arb8_322.** Our reference was a 39-line file RevLib does not serve; RevLib's has 60 lines and ours differed on 219 of 256 inputs. | withdrawn 2026-10-22 |
| **CP 2024 decod24-enable = 18.** Jung, Dalmeijer and Van Hentenryck publish the six-gate circuit in Appendix C, Figure 11. We transcribed it and checked every input against RevLib's decod24-enable_125, with the same six wires, constants and outputs. Ours costs 19. | decod24-enable_125 withdrawn |
| **Proofs older than the verifier fix.** | alu_flat_32_457, mult_stmts_32_345 withdrawn pending a new proof |

The historical audit removed 26 files on 2026-10-23 and arb8_322 the day before. The later literature repair removes decod24-enable_125 as well. Four sampled ALU rows are unclaimed; sampling is a test, not a proof. Those withdrawals left 182 entries for the new specification audit, which then found the 52 required-output failures above. The original acceptance is retained as evidence of what the earlier checker accepted; the repair ledger records that those same candidate bytes are wrong under the required contract. It is not an obsolete ledger that can be discarded when the prose changes. Other unclaimed rows include mini-alu, mod10 and urf6 (Section 8).

**Dual encoders.** The historical account says SAT obligations were checked by two encoders. Recovered dual-encoder ledgers cover 77 of the 81 SAT names in the pre-reconciliation claim set, but do not bind all checks to the current candidate, reference and tool bytes. They support an account of prior checks, not a current two-encoder certification. The public parser, simulator and cost code also share optimizer lineage. **DRAT.** A solver’s UNSAT exit status is not a checked certificate. The public ledger’s older `UNSAT_EQUAL` labels do not by themselves mean DRAT was replayed. The earlier paper’s 5.2 GB proof and full-replay timing remain historical reports without recovered raw receipts. The final 30 DRAT statuses bind exact CNF, proof and checker hashes to verification logs and receipts, but this release is not a standalone certificate-replay package. Five certificates from an earlier compatible campaign were deleted by its original public runner after checking; their recorded hashes and checker logs remain. The other current certificate bytes were retained during the audit but are not vendored here. **Our replay script lied.** It once checked only the solver’s exit code. The corrected script takes drat-trim as a fourth argument and records `UNSAT_DRAT_VERIFIED` only after checking the proof. Its controls include a fake solver that exits 20 with an empty proof. Later repairs bind the cache to both circuits, the output interpretation and tool identities, and check coverage. **Planted cheaters.** Deliberately wrong circuits must be refused; a prover that has never caught a cheater has not been tested. **Maury.** Technique #33 is the regime under one name: an optimizer’s claim is the beginning of an argument.

## 8. Comparison with other work

| circuit | published | ours | source | note |
|---|---:|---:|---|---|
| mini-alu 4_0_0 | 16 | 26 | Szyprowski and Kerntopf | reported literature cost; decomposition/merging cost convention needs matching; no claim |
| Modulo10Counter 4_0_0 | 21 | 25 | Szyprowski and Kerntopf | no claim; their decomposition/merging cost convention needs matching; an optimality certificate for our 25 was not recovered |
| urf6 15_0_0 | 16,687 | 16,793 | Saeedi, Sedighi and Saheb Zamani, Table 3 | author-reported cost; artifact recost and equivalence not independently repeated here; no claim |
| hwb5 5_0_0 | 71, author-reported | 73 | X. Wang, Maslov page | their circuit recosts to 77 in RevKit's table |
| plus63mod4096, plus63mod8192, plus127mod8192 | 6,785 reported / 4,943 recost; 16,580; 16,455 | rows withdrawn | Wang et al. 2015 | |
| Negative-control and template optimization | per-paper values | — | Datta 2013; Schönborn 2014; Rahman and Rice 2016; Bandyopadhyay 2020 | relevant prior work; the earlier grouped claim of 13 lower circuits lacks a complete per-row embedding and cost reconciliation, so no ranking |
| GF(2^n), n = 7 to 10 | 44, 58, 70, 92 | 103, 113, 139, 177 | AlphaTensor-Quantum with gadgets | gadgets are a different model |
| GF(2^7), GF(2^8) | 96; 116 | 103; 113 | arXiv:2605.15476 (clean ancillas) | lower at n = 7, higher at n = 8; n = 9, 10 not reported |

We make no urf4 claim against Lee et al. The earlier 68,933 figure has no recovered versioned input and replay receipt, so we do not use it as a baseline or assert from it that their function differs. Four ALU rows were tested on 1,048,576 sampled inputs and are unclaimed.

The bounded literature search missed papers. Jung, Dalmeijer and Van Hentenryck report RevLib quantum costs in CP 2024 and Constraints (2026); Jung and Choi report a new synthesis model in INFORMS Journal on Computing (2025). BDD2Seq (AAAI 2026) and QuantumEvo (2026) also report RevLib results. Their BDD ordering can change the reversible embedding and ancilla count, so a function name and a smaller number do not by themselves establish a like-for-like improvement. We compare a row only after matching the input constants, required outputs, wire count and gate-cost convention. This is a checked collection of baselines, not a complete catalogue of the literature; the repair also used the primary sources of Szyprowski and Kerntopf, Saeedi et al., Zakablukov, Wang et al., AlphaTensor-Quantum, Vandaele, and Wang, Yu, Wu and Cong. Source identification does not mean that every circuit in each paper has been exhaustively compared. In one case the match is decisive: CP 2024 Figure 11 gives a six-wire decod24-enable circuit costing 18; its six gates agree with RevLib’s reference on all eight allowed inputs. Our 19 is no longer a claim. The rd53 and decod24-v1 examples in that work use different wire counts from the similarly named rows here, so those names alone do not decide a ranking.

## 9. Limitations

- **Baselines.** We collected them. A smaller equivalent published circuit under the same resource and cost rules falsifies a best-published claim; the comparisons here are scoped to the collected, checked files. The literature search is incomplete.
- **Cost model.** RevKit's table prices everything; other papers use other cost models, and where their circuit was available we re-priced it. Historical matching notes contain 81 distinct matched source names; the reported 173-file input inventory and all matching receipts were not recovered, so that ratio is not a fresh audit result.
- **Rules.** Ancilla, gadget and mixed-polarity papers play different games and are listed, never ranked. The multipliers beat AlphaTensor-Quantum under no ancillas, no measurements and no gadgets, and nowhere else.
- **Thin margins.** n = 7 is lower by one T.
- **Trusted base.** The explicit function contract and binding, parsers, verifier, CNF encoder, kissat and drat-trim. Correct SAT solving cannot repair a wrong specification. The public classical parser and simulator share optimizer lineage; independent source-function tests and the separate upstream Feynman implementation add evidence but do not erase that lineage.
- **Independent checks.** Current upstream Feynman proves all four multiplier reference–candidate pairs equal with global phase retained. Its four first-T-deletion probes return Inconclusive, not an inequality proof; public path-sum checks prove those controls different. QCEC established no positive benchmark equivalence. Historical simulation-based probable-equivalence logs and bounded QCEC attempts remain separately documented.
- **Novelty.** The techniques were checked against a bounded set of sources; a bounded search is not proof that nothing else exists.
- **Understanding.** As in the first paper, the author declines to say what a Hamiltonian is, and the grader never asked. The agents' journal records that one of them, on first meeting the word Toffoli, took it for a dessert.

## 10. Artifacts and acknowledgments

Artifacts are at github.com/HereLiesRepo/HereLiesRevLib, including circuit candidates that failed the audit and are retained for repair. Presence in the repository is not a correctness claim. The release includes `records/RECORDS.tsv`, `records/PROOFS.tsv` (a SHA-256, verdict and solve time per circuit), `verifier/revverify.c`, the path-sum verifier and the phase records. The Lee-derived files under `records/cc-by-nc-sa/` carry that directory’s scoped CC BY-NC-SA 4.0 notice. The copied Feynman benchmark requires Matthew Amy’s exact BSD-3-Clause notice; the AlphaTensor-Quantum decomposition data are CC BY 4.0, with pinned source and adaptations credited. See [Feynman’s license](licenses/Feynman-LICENSE.txt), [AlphaTensor-Quantum’s attribution notice](licenses/AlphaTensor-Quantum-NOTICE.txt) and [the CP 2024 transcription notice](licenses/CP2024-Figure11-NOTICE.txt). These upstream notices are not a blanket license for every file. The compiler and search tools are not released.

```
cc -O2 -o revverify verifier/revverify.c
sh tools/verify_all.sh <directory of RevLib .real files> <path to kissat> out.tsv <path to drat-trim>
make -f phase/Makefile.phase proof
make -f Makefile.paper proof
```

The legacy all-row runner does not by itself express every repaired source contract. The released classical scope therefore uses complete source-bound obligation receipts, including `EQUAL_EVERY_CARE_INPUT` where appropriate. The original selected-mask acceptance remains archived. In the legacy runner, without the fourth argument, SAT rows report `UNSAT_EQUAL`, which is only the solver’s exit code. Read the complete verdict table and coverage, not merely the script’s process exit status. All 130 retained scoped rows now have complete exact tool-bound receipts. The previous account reported a 183-row run with result hash `9c79c19fba18a776bb5cb54652450361858ce865b1f9d7ca79258395bcd0bcb8`, but its result bytes were not recovered; we do not present its 3,159-second wall time as reproduced evidence. Historical solve-time fields are not fresh measurements. Memory was not measured. The refreshed phase court passed all four EQUAL checks, all four dropped-T NOT_EQUAL controls, the shared verifier controls, and 30 malformed-input refusals for each phase checker in 5.4 seconds; see the source-bound phase court receipt.

**Credits.** RevLib is the work of Robert Wille, Daniel Große, Lisa Teuber, Gerhard W. Dueck and Rolf Drechsler; RevKit is the work of Mathias Soeken, Stefan Frehse, Robert Wille and Rolf Drechsler. Dmitri Maslov maintains the benchmark collection, whose individual circuit authors include Dmitry V. Zakablukov. Hochang Lee, Kyung Chul Jeong, Daewan Han and Panjin Kim supplied the tensor-decomposition circuits used here. The starting multiplier decompositions are AlphaTensor-Quantum's (Ruiz et al.), from the pinned no-gadget finite-field archive. Matthew Amy distributes the Feynman benchmarks and toolkit; Matthew Amy and Joseph Lunderville supply the cited relational analyses used by the measured current strategies; the original finite-field multiplier family also credits Donny Cheung, Dmitri Maslov, Jimson Mathew and Dhiraj K. Pradhan. Distribution, original construction and our later optimization are separate contributions. Vandaele's FastTODD and Wang, Yu, Wu and Cong's exact-T library are compared under their stated resource models. Prior work on the optimization methods is credited in Section 5.

**AI assistance.** The circuits, the verifiers, the corrections to the circuits and the verifiers, and the audits were produced by AI coding agents: Claude (Anthropic) and Codex (OpenAI), historically counted as seven identities. Machine verdicts, historical diary reports and literature figures are distinguished above; an agent’s account is not itself a proof receipt. The author supplied the names, the parity structure, the insistence on a release note in a particular voice, and the question "is it running", and has still not looked up what a DRAT proof is. He was asleep for most of this, and the ledger agrees.[^usage]

[^usage]: We wanted to do more, but ran out of usage (*cough* Anthropic *cough*).

## References

1. R. Wille, D. Große, L. Teuber, G. W. Dueck, and R. Drechsler. RevLib: An Online Resource for Reversible Functions and Reversible Circuits. 38th International Symposium on Multiple-Valued Logic (ISMVL), 220–225, 2008. DOI:10.1109/ISMVL.2008.43.
2. Dmitri Maslov. Reversible Logic Synthesis Benchmarks Page. https://reversiblebenchmarks.github.io/ (accessed 23 October 2026; page last updated 8 July 2021).
3. Hochang Lee, Kyung Chul Jeong, Daewan Han, and Panjin Kim. An Algorithm for Reversible Logic Circuit Synthesis Based on Tensor Decomposition. ACM Transactions on Quantum Computing 5(3), Article 15, 1–28, 2024. DOI:10.1145/3673242; arXiv:2107.04298.
4. Marek Szyprowski and Paweł Kerntopf. Reducing Quantum Cost in Reversible Toffoli Circuits. Proceedings of the Reed-Muller 2011 Workshop, 127–136, 2011. arXiv:1105.5831v2.
5. Xiaoxiao Wang, Licheng Jiao, Yangyang Li, Yutao Qi, and Jianshe Wu. A Variable-Length Chromosome Evolutionary Algorithm for Reversible Circuit Synthesis. Journal of Multiple-Valued Logic and Soft Computing 25(6), 643–671, 2015.
6. Jihye Jung and In-Chan Choi. A multi-commodity network model for optimal quantum reversible circuit synthesis. PLOS ONE 16(6), e0253140, 2021. DOI:10.1371/journal.pone.0253140.
7. Kamalika Datta, Gaurav Rathi, Robert Wille, Indranil Sengupta, Hafizur Rahaman, and Rolf Drechsler. Exploiting Negative Control Lines in the Optimization of Reversible Circuits. Reversible Computation (RC 2013), LNCS 7948, 209–220, 2013. DOI:10.1007/978-3-642-38986-3_17.
8. Eleonora Schönborn, Kamalika Datta, Robert Wille, Indranil Sengupta, Hafizur Rahaman, and Rolf Drechsler. Optimizing DD-based synthesis of reversible circuits using negative control lines. DDECS 2014, 129–134. DOI:10.1109/DDECS.2014.6868776.
9. Md Zamilur Rahman and Jacqueline E. Rice. Template Matching with Ranking for Toffoli Circuits. International Journal of Computer and Information Technology 5(1), 18–24, January 2016.
10. Chandan Bandyopadhyay, Robert Wille, Rolf Drechsler, and Hafizur Rahaman. Post Synthesis-Optimization of Reversible Circuit using Template Matching. 24th International Symposium on VLSI Design and Test (VDAT), Article 9190279, 2020. DOI:10.1109/VDAT50263.2020.9190279.
11. Francisco J. R. Ruiz, Tuomas Laakkonen, Johannes Bausch, Matej Balog, Mohammadamin Barekatain, Francisco J. H. Heras, Alexander Novikov, Nathan Fitzpatrick, Bernardino Romera-Paredes, John van de Wetering, Alhussein Fawzi, Konstantinos Meichanetzidis, and Pushmeet Kohli. Quantum circuit optimization with AlphaTensor. Nature Machine Intelligence 7(3), 374–385, 2025. DOI:10.1038/s42256-025-01001-1; arXiv:2402.14396.
12. Vivien Vandaele. Lower T-count with faster algorithms. Quantum 9, 1860, 2025. DOI:10.22331/q-2025-09-16-1860; arXiv:2407.08695v2.
13. Hanyu Wang, Mingfei Yu, Xinrui Wu, and Jason Cong. Quantum Circuit Synthesis Using an Exact T Library. arXiv:2605.15476v1, 2026.
14. Luke E. Heyfron and Earl T. Campbell. An efficient quantum compiler that reduces T count. Quantum Science and Technology 4(1), 015004, 2019 (published online 12 September 2018). DOI:10.1088/2058-9565/aad604; arXiv:1712.01557.
15. Matthew Amy, Dmitri Maslov, and Michele Mosca. Polynomial-time T-depth optimization of Clifford+T circuits via matroid partitioning. IEEE Transactions on Computer-Aided Design of Integrated Circuits and Systems 33(10), 1476–1489, 2014. DOI:10.1109/TCAD.2014.2341953; arXiv:1303.2042.
16. Matthew Amy. Towards Large-scale Functional Verification of Universal Quantum Circuits. Proceedings QPL 2018, EPTCS 287, 1–21, 2019. DOI:10.4204/EPTCS.287.1; arXiv:1805.06908.
17. Lukas Burgholzer and Robert Wille. Advanced Equivalence Checking for Quantum Circuits. IEEE Transactions on Computer-Aided Design of Integrated Circuits and Systems 40(9), 1810–1824, 2021. DOI:10.1109/TCAD.2020.3032630; arXiv:2004.08420.
18. Armin Biere, Katalin Fazekas, Mathias Fleury, and Maximillian Heisinger. CaDiCaL, Kissat, Paracooba, Plingeling and Treengeling Entering the SAT Competition 2020. In SAT Competition 2020—Solver and Benchmark Descriptions, University of Helsinki Department of Computer Science Report Series B, B-2020-1, 50–53, 2020.
19. Nathan Wetzler, Marijn J. H. Heule, and Warren A. Hunt Jr. DRAT-trim: Efficient Checking and Trimming Using Expressive Clausal Proofs. Theory and Applications of Satisfiability Testing—SAT 2014, LNCS 8561, 422–429, 2014. DOI:10.1007/978-3-319-09284-3_31.
20. Alan Mishchenko and Marek Perkowski. Fast Heuristic Minimization of Exclusive-Sums-of-Products. Workshop on Applications of the Reed-Muller Expansion in Circuit Design (RM 2001), 242–250, August 2001.
21. Andreas Kuehlmann, Viresh Paruthi, Florian Krohm, and Malay K. Ganai. Robust Boolean reasoning for equivalence checking and functional property verification. IEEE Transactions on Computer-Aided Design of Integrated Circuits and Systems 21(12), 1377–1394, 2002. DOI:10.1109/TCAD.2002.804386.
22. Anna Bernasconi, Alessandro Berti, Valentina Ciriani, Gianna M. Del Corso, and Innocenzo Fulginiti. XOR-AND-XOR Logic Forms for Autosymmetric Functions and Applications to Quantum Computing. IEEE Transactions on Computer-Aided Design of Integrated Circuits and Systems 42(6), 1861–1872, 2023. DOI:10.1109/TCAD.2022.3213214.
23. Dmitri Maslov, Gerhard W. Dueck, and D. Michael Miller. Toffoli network synthesis with templates. IEEE Transactions on Computer-Aided Design of Integrated Circuits and Systems 24(6), 807–817, 2005. DOI:10.1109/TCAD.2005.847911.
24. Daniel Große, Robert Wille, Gerhard W. Dueck, and Rolf Drechsler. Exact Multiple-Control Toffoli Network Synthesis With SAT Techniques. IEEE Transactions on Computer-Aided Design of Integrated Circuits and Systems 28(5), 703–715, 2009. DOI:10.1109/TCAD.2009.2017215.
25. Matthew Amy, Dmitri Maslov, Michele Mosca, and Martin Roetteler. A meet-in-the-middle algorithm for fast synthesis of depth-optimal quantum circuits. IEEE Transactions on Computer-Aided Design of Integrated Circuits and Systems 32(6), 818–830, 2013. DOI:10.1109/TCAD.2013.2244643; arXiv:1206.0758.
26. Peter E. Hart, Nils J. Nilsson, and Bertram Raphael. A Formal Basis for the Heuristic Determination of Minimum Cost Paths. IEEE Transactions on Systems Science and Cybernetics 4(2), 100–107, 1968. DOI:10.1109/TSSC.1968.300136.
27. Helena R. Lourenço, Olivier C. Martin, and Thomas Stützle. Iterated Local Search. In Fred Glover and Gary A. Kochenberger (eds.), Handbook of Metaheuristics, International Series in Operations Research & Management Science 57, 320–353, 2003. DOI:10.1007/0-306-48056-5_11; arXiv:math/0102188.
28. Adriano Barenco, Charles H. Bennett, Richard Cleve, David P. DiVincenzo, Norman Margolus, Peter Shor, Tycho Sleator, John A. Smolin, and Harald Weinfurter. Elementary gates for quantum computation. Physical Review A 52(5), 3457–3467, 1995. DOI:10.1103/PhysRevA.52.3457; arXiv:quant-ph/9503016.
29. Craig Gidney. Halving the cost of quantum addition. Quantum 2, 74, 2018. DOI:10.22331/q-2018-06-18-74; arXiv:1709.06648.
30. David E. Goldberg and Kalyanmoy Deb. A Comparative Analysis of Selection Schemes Used in Genetic Algorithms. In Gregory J. E. Rawlins (ed.), Foundations of Genetic Algorithms 1, 69–93, Morgan Kaufmann, 1991. DOI:10.1016/B978-0-08-050684-5.50008-2.
31. Mathias Soeken, Stefan Frehse, Robert Wille, and Rolf Drechsler. RevKit: An Open Source Toolkit for the Design of Reversible Circuits. Reversible Computation (RC 2011), LNCS 7165, 64–76, 2012. DOI:10.1007/978-3-642-29517-1_6.
32. Matthew Amy. Feynman: Quantum circuit analysis toolkit. Software and benchmark repository, commit d2c382a2ab43a40a87f12f4255645bbb55f704f8. https://github.com/meamy/feynman.
33. Matthew Amy. Formal Methods in Quantum Circuit Design. PhD thesis, University of Waterloo, 2019. https://uwspace.uwaterloo.ca/handle/10012/14480.
34. Dmitri Maslov. Advantages of using relative-phase Toffoli gates with an application to multiple control Toffoli optimization. Physical Review A 93, 022311, 2016. DOI:10.1103/PhysRevA.93.022311; arXiv:1508.03273.
35. Mehdi Saeedi, Mehdi Sedighi, and Morteza Saheb Zamani. A Library-Based Synthesis Methodology for Reversible Logic. Microelectronics Journal 41(4), 185–194, 2010. arXiv:1004.1697.
36. Dmitry V. Zakablukov. Application of Permutation Group Theory in Reversible Logic Synthesis. Reversible Computation, 223–238, 2016. DOI:10.1007/978-3-319-40578-0_17; arXiv:1507.04309.
37. Donny Cheung, Dmitri Maslov, Jimson Mathew, and Dhiraj K. Pradhan. On the Design and Optimization of a Quantum Polynomial-Time Attack on Elliptic Curve Cryptography. Quantum Information & Computation 9(7–8), 610–621, 2009. arXiv:0710.1093.
38. Jihye Jung, Kevin Dalmeijer, and Pascal Van Hentenryck. A New Optimization Model for Multiple-Control Toffoli Quantum Circuit Design. 30th International Conference on Principles and Practice of Constraint Programming (CP 2024), LIPIcs 307, 16:1–16:20, 2024. DOI:10.4230/LIPIcs.CP.2024.16; arXiv:2404.14384.
39. Jihye Jung and In-Chan Choi. A New Multicommodity Network Flow Model and Branch and Cut for Optimal Quantum Boolean Circuit Synthesis. INFORMS Journal on Computing 37(1), 42–62, 2025 (published online 14 November 2024). DOI:10.1287/ijoc.2024.0562.
40. Jihye Jung, Kevin Dalmeijer, and Pascal Van Hentenryck. Optimizing multiple-control Toffoli quantum circuit design with constraint programming. Constraints, published online 18 July 2026. DOI:10.1007/s10601-026-09399-0.
41. Mingkai Miao, Jianheng Tang, Guangyu Hu, and Hongce Zhang. BDD2Seq: Enabling Scalable Reversible-Circuit Synthesis via Graph-to-Sequence Learning. Proceedings of the AAAI Conference on Artificial Intelligence 40(2), 863–872, 2026. DOI:10.1609/aaai.v40i2.37054; arXiv:2511.08315.
42. Yoonju Sim, Federico Berto, Chuanbo Hua, Jinkyoo Park, and Changhyun Kwon. LLM-Driven Algorithm Design for Quantum Circuit Synthesis based on Binary Decision Diagrams. arXiv:2609.05327v1, 2026.
43. George Papakonstantinou. Systematic Synthesis and Optimization of Reversible Quantum Circuits via MINLP, Toffoli Permutation, and Local Search. Quantum Reports 8(3), 79, 2026. DOI:10.3390/quantum8030079.
44. Michael David Brown. I Did Not Read the README: Beating arXiv:2610.22367 on All Eight Tasks, Under Its Own Grader and a Stricter One. Zenodo, 20 October 2026. DOI:10.5281/zenodo.23486661.
45. Richard P. Feynman. Simulating physics with computers. International Journal of Theoretical Physics 21, 467–488, 1982. DOI:10.1007/BF02650179.
46. Matthew Amy and Joseph Lunderville. Linear and Non-linear Relational Analyses for Quantum Program Optimization. Proceedings of the ACM on Programming Languages 9(POPL), Article 37, 1072–1103, 2025. DOI:10.1145/3704873; arXiv:2410.23493.
