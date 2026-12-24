# Strict admission for the published optimized Clifford+T outputs.
function bad(message) {
    print FILENAME ": " FNR ": " message > "/dev/stderr"
    failed = 1
    exit 1
}
BEGIN { state = "header" }
{
    sub(/#.*/, "")
    if (NF == 0) next
    op = $1
    if (substr(op, 1, 1) == ".") {
        if (state != "header" || (op != ".v" && op != ".i" && op != ".o") || seen[op]++) bad("invalid or duplicate directive")
        widths[op] = NF - 1
        for (i = 2; i <= NF; i++) {
            for (j = 2; j < i; j++) if ($i == $j) bad("duplicate header wire")
            header[op, i-1] = $i
            if (op == ".v") declared[$i] = 1
        }
    } else if (op == "BEGIN") {
        if (state != "header" || NF != 1 || !seen[".v"] || !seen[".i"] || !seen[".o"]) bad("invalid BEGIN or missing header")
        state = "gates"
    } else if (op == "END") {
        if (state != "gates" || NF != 1) bad("invalid END")
        state = "done"
    } else {
        if (state != "gates") bad("gate outside body")
        if (op == "cnot" || op == "swap") {
            if (NF != 3) bad("invalid binary Clifford gate arity")
        } else if (op == "tof" || op == "Z") {
            if (NF != 2 && NF != 3) bad("undecomposed non-Clifford or invalid gate")
        } else if (op == "H" || op == "X" || op == "S" || op == "S*" || op == "T" || op == "T*") {
            if (NF != 2) bad("invalid unary gate arity")
        } else bad("unsupported opcode")
        for (i = 2; i <= NF; i++) {
            if (!declared[$i]) bad("undeclared gate wire")
            for (j = 2; j < i; j++) if ($i == $j) bad("duplicate gate wire")
        }
        gates++
        if (op == "T" || op == "T*") t_count++
    }
}
END {
    if (failed) exit 1
    if (state != "done" || widths[".v"] != expected_qubits || widths[".i"] != expected_qubits || widths[".o"] != expected_qubits) bad("incomplete circuit or incorrect domain size")
    for (i = 1; i <= expected_qubits; i++)
        if (header[".v",i] != header[".i",i] || header[".v",i] != header[".o",i]) bad("domain or wire order differs")
    if (gates != expected_gates || t_count != expected_t) bad("gate or T count differs from receipt")
}
