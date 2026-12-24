#!/bin/sh
# Independent truth tables and actual mutated files; no imported simulator.
set -eu
checker=${1:?usage: test_check_pla.sh /absolute/check_pla}
tmp=$(mktemp -d); trap 'rm -rf "$tmp"' EXIT HUP INT TERM
cat > "$tmp/base.real" <<'REAL'
.version 1.0
.numvars 3
.variables a b c
.inputs a b c
.outputs x y z
.constants ---
.garbage 111
.begin
.end
REAL
cat > "$tmp/base.pla" <<'PLA'
.i 3
.o 3
.ilb a b c
.ob x y z
.p 8
000 000
001 001
010 010
011 011
100 100
101 101
110 110
111 111
.e
PLA
positive=0; negative=0; malformed=0
expect() {
    expected=$1; pla=$2; real=$3
    rc=0; "$checker" "$pla" "$real" > "$tmp/out" 2> "$tmp/err" || rc=$?
    if [ "$rc" != "$expected" ]; then
        echo "court failed: expected $expected got $rc ($pla $real)" >&2
        cat "$tmp/out" "$tmp/err" >&2; exit 1
    fi
    case "$expected" in
        0) grep -Eq '^EQUAL_EVERY_(CARE_)?INPUT ' "$tmp/out"; positive=$((positive+1));;
        1) grep -q '^DIFFERENT pla_inputs=' "$tmp/out"; negative=$((negative+1));;
        2) grep -q '^REFUSED ' "$tmp/err"; malformed=$((malformed+1));;
    esac
}
expect 0 "$tmp/base.pla" "$tmp/base.real"
# Hand-written complete truth tables, independently specified for each gate.
for spec in 't1:a:100,101,110,111,000,001,010,011' \
            't2:a_b:000,001,010,011,110,111,100,101' \
            't3:a_b_c:000,001,010,011,100,101,111,110' \
            'f2:b_c:000,010,001,011,100,110,101,111' \
            'f3:a_b_c:000,001,010,011,100,110,101,111' \
            'p3:a_b_c:000,001,010,011,110,111,101,100' \
            'pi3:a_b_c:000,001,010,011,111,110,100,101' \
            'p:a_b_c:000,001,010,011,110,111,101,100' \
            'pi:a_b_c:000,001,010,011,111,110,100,101'; do
    op=${spec%%:*}; rest=${spec#*:}; wires=${rest%%:*}; values=${rest#*:}
    wires=$(printf '%s' "$wires" | tr _ ' ')
    awk -v op="$op" -v wires="$wires" '/^\.end$/{print op " " wires} {print}' "$tmp/base.real" > "$tmp/gate.real"
    awk -v values="$values" 'BEGIN{split(values,v,",")} /^[01]/{ $2=v[++i] } {print}' "$tmp/base.pla" > "$tmp/gate.pla"
    expect 0 "$tmp/gate.pla" "$tmp/gate.real"
    awk '/^\.end$/{print "t1 a"} {print}' "$tmp/gate.real" > "$tmp/not.real"
    expect 1 "$tmp/gate.pla" "$tmp/not.real"
done
# Constant1, permuted input/output labels, and garbage marked on every checked output.
sed 's/numvars 3/numvars 4/;s/variables a b c/variables q c a b/;s/inputs a b c/inputs 1 c a b/;s/outputs x y z/outputs spare z x y/;s/constants ---/constants 1---/;s/garbage 111/garbage 1111/' "$tmp/base.real" > "$tmp/mapped.real"
expect 0 "$tmp/base.pla" "$tmp/mapped.real"
# Commas are not accepted separators in REAL; whitespace, comments, CRLF are.
awk '{printf "%s\r\n",$0}' "$tmp/base.real" > "$tmp/crlf.real"
expect 0 "$tmp/base.pla" "$tmp/crlf.real"
sed '$s/\.e/.e # trailing comment/' "$tmp/base.pla" > "$tmp/comment.pla"
expect 0 "$tmp/comment.pla" "$tmp/base.real"
sed '/^\.p/i\ .type f' "$tmp/base.pla" > "$tmp/typef.pla"
expect 0 "$tmp/typef.pla" "$tmp/base.real"
sed '/^\.p/d' "$tmp/base.pla" > "$tmp/no-count.pla"
expect 0 "$tmp/no-count.pla" "$tmp/base.real"
printf '.i 0\n.o 1\n.ilb\n.ob result\n.p 1\n1\n.e\n' > "$tmp/zero.pla"
printf '.version 1.0\n.numvars 1\n.variables q\n.inputs 1\n.outputs result\n.constants 1\n.begin\n.end' > "$tmp/zero.real"
expect 0 "$tmp/zero.pla" "$tmp/zero.real"
# Seven inputs force a second batch: high input g triggers a difference there only.
cat > "$tmp/high.pla" <<'PLA'
.i 7
.o 1
.ilb a b c d e f g
.ob result
.p 0
.e
PLA
cat > "$tmp/high.real" <<'REAL'
.version 1.0
.numvars 8
.variables a b c d e f g q
.inputs a b c d e f g 0
.outputs a b c d e f g result
.constants -------0
.garbage 11111111
.begin
.end
REAL
expect 0 "$tmp/high.pla" "$tmp/high.real"
awk '/^\.end$/{print "t2 g q"}{print}' "$tmp/high.real" > "$tmp/high-bad.real"
expect 1 "$tmp/high.pla" "$tmp/high-bad.real"
grep -q 'pla_inputs=0000001 expected=0 actual=1' "$tmp/out"
# 65 free inputs are parsed and checked, without shift overflow or a hard input cap.
awk 'BEGIN {print ".i 65\n.o 1";printf ".ilb";for(i=0;i<65;i++)printf " x%d",i;print "\n.ob result\n.p 0\n.e"}' > "$tmp/wide.pla"
awk 'BEGIN {print ".version 1.0\n.numvars 66";for(h=0;h<3;h++){printf "%s",h==0?".variables":h==1?".inputs":".outputs";for(i=0;i<65;i++)printf " x%d",i;print h==0?" q":h==1?" 0":" result"}printf ".constants ";for(i=0;i<65;i++)printf "-";print "0\n.begin\nt1 q\n.end"}' > "$tmp/wide.real"
expect 1 "$tmp/wide.pla" "$tmp/wide.real"
# Discriminating malformed PLA files: otherwise these would match identity.
mkdir "$tmp/bad-pla" "$tmp/bad-real"
sed '/^\.i/a\ .i 3' "$tmp/base.pla" > "$tmp/bad-pla/duplicate-header"
sed 's/ilb a b c/ilb a a c/' "$tmp/base.pla" > "$tmp/bad-pla/duplicate-input"
sed 's/ob x y z/ob x x z/' "$tmp/base.pla" > "$tmp/bad-pla/duplicate-output"
sed 's/\.p 8/.p 9/' "$tmp/base.pla" > "$tmp/bad-pla/count"
sed '/^\.p/i\ .type fr' "$tmp/base.pla" > "$tmp/bad-pla/type"
sed 's/000 000/000 ?00/' "$tmp/base.pla" > "$tmp/bad-pla/dontcare"
sed 's/000 000/000 200/' "$tmp/base.pla" > "$tmp/bad-pla/tilde"
sed 's/000 000/00x 000/' "$tmp/base.pla" > "$tmp/bad-pla/input-char"
sed 's/000 000/000 000 extra/' "$tmp/base.pla" > "$tmp/bad-pla/arity"
sed '/^\.e/d' "$tmp/base.pla" > "$tmp/bad-pla/no-end"
{ cat "$tmp/base.pla"; printf '000 111\n'; } > "$tmp/bad-pla/trailing"
{ cat "$tmp/base.pla"; printf '\000 hidden'; } > "$tmp/bad-pla/nul"
sed '/^000/a\ .o 3' "$tmp/base.pla" > "$tmp/bad-pla/body-header"
sed '/^\.p/i\ .unknown 1' "$tmp/base.pla" > "$tmp/bad-pla/unknown"
sed 's/\.i 3/.i 184467440737095516160000/' "$tmp/base.pla" > "$tmp/bad-pla/overflow"
# Malformed REAL rows: force refusal rather than simulating a truncated circuit.
sed '/^\.begin/d' "$tmp/base.real" > "$tmp/bad-real/no-begin"
sed '/^\.end/d' "$tmp/base.real" > "$tmp/bad-real/no-end"
{ cat "$tmp/base.real"; printf 't1 a\n'; } > "$tmp/bad-real/trailing-gate"
{ cat "$tmp/base.real"; printf '\000 t1 a'; } > "$tmp/bad-real/nul"
sed '/^\.begin/a\ .begin' "$tmp/base.real" > "$tmp/bad-real/duplicate-begin"
sed '/^\.end/a\ .end' "$tmp/base.real" > "$tmp/bad-real/duplicate-end"
sed 's/\.begin/.begin extra/' "$tmp/base.real" > "$tmp/bad-real/begin-arity"
sed 's/\.end/.end extra/' "$tmp/base.real" > "$tmp/bad-real/end-arity"
sed '/^\.variables/a\ .variables a b c' "$tmp/base.real" > "$tmp/bad-real/header-duplicate"
sed 's/variables a b c/variables a a c/' "$tmp/base.real" > "$tmp/bad-real/wire-duplicate"
sed 's/inputs a b c/inputs a a c/' "$tmp/base.real" > "$tmp/bad-real/input-duplicate"
sed 's/outputs x y z/outputs x x z/' "$tmp/base.real" > "$tmp/bad-real/output-duplicate"
sed 's/constants ---/constants --x/' "$tmp/base.real" > "$tmp/bad-real/constant-char"
sed 's/constants ---/constants --/' "$tmp/base.real" > "$tmp/bad-real/constant-width"
sed 's/constants ---/constants 0--/' "$tmp/base.real" > "$tmp/bad-real/fixed-required-input"
sed 's/outputs x y z/outputs x y missing/' "$tmp/base.real" > "$tmp/bad-real/missing-output"
sed 's/numvars 3/numvars 4/' "$tmp/base.real" > "$tmp/bad-real/header-width"
sed '/^\.begin/a\ .constants ---' "$tmp/base.real" > "$tmp/bad-real/body-header"
sed '/^\.begin/i\ t1 a' "$tmp/base.real" > "$tmp/bad-real/leading-gate"
for spec in 't2 a' 't2 a a' 't1 missing' 't0' 'f1 a' 'p3 a b' 't2x a b' 'unknown a' 't1 a extra'; do
    key=$(printf '%s' "$spec" | tr ' ' _)
    awk -v gate="$spec" '/^\.end$/{print gate}{print}' "$tmp/base.real" > "$tmp/bad-real/$key"
done
# Extra free input q, even though it cannot influence the named outputs.
sed 's/inputs 1 c a b/inputs q c a b/;s/constants 1---/constants ----/' "$tmp/mapped.real" > "$tmp/bad-real/extra-free"
sed 's/inputs 1 c a b/inputs 0 c a b/' "$tmp/mapped.real" > "$tmp/bad-real/constant-label"
for f in "$tmp/bad-pla/"*; do expect 2 "$f" "$tmp/base.real"; done
for f in "$tmp/bad-real/"*; do expect 2 "$tmp/base.pla" "$f"; done
# Espresso(5) default fd, DC over ON, and no-contribution output symbols.
printf '.i 1\n.o 1\n.ilb a\n.ob y\n.p 2\n- 1\n0 -\n.e\n' > "$tmp/dc.pla"
printf '.version 1.0\n.numvars 2\n.variables a q\n.inputs a 0\n.outputs spare y\n.constants -0\n.begin\nt2 a q\n.end\n' > "$tmp/a.real"
sed '/^t2/d' "$tmp/a.real" > "$tmp/zero-output.real"
sed 's/t2 a q/t1 q/' "$tmp/a.real" > "$tmp/one-output.real"
expect 0 "$tmp/dc.pla" "$tmp/a.real"
grep -q '^EQUAL_EVERY_CARE_INPUT ' "$tmp/out"
expect 0 "$tmp/dc.pla" "$tmp/one-output.real"
expect 1 "$tmp/dc.pla" "$tmp/zero-output.real"
grep -q 'pla_inputs=1 expected=1 actual=0 care=1' "$tmp/out"
sed '/^\.p/i\ .type fd' "$tmp/dc.pla" > "$tmp/explicit-fd.pla"
expect 0 "$tmp/explicit-fd.pla" "$tmp/a.real"
sed '/^\.p/i\ .type f' "$tmp/dc.pla" > "$tmp/explicit-f.pla"
expect 1 "$tmp/explicit-f.pla" "$tmp/a.real"
expect 0 "$tmp/explicit-f.pla" "$tmp/one-output.real"
grep -q '^EQUAL_EVERY_INPUT ' "$tmp/out"
sed 's/- 1/1 1/;s/0 -/0 ~/' "$tmp/dc.pla" > "$tmp/tilde.pla"
expect 0 "$tmp/tilde.pla" "$tmp/a.real"
expect 1 "$tmp/tilde.pla" "$tmp/one-output.real"
grep -q 'pla_inputs=0 expected=0 actual=1 care=1' "$tmp/out"
sed 's/0 -/0 0/' "$tmp/dc.pla" > "$tmp/zero-contribution.pla"
expect 0 "$tmp/zero-contribution.pla" "$tmp/one-output.real"
printf '.i 1\n.o 1\n.ilb a\n.ob y\n.p 1\n- -\n.e\n' > "$tmp/all-dc.pla"
expect 0 "$tmp/all-dc.pla" "$tmp/zero-output.real"
grep -q 'outputs_without_care=1' "$tmp/out"
expect 0 "$tmp/all-dc.pla" "$tmp/one-output.real"
# A DC on one output must not suppress another output's care requirement.
printf '.i 1\n.o 2\n.ilb a\n.ob y z\n.p 2\n0 -1\n1 10\n.e\n' > "$tmp/per-output.pla"
printf '.version 1.0\n.numvars 3\n.variables a q r\n.inputs a 0 0\n.outputs spare y z\n.constants -00\n.begin\nt2 a q\n.end\n' > "$tmp/per-output.real"
expect 1 "$tmp/per-output.pla" "$tmp/per-output.real"
grep -q 'pla_inputs=0 expected=01 actual=00 care=01' "$tmp/out"
awk '/^\.end$/{print "t1 r";print "t2 a r"}{print}' "$tmp/per-output.real" > "$tmp/per-output-good.real"
expect 0 "$tmp/per-output.pla" "$tmp/per-output-good.real"
printf 'PLA court: %s exact positives, %s counterexamples, %s malformed refusals PASS\n' "$positive" "$negative" "$malformed"
