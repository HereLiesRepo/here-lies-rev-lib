#!/bin/sh
# No circuits are modified. The caller controls resource scheduling.
# Usage: sh replay.sh [--verifier /absolute/path/to/pathverify]
set -eu
verifier=
if [ "$#" -ne 0 ]; then
    if [ "$#" -ne 2 ] || [ "$1" != '--verifier' ]; then
        echo 'Usage: sh replay.sh [--verifier /absolute/path/to/pathverify]' >&2
        exit 2
    fi
    verifier=$2
    case "$verifier" in /*) ;; *) echo 'Verifier must be an absolute path.' >&2; exit 2 ;; esac
    [ -x "$verifier" ] || { echo 'Verifier is not executable.' >&2; exit 2; }
fi
cd "$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)"
if ! sha256sum -c SHA256SUMS > /dev/null; then
    echo 'FAIL: artifact checksum mismatch' >&2
    exit 1
fi
tab=$(printf '\t')
count=0
while IFS="$tab" read -r artifact qubits gates t_count; do
    [ -n "$artifact" ] || continue
    awk -v expected_qubits="$qubits" -v expected_gates="$gates" -v expected_t="$t_count" -f check-output.awk "$artifact"
    count=$((count + 1))
done < output-counts.tsv
[ "$count" -eq 24 ] || { echo 'FAIL: expected 24 output rows' >&2; exit 1; }
printf '%s\n' 'PASS: all artifact hashes and 24 output structures/T counts'
if [ -z "$verifier" ]; then exit 0; fi
positives=0
negatives=0
while IFS="$tab" read -r expected label left right; do
    [ -n "$expected" ] || continue
    status=0
    result=$("$verifier" equiv "$left" "$right" 2>&1) || status=$?
    printf '%s\n%s\n' "$label" "$result"
    first_line=$(printf '%s\n' "$result" | sed -n '1p')
    case "$expected" in
        EQUAL)
            [ "$status" -eq 0 ] || exit 1
            case "$first_line" in 'EQUAL ('*'w^0'*) ;; *) exit 1 ;; esac
            positives=$((positives + 1))
            ;;
        NOT_EQUAL)
            [ "$status" -eq 1 ] || exit 1
            case "$first_line" in 'NOT_EQUAL ('*) ;; *) exit 1 ;; esac
            negatives=$((negatives + 1))
            ;;
        *) echo 'FAIL: unexpected test verdict' >&2; exit 1 ;;
    esac
done < proof-cases.tsv
[ "$positives" -eq 48 ] && [ "$negatives" -eq 24 ] || exit 1
printf '%s\n' 'PASS: 48 positive full-unitary proofs and 24 rejected controls'
