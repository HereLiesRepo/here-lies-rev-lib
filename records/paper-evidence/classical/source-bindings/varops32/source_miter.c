/* Explicit new binding of RevLib varops_250.src to varops_32_351.real.
 * Reuses public circuit parser and Tseitin primitives; NOT an independent
 * circuit encoder. Arithmetic source expression is separately encoded here.
 * No garbage heuristic is used: compare exactly the 32 source x outputs.
 */
#define main public_revverify_main
#include "../../replay/verifier/revverify.c"
#undef main

static int false_lit;
static int band(int a, int b) { int x[2]={a,b}; return mv_and(x,2); }
static void addword(int *out,const int *a,const int *b,int width,int sub) {
    int carry=sub ? -false_lit : false_lit;
    for(int i=0;i<width;i++) {
        int bi=sub ? -b[i] : b[i];
        int t=mv_xor(a[i],bi);
        out[i]=mv_xor(t,carry);
        carry=mv_or2(band(a[i],bi),band(t,carry));
    }
}
static void source(int *out,const int *x,const int *y,const int *a,int w) {
    if(w<1 || w>32) die("invalid word width");
    int term[32],one[32],two[32],x1[32],x2[32],x3[32],ym2[32],ypa[32];
    for(int i=0;i<w;i++) {
        one[i]= i==0 ? -false_lit : false_lit;
        two[i]= i==1 ? -false_lit : false_lit;
        term[i]=band(mv_or2(a[i],one[i]),y[i]);
    }
    addword(x1,x,term,w,0);
    addword(x2,x1,y,w,1);
    addword(ym2,y,two,w,1);
    addword(x3,x2,ym2,w,0);
    addword(ypa,y,a,w,0);
    for(int i=0;i<w;i++) out[i]=mv_xor(x3[i],ypa[i]);
}
static void emit(const char *path) {
    FILE *f=fopen(path,"w"); if(!f) die("cannot write miter");
    fprintf(f,"p cnf %d %ld\n",mv_n,mv_ncl);
    for(size_t i=0;i<mv_len;i++) fprintf(f,mv_cl[i]?"%d ":"0\n",mv_cl[i]);
    fclose(f); printf("vars=%d clauses=%ld\n",mv_n,mv_ncl);
}
int main(int argc,char **argv) {
    if(argc!=4) { fprintf(stderr,"usage: source_miter REAL OUT.cnf circuit | source_miter WIDTH OUT.cnf control|mutant\n");return 2; }
    mv_mutant=0;g_intended=0;
    int out[32],x[32],y[32],a[32];
    if(!strcmp(argv[3],"control") || !strcmp(argv[3],"mutant")) {
        int w=atoi(argv[1]); if(w<1 || w>3) die("control width outside1..3");
        mv_n=3*w;
        for(int i=0;i<w;i++) {x[i]=i+1;y[i]=w+i+1;a[i]=2*w+i+1;}
        false_lit=++mv_n;int f=-false_lit;mv_clause(&f,1);
        source(out,x,y,a,w);
        int table[32],diff[32];for(int i=0;i<w;i++)table[i]=++mv_n;
        unsigned mask=(1u<<w)-1u;
        for(unsigned bits=0;bits<(1u<<(3*w));bits++) {
            unsigned xv=bits&mask,yv=(bits>>w)&mask,av=(bits>>(2*w))&mask;
            unsigned value=xv;
            value=(value+((av|1u)&yv))&mask;
            value=(value-yv)&mask;
            value=(value+((yv-2u)&mask))&mask;
            value^=(yv+av)&mask;
            if(!strcmp(argv[3],"mutant") && bits==0) value^=1u;
            for(int i=0;i<w;i++) {
                int cl[11];for(int j=0;j<3*w;j++)cl[j]=(bits&(1u<<j))?-(j+1):j+1;
                cl[3*w]=(value&(1u<<i))?table[i]:-table[i];mv_clause(cl,3*w+1);
            }
        }
        for(int i=0;i<w;i++) diff[i]=mv_xor(out[i],table[i]);
        mv_clause(diff,w);
    } else if(!strcmp(argv[3],"circuit")) {
        static Circ c;if(parse(argv[1],&c))die("parse failure");
        if(c.n!=224 || c.nin!=224 || c.nout!=224 || c.ncv)die("wrong circuit shape");
        int wires[224];mv_n=c.n;
        for(int i=0;i<c.n;i++) {
            wires[i]=i+1;
            if(c.cons[i]!=(i<96?'-':i==96?'1':'0'))die("unexpected constants");
            if(i>=96) {int lit=c.cons[i]=='1'?i+1:-(i+1);mv_clause(&lit,1);}
        }
        for(int i=0;i<32;i++) {
            char nm[32]; const char *prefix[3]={"xx","yy","a"};
            for(int j=0;j<3;j++) {snprintf(nm,sizeof nm,"%s.%d",prefix[j],i);if(strcmp(c.inname[32*j+i],nm)||strcmp(c.outname[32*j+i],nm))die("wrong declared input/output binding");}
            x[i]=i+1;y[i]=33+i;a[i]=65+i;
        }
        false_lit=++mv_n;int f=-false_lit;mv_clause(&f,1);
        source(out,x,y,a,32);
        if(mv_circ(&c,wires))die("unsupported gates");
        int diff[32];for(int i=0;i<32;i++)diff[i]=mv_xor(out[i],wires[i]);mv_clause(diff,32);
    } else die("unknown mode");
    emit(argv[2]);return 0;
}
