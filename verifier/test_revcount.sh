#!/bin/sh
# test_revcount.sh: controls for verifier/revcount.c, the independent recount of lines, gates and Toffoli gates.
#   known     a circuit with 3 Toffoli, 2 CNOT, 1 NOT, 1 Fredkin and a 4-line MCT counts exactly that
#   +1        the same circuit with one extra Toffoli counts toffoli+1 and gates+1 (negative control: a counter that
#             ignores the last gate line, or counts a different kind, fails here)
#   record    every records/circuits file's gate lines equal revcount's gates, by an awk count that shares no code with it
#   refused   a body with no .end, and a .numvars that disagrees with .variables, exit 2
set -u
here=$(cd "$(dirname "$0")" && pwd); d=$(mktemp -d); trap 'rm -rf "$d"' EXIT; fails=0
cc -std=c11 -O2 -Wall -o "$d/rc" "$here/revcount.c" || { echo "FAIL build"; exit 1; }
chk() { if [ "$2" = "$3" ]; then echo "  ok   $1"; else echo "  FAIL $1: got '$2' want '$3'"; fails=$((fails+1)); fi; }
mk() { printf '.version 1.0\n.numvars 5\n.variables a b c d e\n.inputs a b c d e\n.outputs a b c d e\n.constants -----\n.garbage -----\n.begin\n%b.end\n' "$1" > "$2"; }
G='t3 a b c\nt3 b c d\nt3 c d e\nt2 a b\nt2 b c\nt1 e\nf3 a b c\nt5 a b c d e\n'
mk "$G" "$d/k.real"; r=$("$d/rc" "$d/k.real" | sed 's/^file=[^ ]* //')
chk known "$r" "lines=5 gates=8 not=1 cnot=2 toffoli=3 mct=1 fredkin=1 peres=0 other=0"
mk "${G}t3 d e a\n" "$d/p.real"; r=$("$d/rc" "$d/p.real" | sed 's/^file=[^ ]* //')
chk "one extra Toffoli counts +1" "$r" "lines=5 gates=9 not=1 cnot=2 toffoli=4 mct=1 fredkin=1 peres=0 other=0"
bad=0; for f in "$here"/../records/circuits/*.real; do
  want=$(awk '/^\.begin/{b=1;next} /^\.end/{b=0} b && NF && $1 !~ /^#/{n++} END{print n+0}' "$f")
  got=$("$d/rc" "$f" | sed 's/.* gates=\([0-9]*\) .*/\1/'); [ "$want" = "$got" ] || { bad=$((bad+1)); echo "    differs: $f $want $got"; }
done; chk "every record circuit's gate count" "$bad" 0
printf '.numvars 2\n.variables a b\n.begin\nt2 a b\n' > "$d/ne.real"; "$d/rc" "$d/ne.real" >/dev/null 2>&1; chk "no .end refused" $? 2
printf '.numvars 3\n.variables a b\n.begin\nt2 a b\n.end\n' > "$d/nv.real"; "$d/rc" "$d/nv.real" >/dev/null 2>&1; chk ".numvars mismatch refused" $? 2
[ $fails = 0 ] && echo "revcount: all controls hold" || { echo "revcount: $fails failed"; exit 1; }
