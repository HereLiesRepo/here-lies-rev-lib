#!/bin/sh
set -eu
unset REVVERIFY_MUTANT VERIFY_SAT_TIMEOUT
cd /workspace/scratch/revlib-paper-repair-20261023/proof-search/literal-survivors-58/snapshot
date -u +%FT%TZ > /workspace/scratch/revlib-paper-repair-20261023/proof-search/literal-survivors-58/started.txt
VERIFY_JOBS=2 sh tools/verify_all.sh /workspace/scratch/revlib-paper-repair-20261023/proof-search/fresh-references /workspace/scratch/revlib-paper-repair-20261023/proof-search/solver-sources/kissat-8af8e56f174b778aef3aa45af9f739b2a5f492c2/build/kissat /workspace/scratch/revlib-paper-repair-20261023/proof-search/literal-survivors-58/replay.tsv /workspace/scratch/revlib-paper-repair-20261023/proof-search/solver-sources/drat-trim-2e3b2dc0ecf938addbd779d42877b6ed69d9a985/drat-trim
date -u +%FT%TZ > /workspace/scratch/revlib-paper-repair-20261023/proof-search/literal-survivors-58/finished.txt
