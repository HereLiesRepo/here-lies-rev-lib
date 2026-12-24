# HereLiesRevLib: `make check` runs every gate that needs only a C compiler and a shell.
#   make check                    the claims are bound to their bytes, proofs and text; every gate's own controls fail
#   make replay REVLIB=DIR SAT=KISSAT DRAT=DRAT_TRIM
#                                 proves every claimed row again from RevLib's originals (DIR holds the .real files from
#                                 www.revlib.org/doc/real) with a solver whose every certificate is checked, and the
#                                 miter's own controls. Hours, not minutes: JOBS=N runs N proofs at once.
.PHONY: check replay
JOBS ?= 2
check:
	sh tools/check_proofs.sh --selftest
	sh verifier/test_verify_all_identity.sh
	sh verifier/test_cost.sh
	sh verifier/test_revcount.sh
	$(MAKE) -f Makefile.paper proof
	$(MAKE) -f phase/Makefile.phase proof
	@echo 'check: PASS. Not run here: the solver proofs themselves (make replay)'
replay:
	@test -d "$(REVLIB)" && test -x "$(SAT)" && test -x "$(DRAT)" || { echo 'replay: needs REVLIB=DIR SAT=SOLVER DRAT=CHECKER' >&2; exit 2; }
	sh verifier/test_miter.sh "$(SAT)" "$(DRAT)"
	VERIFY_JOBS=$(JOBS) sh tools/verify_all.sh "$(REVLIB)" "$(SAT)" replay-records.tsv "$(DRAT)"
	VERIFY_RECORDS=records/REPAIRED.tsv VERIFY_JOBS=$(JOBS) sh tools/verify_all.sh "$(REVLIB)" "$(SAT)" replay-repaired.tsv "$(DRAT)"
	@awk -F'\t' 'FNR>1 && $$6!="EQUAL_EVERY_INPUT" && $$6!="UNSAT_DRAT_VERIFIED" { print $$3 ": " $$6; bad=1 } END { exit bad }' replay-records.tsv replay-repaired.tsv
	@echo 'replay: PASS'
