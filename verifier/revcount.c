/* revcount: an independent recount of lines (qubits), gates and Toffoli gates in RevLib .real files.
 * It shares no code with revverify.c: its own tiny reader, so a miscount there cannot hide a miscount here.
 *   usage: revcount FILE.real
 *   prints one line: file=<path> lines=<n> gates=<n> not=<t1> cnot=<t2> toffoli=<t3> mct=<tN, N>3> fredkin=<f*> peres=<p*> other=<n>
 * Toffoli means the 2-control Toffoli (t3). t1 is NOT, t2 is CNOT, tN with N>3 is a multiple-control Toffoli (mct).
 * lines is the file's .numvars, and it is checked against the .variables list; a disagreement is refused (exit 2).
 * Every gate line between .begin and .end is read; an unknown gate kind is counted as other, never skipped.
 * Exit 0 counted, 2 refused (unreadable, malformed or inconsistent). No cap on file size or gate count. */
#define _POSIX_C_SOURCE 200809L
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <ctype.h>

int main(int argc, char **argv) {
    FILE *f;
    char *line = NULL; size_t cap = 0; ssize_t n;
    long numvars = -1, nvars = -1, gates = 0, not_ = 0, cnot = 0, tof = 0, mct = 0, fred = 0, peres = 0, other = 0;
    int in_body = 0, ended = 0;
    if (argc != 2) { fprintf(stderr, "usage: revcount FILE.real\n"); return 2; }
    f = fopen(argv[1], "r");
    if (!f) { fprintf(stderr, "revcount: cannot open %s\n", argv[1]); return 2; }
    while ((n = getline(&line, &cap, f)) >= 0) {
        char *p = line;
        while (*p && isspace((unsigned char)*p)) p++;
        if (!*p || *p == '#') continue;
        if (!in_body) {
            if (!strncmp(p, ".numvars", 8)) numvars = strtol(p + 8, NULL, 10);
            else if (!strncmp(p, ".variables", 10)) {
                char *q = p + 10; nvars = 0;
                while (*q) { while (*q && isspace((unsigned char)*q)) q++; if (!*q) break; nvars++; while (*q && !isspace((unsigned char)*q)) q++; }
            } else if (!strncmp(p, ".begin", 6)) in_body = 1;
            continue;
        }
        if (!strncmp(p, ".end", 4)) { ended = 1; break; }
        gates++;
        if (*p == 't' && isdigit((unsigned char)p[1])) {
            long w = strtol(p + 1, NULL, 10);
            if (w == 1) not_++; else if (w == 2) cnot++; else if (w == 3) tof++; else if (w > 3) mct++; else other++;
        } else if (*p == 'f' && isdigit((unsigned char)p[1])) fred++;
        else if (*p == 'p' && (isdigit((unsigned char)p[1]) || isspace((unsigned char)p[1]))) peres++;
        else other++;
    }
    free(line); fclose(f);
    if (!in_body || !ended) { fprintf(stderr, "revcount: %s has no complete .begin/.end body\n", argv[1]); return 2; }
    if (numvars < 0 || (nvars >= 0 && nvars != numvars)) {
        fprintf(stderr, "revcount: %s: .numvars %ld disagrees with %ld listed variables\n", argv[1], numvars, nvars); return 2;
    }
    printf("file=%s lines=%ld gates=%ld not=%ld cnot=%ld toffoli=%ld mct=%ld fredkin=%ld peres=%ld other=%ld\n",
           argv[1], numvars, gates, not_, cnot, tof, mct, fred, peres, other);
    return 0;
}
