/* Exhaustive primary PLA onset versus reversible circuit checker.
 * Compile: cc -std=c11 -O2 -Wall -Wextra -Wpedantic -o check_pla check_pla.c
 * Espresso(5): default/.type fd uses 1=ON, -=DC, 0/~=no contribution.
 * DC overrides overlapping ON. Explicit .type f treats - as no contribution.
 * Other PLA types and numeric character aliases are explicitly unsupported.
 * Primary specification: espresso.5, printed p2 (12/28/84).
 * All named outputs are checked, regardless of the circuit garbage mask.
 * No sampling, numeric tolerances, or fixed bound on the input count.
 * Enumeration is exponential: 2^k assignments in at most 64-lane batches.
 * Exit 0 agrees on every specified output/input (care domain), 1 witness, 2 refused.
 * EQUAL_EVERY_INPUT is emitted only if no output has any DC minterm.
 */
#include <stdio.h>
#include <stdlib.h>
#include <stdint.h>
#include <stddef.h>
#include <string.h>
#include <ctype.h>
#include <stdarg.h>

static const char *filename;
static size_t lineno;
static void refuse(const char *fmt, ...) {
    va_list ap;
    fprintf(stderr, "REFUSED %s:%zu: ", filename ? filename : "check_pla", lineno);
    va_start(ap, fmt); vfprintf(stderr, fmt, ap); va_end(ap);
    fputc('\n', stderr); exit(2);
}
static void *alloc(size_t n, size_t size) {
    if (size && n > SIZE_MAX / size) refuse("allocation size overflow");
    void *p = calloc(n ? n : 1, size ? size : 1);
    if (!p) refuse("out of memory");
    return p;
}
static void grow(void **p, size_t *cap, size_t need, size_t size) {
    if (need <= *cap) return;
    size_t c = *cap ? *cap : 16;
    while (c < need) { if (c > SIZE_MAX / 2) { c = need; break; } c *= 2; }
    if (size && c > SIZE_MAX / size) refuse("allocation size overflow");
    void *q = realloc(*p, c * size);
    if (!q) refuse("out of memory");
    *p = q; *cap = c;
}
static size_t next(size_t n) { if (n == SIZE_MAX) refuse("size overflow"); return n + 1; }
static char *copy(const char *s) {
    size_t n = next(strlen(s)); char *p = alloc(n, 1); memcpy(p, s, n); return p;
}
typedef struct { char **v; size_t n; } Words;
typedef struct { Words h[9], *rows; size_t nrows, cap; } Doc;
static void free_words(Words w) { for (size_t i=0;i<w.n;i++) free(w.v[i]); free(w.v); }
/* Read actual bytes before stripping comments; no NUL or silent truncation. */
static int line_words(FILE *f, Words *w) {
    char *s = NULL; size_t n = 0, cap = 0, wc = 0; int ch;
    w->v = NULL; w->n = 0;
    while ((ch = fgetc(f)) != EOF) {
        if (ch == 0 || (ch < 32 && ch != '\t' && ch != '\r' && ch != '\n') || ch > 126)
            refuse("non-text byte in input");
        grow((void **)&s, &cap, next(next(n)), 1); s[n++] = (char)ch;
        if (ch == '\n') break;
    }
    if (ferror(f)) refuse("input read failed");
    if (!n) { free(s); return 0; }
    ++lineno; s[n] = 0;
    char *comment = strchr(s, '#'); if (comment) *comment = 0;
    char *p = s;
    while (*p) {
        while (isspace((unsigned char)*p)) ++p;
        if (!*p) break;
        char *start = p;
        while (*p && !isspace((unsigned char)*p)) ++p;
        if (*p) *p++ = 0;
        grow((void **)&w->v, &wc, next(w->n), sizeof *w->v);
        w->v[w->n++] = copy(start);
    }
    free(s); return 1;
}
/* PLA headers may occur in any order before cubes; REAL headers before begin. */
static Doc document(const char *path, int real) {
    static const char *ph[] = {".i", ".o", ".p", ".ilb", ".ob", ".type", NULL};
    static const char *rh[] = {".version", ".numvars", ".variables", ".inputs", ".outputs", ".constants", ".garbage", NULL};
    const char **names = real ? rh : ph;
    FILE *f = fopen(path, "rb"); filename = path; lineno = 0;
    if (!f) refuse("cannot open input");
    Doc d = {0}; int stage = 0; Words w;
    while (line_words(f, &w)) {
        if (!w.n) { free_words(w); continue; }
        if (stage == 2) refuse("text after end marker");
        if (!strcmp(w.v[0], real ? ".end" : ".e")) {
            if (w.n != 1 || (real && stage != 1)) refuse("unexpected end marker");
            stage = 2; free_words(w); continue;
        }
        if (real && !strcmp(w.v[0], ".begin")) {
            if (w.n != 1 || stage != 0) refuse("unexpected begin marker");
            stage = 1; free_words(w); continue;
        }
        if (w.v[0][0] == '.') {
            if (stage) refuse("header inside body");
            size_t i = 0; while (names[i] && strcmp(names[i], w.v[0])) ++i;
            if (!names[i]) refuse("unsupported header %s", w.v[0]);
            if (d.h[i].n) refuse("duplicate header %s", w.v[0]);
            d.h[i] = w; continue;
        }
        if (real && !stage) refuse("gate before begin");
        stage = 1;
        grow((void **)&d.rows, &d.cap, next(d.nrows), sizeof *d.rows);
        d.rows[d.nrows++] = w;
    }
    fclose(f);
    if (stage != 2) refuse("missing end marker");
    return d;
}
static size_t number(const char *s) {
    size_t n = 0;
    if (!*s) refuse("empty number");
    for (; *s; ++s) {
        if (*s < '0' || *s > '9' || n > (SIZE_MAX - (size_t)(*s-'0')) / 10)
            refuse("invalid or overflowing integer");
        n = n * 10 + (size_t)(*s - '0');
    }
    return n;
}
static void width(Words w, size_t n) { if (w.n != next(n)) refuse("missing header or wrong header width"); }
static size_t count(Words w) { width(w,1); return number(w.v[1]); }
static void unique(Words w) {
    for (size_t i=1;i<w.n;i++) for (size_t j=1;j<i;j++)
        if (!strcmp(w.v[i],w.v[j])) refuse("duplicate label %s",w.v[i]);
}
static size_t locate(Words w, const char *s) {
    size_t result=SIZE_MAX;
    for (size_t i=1;i<w.n;i++) if (!strcmp(w.v[i],s)) {
        if (result != SIZE_MAX) refuse("ambiguous label %s",s);
        result=i-1;
    }
    if (result==SIZE_MAX) refuse("unknown label %s",s);
    return result;
}
static void alphabet(const char *s, size_t n, const char *letters) {
    if (strlen(s)!=n || strspn(s,letters)!=n) refuse("wrong width or unsupported symbol");
}
typedef struct { int kind; size_t n, *q; } Gate;
static Gate gate(Words w, Words variables) {
    Gate g={0}; const char *op=w.v[0];
    if (op[0]=='t' || op[0]=='f') {
        g.kind=op[0]=='t' ? 0 : 1; g.n=number(op+1);
        if (g.n < (g.kind ? 2u : 1u)) refuse("gate arity too small");
    } else if (!strcmp(op,"p") || !strcmp(op,"p3")) { g.kind=2; g.n=3; }
    else if (!strcmp(op,"pi") || !strcmp(op,"pi3")) { g.kind=3; g.n=3; }
    else refuse("unsupported gate %s",op);
    width(w,g.n); g.q=alloc(g.n,sizeof *g.q);
    for (size_t i=0;i<g.n;i++) {
        g.q[i]=locate(variables,w.v[i+1]);
        for (size_t j=0;j<i;j++) if (g.q[j]==g.q[i]) refuse("duplicate gate operand");
    }
    return g;
}
static void simulate(const Gate *g, size_t ng, uint64_t *s, uint64_t mask) {
    for (size_t i=0;i<ng;i++,g++) {
        size_t *q=g->q; uint64_t p=mask;
        if (g->kind==0) {
            for (size_t j=0;j+1<g->n;j++) p &= s[q[j]];
            s[q[g->n-1]] ^= p;
        } else if (g->kind==1) {
            p=s[q[g->n-2]] ^ s[q[g->n-1]];
            for (size_t j=0;j+2<g->n;j++) p &= s[q[j]];
            s[q[g->n-2]] ^= p; s[q[g->n-1]] ^= p;
        } else if (g->kind==2) { s[q[2]] ^= s[q[0]] & s[q[1]]; s[q[1]] ^= s[q[0]]; }
        else { s[q[1]] ^= s[q[0]]; s[q[2]] ^= s[q[0]] & s[q[1]]; }
    }
}
int main(int argc, char **argv) {
    if (argc!=3) { fprintf(stderr,"usage: check_pla SOURCE.pla CIRCUIT.real\n"); return 2; }
    Doc p=document(argv[1],0);
    size_t k=count(p.h[0]), m=count(p.h[1]), nc=p.nrows;
    if (p.h[2].n) nc=count(p.h[2]);
    if (!m) refuse("PLA must name an output");
    width(p.h[3],k); width(p.h[4],m); unique(p.h[3]); unique(p.h[4]);
    int fd=1, has_dc=0;
    if (p.h[5].n) {
        width(p.h[5],1);
        if (!strcmp(p.h[5].v[1],"f")) fd=0;
        else if (strcmp(p.h[5].v[1],"fd")) refuse("only .type f and fd supported");
    }
    if (p.nrows!=nc) refuse("cube count differs from .p");
    for (size_t i=0;i<nc;i++) { Words w=p.rows[i]; if(w.n!=(k?2u:1u)) refuse("wrong cube arity"); if(k) alphabet(w.v[0],k,"01-"); alphabet(w.v[k?1:0],m,"01-~"); if(fd && strchr(w.v[k?1:0],'-')) has_dc=1; }
    Doc r=document(argv[2],1);
    width(r.h[0],1); if(strcmp(r.h[0].v[1],"1.0")) refuse("unsupported REAL version");
    size_t n=count(r.h[1]); if(!n) refuse("empty circuit");
    width(r.h[2],n); width(r.h[3],n); width(r.h[4],n); width(r.h[5],1);
    unique(r.h[2]); const char *constants=r.h[5].v[1]; alphabet(constants,n,"01-");
    if(r.h[6].n) { width(r.h[6],1); alphabet(r.h[6].v[1],n,"1-"); }
    size_t *in=alloc(k,sizeof *in), *out=alloc(m,sizeof *out);
    unsigned char *mapped=alloc(n,1), *high=alloc(k,1);
    for (size_t j=0;j<k;j++) {
        in[j]=locate(r.h[3],p.h[3].v[j+1]);
        if(constants[in[j]]!='-' || mapped[in[j]]) refuse("PLA input not a distinct free input");
        mapped[in[j]]=1;
    }
    for(size_t j=0;j<n;j++) {
        if ((constants[j]=='-') != (mapped[j]!=0)) refuse("extra free circuit input");
        const char *label=r.h[3].v[j+1];
        if ((!strcmp(label,"0") || !strcmp(label,"1")) && constants[j]!=label[0])
            refuse("input constant label disagrees with constants");
        for(size_t a=0;a<j;a++) if(!strcmp(r.h[3].v[j+1],r.h[3].v[a+1])) {
            const char *s=r.h[3].v[j+1];
            if(strlen(s)!=1 || (s[0]!='0' && s[0]!='1') || constants[a]!=s[0] || constants[j]!=s[0])
                refuse("duplicate circuit input label");
        }
    }
    for(size_t j=0;j<m;j++) out[j]=locate(r.h[4],p.h[4].v[j+1]);
    /* Only the conventional unobserved label g may repeat; mapped labels are unique. */
    for(size_t j=1;j<r.h[4].n;j++) for(size_t a=1;a<j;a++)
        if(!strcmp(r.h[4].v[j],r.h[4].v[a]) && strcmp(r.h[4].v[j],"g"))
            refuse("duplicate circuit output label");
    Gate *g=alloc(r.nrows,sizeof *g);
    for(size_t j=0;j<r.nrows;j++) g[j]=gate(r.rows[j],r.h[2]);
    uint64_t *s=alloc(n,sizeof *s), *inputs=alloc(k,sizeof *inputs), *want=alloc(m,sizeof *want);
    uint64_t *dc=alloc(m,sizeof *dc);
    unsigned char *has_care=alloc(m,1);
    size_t low=k<6?k:6; unsigned lanes=1u<<low;
    uint64_t mask=lanes==64 ? UINT64_MAX : (UINT64_C(1)<<lanes)-1;
    fprintf(stderr,"exhaustive: inputs=%zu assignments=2^%zu batches=2^%zu wires=%zu gates=%zu cubes=%zu; storage scales with parsed input, not truth-table size\n",k,k,k-low,n,r.nrows,nc);
    for (;;) {
        for(size_t j=0;j<k;j++) {
            inputs[j]=0;
            if(j<low) { for(unsigned b=0;b<lanes;b++) if((b>>j)&1u) inputs[j] |= UINT64_C(1)<<b; }
            else if(high[j]) inputs[j]=mask;
        }
        for(size_t j=0;j<n;j++) s[j]=constants[j]=='1'?mask:0;
        for(size_t j=0;j<k;j++) s[in[j]]=inputs[j];
        memset(want,0,m*sizeof *want); memset(dc,0,m*sizeof *dc);
        for(size_t c=0;c<nc;c++) {
            uint64_t product=mask;
            for(size_t j=0;j<k;j++) {
                char v=p.rows[c].v[0][j];
                if(v=='1') product &= inputs[j]; else if(v=='0') product &= mask ^ inputs[j];
            }
            for(size_t j=0;j<m;j++) {
                char v=p.rows[c].v[k?1:0][j];
                if(v=='1') want[j] |= product;
                else if(fd && v=='-') dc[j] |= product;
            }
        }
        simulate(g,r.nrows,s,mask);
        uint64_t diff=0;
        for(size_t j=0;j<m;j++) {
            uint64_t care=mask ^ dc[j];
            if(care) has_care[j]=1;
            diff |= (want[j]^s[out[j]]) & care;
        }
        if(diff) {
            unsigned b=0; while(!((diff>>b)&1u)) ++b;
            printf("DIFFERENT pla_inputs="); for(size_t j=0;j<k;j++) putchar('0'+(int)((inputs[j]>>b)&1u));
            printf(" expected="); for(size_t j=0;j<m;j++) putchar('0'+(int)((want[j]>>b)&1u));
            printf(" actual="); for(size_t j=0;j<m;j++) putchar('0'+(int)((s[out[j]]>>b)&1u));
            printf(" care="); for(size_t j=0;j<m;j++) putchar('0'+(int)(((mask^dc[j])>>b)&1u));
            putchar('\n'); return 1;
        }
        size_t j=low;
        while(j<k && high[j]) high[j++]=0;
        if(j==k) break;
        high[j]=1;
    }
    size_t unconstrained=0; for(size_t j=0;j<m;j++) if(!has_care[j]) ++unconstrained;
    printf("%s assignments=2^%zu outputs=%zu outputs_without_care=%zu\n",
           has_dc?"EQUAL_EVERY_CARE_INPUT":"EQUAL_EVERY_INPUT",k,m,unconstrained);
    return 0;
}
