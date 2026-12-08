#include <algorithm>
#include <array>
#include <cassert>
#include <cmath>
#include <chrono>
#include <cstdint>
#include <cstdio>
#include <cstdlib>
#include <cstring>
#include <fstream>
#include <iomanip>
#include <iostream>
#include <limits>
#include <map>
#include <queue>
#include <sstream>
#include <string>
#include <tuple>
#include <utility>
#include <vector>

extern "C" {
typedef long mpfr_prec_t;
typedef long mpfr_exp_t;
typedef int mpfr_sign_t;
typedef unsigned long mp_limb_t;
typedef struct { mpfr_prec_t _mpfr_prec; mpfr_sign_t _mpfr_sign; mpfr_exp_t _mpfr_exp; mp_limb_t *_mpfr_d; } __mpfr_struct;
typedef struct { __mpfr_struct left; __mpfr_struct right; } __mpfi_struct;
typedef __mpfi_struct* mpfi_ptr;
typedef const __mpfi_struct* mpfi_srcptr;
typedef __mpfr_struct* mpfr_ptr;
typedef const __mpfr_struct* mpfr_srcptr;
static_assert(sizeof(__mpfr_struct)==32, "Unexpected MPFR ABI layout");
static_assert(sizeof(__mpfi_struct)==64, "Unexpected MPFI ABI layout");
void mpfi_init2(mpfi_ptr, mpfr_prec_t);
void mpfi_clear(mpfi_ptr);
int mpfi_set_d(mpfi_ptr,double);
int mpfi_interv_d(mpfi_ptr,double,double);
int mpfi_add(mpfi_ptr,mpfi_srcptr,mpfi_srcptr);
int mpfi_sub(mpfi_ptr,mpfi_srcptr,mpfi_srcptr);
int mpfi_mul(mpfi_ptr,mpfi_srcptr,mpfi_srcptr);
int mpfi_div(mpfi_ptr,mpfi_srcptr,mpfi_srcptr);
int mpfi_sqr(mpfi_ptr,mpfi_srcptr);
int mpfi_neg(mpfi_ptr,mpfi_srcptr);
int mpfi_mul_d(mpfi_ptr,mpfi_srcptr,double);
int mpfi_add_d(mpfi_ptr,mpfi_srcptr,double);
int mpfi_sub_d(mpfi_ptr,mpfi_srcptr,double);
int mpfi_d_sub(mpfi_ptr,double,mpfi_srcptr);
int mpfi_get_left(mpfr_ptr,mpfi_srcptr);
int mpfi_get_right(mpfr_ptr,mpfi_srcptr);
int mpfi_has_zero(mpfi_srcptr);
mpfr_prec_t mpfi_get_prec(mpfi_srcptr);
const char* mpfi_get_version(void);
void mpfr_init2(mpfr_ptr,mpfr_prec_t);
void mpfr_clear(mpfr_ptr);
double mpfr_get_d(mpfr_srcptr,int);
}

static constexpr int MPFR_RNDU = 2;
static constexpr int MPFR_RNDD = 3;

struct Arena {
    std::vector<__mpfi_struct> p;
    size_t i = 0;
    __mpfr_struct left{}, right{};
    mpfr_prec_t prec;
    explicit Arena(size_t n=16000, mpfr_prec_t precision=256): p(n), prec(precision) {
        for (auto &x: p) mpfi_init2(&x,prec);
        mpfr_init2(&left,prec); mpfr_init2(&right,prec);
    }
    ~Arena(){ for(auto &x:p) mpfi_clear(&x); mpfr_clear(&left); mpfr_clear(&right); }
    void reset(){ i=0; }
    int fresh(){ if(i>=p.size()){ std::cerr<<"arena exhausted "<<i<<"\n"; std::abort(); } return (int)i++; }
    mpfi_ptr q(int h){ return &p[(size_t)h]; }
    mpfi_srcptr q(int h) const { return &p[(size_t)h]; }
    int c(double x){ int h=fresh(); mpfi_set_d(q(h),x); return h; }
    int iv(double a,double b){ int h=fresh(); mpfi_interv_d(q(h),a,b); return h; }
    int add(int a,int b){ int h=fresh(); mpfi_add(q(h),q(a),q(b)); return h; }
    int sub(int a,int b){ int h=fresh(); mpfi_sub(q(h),q(a),q(b)); return h; }
    int mul(int a,int b){ int h=fresh(); mpfi_mul(q(h),q(a),q(b)); return h; }
    int divi(int a,int b){ int h=fresh(); mpfi_div(q(h),q(a),q(b)); return h; }
    int sqr(int a){ int h=fresh(); mpfi_sqr(q(h),q(a)); return h; }
    int neg(int a){ int h=fresh(); mpfi_neg(q(h),q(a)); return h; }
    int md(int a,double s){ int h=fresh(); mpfi_mul_d(q(h),q(a),s); return h; }
    int ad(int a,double s){ int h=fresh(); mpfi_add_d(q(h),q(a),s); return h; }
    int sd(int a,double s){ int h=fresh(); mpfi_sub_d(q(h),q(a),s); return h; }
    int ds(double s,int a){ int h=fresh(); mpfi_d_sub(q(h),s,q(a)); return h; }
    std::pair<double,double> bounds(int a){
        mpfi_get_left(&left,q(a)); mpfi_get_right(&right,q(a));
        // Keep one additional binary64 ulp beyond MPFR's directed result.
        // This also makes a later decimal rendering safe, although the CSV
        // below uses exact hexadecimal binary64 literals.
        double lo=mpfr_get_d(&left,MPFR_RNDD);
        double hi=mpfr_get_d(&right,MPFR_RNDU);
        return {
            std::nextafter(lo,-std::numeric_limits<double>::infinity()),
            std::nextafter(hi, std::numeric_limits<double>::infinity())
        };
    }
};

struct AD2 { int v,n,x,nn,nx,xx; };
static Arena *G=nullptr;
static bool BAD_INTERVAL=false;
static int z(){ return G->c(0.0); }
static AD2 C(double a){ return {G->c(a),z(),z(),z(),z(),z()}; }
static AD2 Var(double a,double b,int axis){ return {G->iv(a,b),G->c(axis==0?1.0:0.0),G->c(axis==1?1.0:0.0),z(),z(),z()}; }
static AD2 Add(const AD2&a,const AD2&b){ return {G->add(a.v,b.v),G->add(a.n,b.n),G->add(a.x,b.x),G->add(a.nn,b.nn),G->add(a.nx,b.nx),G->add(a.xx,b.xx)}; }
static AD2 Sub(const AD2&a,const AD2&b){ return {G->sub(a.v,b.v),G->sub(a.n,b.n),G->sub(a.x,b.x),G->sub(a.nn,b.nn),G->sub(a.nx,b.nx),G->sub(a.xx,b.xx)}; }
static AD2 Neg(const AD2&a){ return {G->neg(a.v),G->neg(a.n),G->neg(a.x),G->neg(a.nn),G->neg(a.nx),G->neg(a.xx)}; }
static AD2 MulD(const AD2&a,double s){ return {G->md(a.v,s),G->md(a.n,s),G->md(a.x,s),G->md(a.nn,s),G->md(a.nx,s),G->md(a.xx,s)}; }
static AD2 AddD(const AD2&a,double s){ return {G->ad(a.v,s),a.n,a.x,a.nn,a.nx,a.xx}; }
static AD2 SubD(const AD2&a,double s){ return {G->sd(a.v,s),a.n,a.x,a.nn,a.nx,a.xx}; }
static AD2 DSub(double s,const AD2&a){ return {G->ds(s,a.v),G->neg(a.n),G->neg(a.x),G->neg(a.nn),G->neg(a.nx),G->neg(a.xx)}; }
static AD2 Mul(const AD2&a,const AD2&b){
    int v=G->mul(a.v,b.v);
    int n=G->add(G->mul(a.n,b.v),G->mul(a.v,b.n));
    int x=G->add(G->mul(a.x,b.v),G->mul(a.v,b.x));
    int nn=G->add(G->add(G->mul(a.nn,b.v),G->md(G->mul(a.n,b.n),2.0)),G->mul(a.v,b.nn));
    int nx=G->add(G->add(G->add(G->mul(a.nx,b.v),G->mul(a.n,b.x)),G->mul(a.x,b.n)),G->mul(a.v,b.nx));
    int xx=G->add(G->add(G->mul(a.xx,b.v),G->md(G->mul(a.x,b.x),2.0)),G->mul(a.v,b.xx));
    return {v,n,x,nn,nx,xx};
}
static AD2 Inv(const AD2&a){
    if(mpfi_has_zero(G->q(a.v))){ BAD_INTERVAL=true; return C(0.0); }
    int inv=G->divi(G->c(1.0),a.v); int inv2=G->sqr(inv); int inv3=G->mul(inv2,inv);
    int n=G->neg(G->mul(a.n,inv2)); int x=G->neg(G->mul(a.x,inv2));
    int nn=G->sub(G->md(G->mul(G->sqr(a.n),inv3),2.0),G->mul(a.nn,inv2));
    int nx=G->sub(G->md(G->mul(G->mul(a.n,a.x),inv3),2.0),G->mul(a.nx,inv2));
    int xx=G->sub(G->md(G->mul(G->sqr(a.x),inv3),2.0),G->mul(a.xx,inv2));
    return {inv,n,x,nn,nx,xx};
}
static AD2 Div(const AD2&a,const AD2&b){ return Mul(a,Inv(b)); }
static AD2 Sqr(const AD2&a){ return Mul(a,a); }
static AD2 DDiv(double s,const AD2&a){ return Div(C(s),a); }

struct AtlasData {
    uint64_t Nn=0,Nxt=0,Nz=0,Nct=0,Ncq=0;
    std::vector<double> n,xt,z,ct,cq;
    bool load(const std::string&path){
        std::ifstream f(path,std::ios::binary); if(!f) return false; char magic[8]; f.read(magic,8); if(std::string(magic,8)!="BMSPLN01") return false;
        f.read((char*)&Nn,8);f.read((char*)&Nxt,8);f.read((char*)&Nz,8);f.read((char*)&Nct,8);f.read((char*)&Ncq,8);
        n.resize(Nn);xt.resize(Nxt);z.resize(Nz);ct.resize(Nct);cq.resize(Ncq);
        f.read((char*)n.data(),(std::streamsize)(8*Nn));f.read((char*)xt.data(),(std::streamsize)(8*Nxt));f.read((char*)z.data(),(std::streamsize)(8*Nz));f.read((char*)ct.data(),(std::streamsize)(8*Nct));f.read((char*)cq.data(),(std::streamsize)(8*Ncq)); return (bool)f;
    }
    double CT(int a,int ni,int k,int ci) const { uint64_t xs=Nxt-1; return ct[(((uint64_t)a*(Nn-1)+(uint64_t)ni)*6u+(uint64_t)k)*xs+(uint64_t)ci]; }
    double CQ(int a,int ni,int k,int ci) const { uint64_t zs=Nz-1; return cq[(((uint64_t)a*(Nn-1)+(uint64_t)ni)*6u+(uint64_t)k)*zs+(uint64_t)ci]; }
};
static AtlasData A;

struct Box { int chart,ni,ci,ci2,depth; double nlo,nhi,clo,chi; uint64_t root_id=0; };
static bool load_boxes(const std::string&path,std::vector<Box>&b){
    std::ifstream f(path,std::ios::binary); if(!f) return false; char magic[8];f.read(magic,8);if(std::string(magic,8)!="BMBOX001")return false;uint64_t N;f.read((char*)&N,8);b.resize(N);
    uint64_t rid=0; for(auto &x:b){ x.root_id=rid++;int32_t q[5];f.read((char*)q,20);x.chart=q[0];x.ni=q[1];x.ci=q[2];x.ci2=q[3];x.depth=q[4];f.read((char*)&x.nlo,8);f.read((char*)&x.nhi,8);f.read((char*)&x.clo,8);f.read((char*)&x.chi,8);}return (bool)f;
}

static std::array<AD2,6> coeffs(bool tail,int ni,int ci,const AD2&n){
    AD2 dn=SubD(n,A.n[(size_t)ni]); std::array<AD2,6> out;
    for(int k=0;k<6;k++){
        AD2 v=C(tail?A.CQ(0,ni,k,ci):A.CT(0,ni,k,ci));
        v=Add(Mul(v,dn),C(tail?A.CQ(1,ni,k,ci):A.CT(1,ni,k,ci)));
        v=Add(Mul(v,dn),C(tail?A.CQ(2,ni,k,ci):A.CT(2,ni,k,ci)));
        v=Add(Mul(v,dn),C(tail?A.CQ(3,ni,k,ci):A.CT(3,ni,k,ci)));
        out[(size_t)k]=v;
    } return out;
}
static std::array<AD2,3> quintic(const std::array<AD2,6>&c,const AD2&d){
    AD2 f=c[0];for(int k=1;k<6;k++)f=Add(Mul(f,d),c[(size_t)k]);
    AD2 f1=MulD(c[0],5);for(auto ks: {std::pair<int,int>{1,4},{2,3},{3,2},{4,1}})f1=Add(Mul(f1,d),MulD(c[(size_t)ks.first],ks.second));
    AD2 f2=MulD(c[0],20);for(auto ks: {std::pair<int,int>{1,12},{2,6},{3,2}})f2=Add(Mul(f2,d),MulD(c[(size_t)ks.first],ks.second));
    return {f,f1,f2};
}
static AD2 sigma_ad(const AD2&n){ return Div(Neg(Sqr(SubD(n,2))),Mul(n,SubD(n,1))); }
static AD2 b1_ad(const AD2&n){ return Div(DSub(5,n),SubD(n,2)); }
struct State {AD2 h,hp,hpp,g_or_H,s_or_Hz,Hzz;};
static State tip_state(const Box&b,const AD2&n,const AD2&x){
    AD2 d=SubD(x,A.xt[(size_t)b.ci]);auto q=quintic(coeffs(false,b.ni,b.ci,n),d);AD2 g=q[0],gp=q[1],gpp=q[2],s=sigma_ad(n),x2=Sqr(x);
    AD2 h=Add(Add(C(1),Mul(s,x)),Mul(x2,g));
    AD2 hp=Add(s,Add(MulD(Mul(x,g),2),Mul(x2,gp)));
    AD2 hpp=Add(MulD(g,2),Add(MulD(Mul(x,gp),4),Mul(x2,gpp)));
    return {h,hp,hpp,g,s,C(0)};
}
static State tail_state(const Box&b,const AD2&n,const AD2&z,int ci){
    AD2 d=SubD(z,A.z[(size_t)ci]);auto q=quintic(coeffs(true,b.ni,ci,n),d);AD2 Q=q[0],Qp=q[1],Qpp=q[2],bb=b1_ad(n),z2=Sqr(z);
    AD2 H=Add(Add(C(1),Mul(bb,z)),Mul(z2,Q));
    AD2 Hz=Add(bb,Add(MulD(Mul(z,Q),2),Mul(z2,Qp)));
    AD2 Hzz=Add(MulD(Q,2),Add(MulD(Mul(z,Qp),4),Mul(z2,Qpp)));
    AD2 h=Mul(z,H);AD2 hp=Neg(Mul(z2,Add(H,Mul(z,Hz))));AD2 z3=Mul(z2,z),z4=Sqr(z2),z5=Mul(z4,z);
    AD2 hpp=Add(MulD(Mul(z3,H),2),Add(MulD(Mul(z4,Hz),4),Mul(z5,Hzz)));
    return {h,hp,hpp,H,Hz,Hzz};
}
static std::array<AD2,6> outputs(const Box&b,const AD2&n,const AD2&coord){
    AD2 h,hp,hpp,res,inv,kr,ko;
    if(b.chart==0){
        auto t=tip_state(b,n,coord);h=t.h;hp=t.hp;hpp=t.hpp;AD2 g=t.g_or_H,s=t.s_or_Hz,m=SubD(n,2),m2=Sqr(m);
        AD2 raw=Sub(Sub(MulD(Mul(Mul(Sqr(coord),h),hpp),2),Mul(Mul(m,h),SubD(h,1))),Mul(Mul(coord,hp),Sub(Mul(coord,hp),m)));
        res=Div(Mul(Sqr(AddD(coord,1)),raw),m);AD2 u=Sub(Neg(s),Mul(coord,g));kr=Div(Neg(hp),m2);ko=Div(u,m2);AD2 nm1=SubD(n,1);
        AD2 scalar=Add(MulD(Mul(nm1,kr),2),Mul(Mul(nm1,m),ko));AD2 phi=Div(Mul(coord,Sqr(Sub(Mul(m,u),hp))),Mul(m2,h));inv=SubD(Add(scalar,phi),1);
    } else if(b.chart==2){
        auto t=tail_state(b,n,coord,b.ci);h=t.h;hp=t.hp;hpp=t.hpp;AD2 H=t.g_or_H,Hz=t.s_or_Hz,Hzz=t.Hzz,m=SubD(n,2),m2=Sqr(m),z2=Sqr(coord);
        AD2 F=Sub(Add(Add(MulD(Mul(Mul(z2,H),Hzz),2),MulD(Mul(Mul(coord,H),Hz),6)),Mul(DSub(5,n),Sqr(H))),Add(Mul(m,Hz),Mul(z2,Sqr(Hz))));
        res=Div(Mul(Sqr(AddD(coord,1)),F),m);kr=Div(Neg(hp),m2);AD2 u=Sub(coord,Mul(z2,H));ko=Div(u,m2);AD2 nm1=SubD(n,1);
        AD2 scalar=Add(MulD(Mul(nm1,kr),2),Mul(Mul(nm1,m),ko));AD2 inside=Add(m,Mul(coord,Add(Mul(DSub(1,m),H),Mul(coord,Hz))));AD2 phi=Div(Sqr(inside),Mul(m2,H));inv=SubD(Add(scalar,phi),1);
    } else {
        auto t=tip_state(b,n,coord);AD2 z=DDiv(1,coord);auto u=tail_state(b,n,z,b.ci2);AD2 ht=t.h,pt=t.hp,qt=t.hpp,hh=u.h,ph=u.hp,qh=u.hpp;
        AD2 s=MulD(SubD(coord,8),.25),s2=Sqr(s),s3=Mul(s2,s),w=Mul(s3,Add(C(10),Add(MulD(s,-15),MulD(s2,6)))),sm1=SubD(s,1);
        AD2 w1=MulD(Mul(s2,Sqr(sm1)),7.5),w2=MulD(Mul(Mul(s,sm1),SubD(MulD(s,2),1)),3.75),ow=DSub(1,w);
        h=Add(Mul(ow,ht),Mul(w,hh));hp=Add(Add(Mul(ow,pt),Mul(w,ph)),Mul(w1,Sub(hh,ht)));
        hpp=Add(Add(Mul(ow,qt),Mul(w,qh)),Add(MulD(Mul(w1,Sub(ph,pt)),2),Mul(w2,Sub(hh,ht))));
        AD2 m=SubD(n,2),m2=Sqr(m);AD2 raw=Sub(Sub(MulD(Mul(Mul(Sqr(coord),h),hpp),2),Mul(Mul(m,h),SubD(h,1))),Mul(Mul(coord,hp),Sub(Mul(coord,hp),m)));
        res=Div(Mul(Sqr(AddD(coord,1)),raw),m);kr=Div(Neg(hp),m2);AD2 uu=Div(DSub(1,h),coord);ko=Div(uu,m2);AD2 nm1=SubD(n,1);
        AD2 scalar=Add(MulD(Mul(nm1,kr),2),Mul(Mul(nm1,m),ko));AD2 phi=Div(Mul(coord,Sqr(Sub(Mul(m,uu),hp))),Mul(m2,h));inv=SubD(Add(scalar,phi),1);
    }
    return {res,inv,h,hp,kr,ko};
}

struct Bounds { std::array<double,12> v{}; size_t arena_used=0; };
static Bounds eval_box(const Box&b){
    G->reset(); BAD_INTERVAL=false; double nm=.5*(b.nlo+b.nhi),cm=.5*(b.clo+b.chi);auto full=outputs(b,Var(b.nlo,b.nhi,0),Var(b.clo,b.chi,1)); if(BAD_INTERVAL){ Bounds out; out.v.fill(std::numeric_limits<double>::infinity()); out.arena_used=G->i; return out; } auto mid=outputs(b,Var(nm,nm,0),Var(cm,cm,1)); if(BAD_INTERVAL){ Bounds out; out.v.fill(std::numeric_limits<double>::infinity()); out.arena_used=G->i; return out; }
    // Form B-m inside MPFI.  Host-double subtraction can round the lower
    // delta inward, invalidating the centered-form enclosure.
    int dn=G->sub(G->iv(b.nlo,b.nhi),G->c(nm));
    int dc=G->sub(G->iv(b.clo,b.chi),G->c(cm));
    int dn2=G->sqr(dn),dc2=G->sqr(dc),dnc=G->mul(dn,dc);Bounds out;
    for(int k=0;k<6;k++){
        int lin=G->add(mid[(size_t)k].v,G->add(G->mul(mid[(size_t)k].n,dn),G->mul(mid[(size_t)k].x,dc)));
        int rem=G->add(G->md(G->mul(full[(size_t)k].nn,dn2),.5),G->add(G->mul(full[(size_t)k].nx,dnc),G->md(G->mul(full[(size_t)k].xx,dc2),.5)));
        auto q=G->bounds(G->add(lin,rem));out.v[(size_t)(2*k)]=q.first;out.v[(size_t)(2*k+1)]=q.second;
    } out.arena_used=G->i; return out;
}
static bool finite_bounds(const Bounds&o){for(double x:o.v)if(!std::isfinite(x))return false;return true;}
static bool accepted(const Bounds&o){
    if(!finite_bounds(o))return false;
    double r=std::max(std::abs(o.v[0]),std::abs(o.v[1]));double inv=std::max(std::abs(o.v[2]),std::abs(o.v[3]));
    return r<5e-2 && inv<1e-2 && o.v[4]>0 && o.v[7]<0 && o.v[8]>0 && o.v[10]>0;
}
static double fail_score(const Bounds&o){
    if(!finite_bounds(o))return 1e300;
    double s=std::max(std::abs(o.v[0]),std::abs(o.v[1]))/0.05;
    s=std::max(s,std::max(std::abs(o.v[2]),std::abs(o.v[3]))/0.01);
    if(o.v[4]<=0)s=std::max(s,1.0+std::abs(o.v[4]));if(o.v[7]>=0)s=std::max(s,1.0+o.v[7]);if(o.v[8]<=0)s=std::max(s,1.0+std::abs(o.v[8]));if(o.v[10]<=0)s=std::max(s,1.0+std::abs(o.v[10]));return s;
}
static std::pair<Box,Box> split_box(const Box&b){
    // Split the dimension with the larger normalized fraction of its native spline cell.
    double nw=A.n[(size_t)b.ni+1]-A.n[(size_t)b.ni];double cw;
    if(b.chart==0)cw=A.xt[(size_t)b.ci+1]-A.xt[(size_t)b.ci];
    else if(b.chart==2)cw=A.z[(size_t)b.ci+1]-A.z[(size_t)b.ci];
    else cw=A.xt[(size_t)b.ci+1]-A.xt[(size_t)b.ci];
    double rn=(b.nhi-b.nlo)/nw, rc=(b.chi-b.clo)/cw;Box a=b,c=b;a.depth=b.depth+1;c.depth=b.depth+1;
    if(b.chart!=2 || rc>=0.25*rn){double m=.5*(b.clo+b.chi);a.chi=m;c.clo=m;}else{double m=.5*(b.nlo+b.nhi);a.nhi=m;c.nlo=m;}
    return {a,c};
}

struct Summary {
    uint64_t seed=0,accepted=0,evaluations=0,subdivisions=0,maxdepth=0,failed=0;size_t maxarena=0;
    double supres=0,supinv=0,infh=std::numeric_limits<double>::infinity(),suphp=-std::numeric_limits<double>::infinity(),infkr=std::numeric_limits<double>::infinity(),infko=std::numeric_limits<double>::infinity();
    std::map<int,uint64_t> depthcounts;
};
static void update_summary(Summary&s,const Box&b,const Bounds&o){
    s.accepted++;s.maxdepth=std::max<uint64_t>(s.maxdepth,(uint64_t)b.depth);s.depthcounts[b.depth]++;s.maxarena=std::max(s.maxarena,o.arena_used);
    s.supres=std::max(s.supres,std::max(std::abs(o.v[0]),std::abs(o.v[1])));s.supinv=std::max(s.supinv,std::max(std::abs(o.v[2]),std::abs(o.v[3])));
    s.infh=std::min(s.infh,o.v[4]);s.suphp=std::max(s.suphp,o.v[7]);s.infkr=std::min(s.infkr,o.v[8]);s.infko=std::min(s.infko,o.v[10]);
}

int main(int argc,char**argv){
    std::string root="/mnt/data/bryant_mpfi_certificate/results";int prec=256,maxdepth=18;uint64_t maxboxes=20000000,seed_start=0,seed_count=UINT64_MAX;bool dry=false;
    for(int i=1;i<argc;i++){std::string a=argv[i];if(a=="--root"&&i+1<argc)root=argv[++i];else if(a=="--prec"&&i+1<argc)prec=std::atoi(argv[++i]);else if(a=="--max-depth"&&i+1<argc)maxdepth=std::atoi(argv[++i]);else if(a=="--max-boxes"&&i+1<argc)maxboxes=std::strtoull(argv[++i],nullptr,10);else if(a=="--seed-start"&&i+1<argc)seed_start=std::strtoull(argv[++i],nullptr,10);else if(a=="--seed-count"&&i+1<argc)seed_count=std::strtoull(argv[++i],nullptr,10);else if(a=="--dry")dry=true;}
    if(!A.load(root+"/atlas_data.bin")){std::cerr<<"failed atlas\n";return 2;}std::vector<Box> seeds;if(!load_boxes(root+"/seed_boxes.bin",seeds)){std::cerr<<"failed boxes\n";return 2;}
    uint64_t seed_end=std::min<uint64_t>(seeds.size(),seed_start+seed_count); if(seed_start>=seed_end){std::cerr<<"empty seed slice\n";return 2;} Arena arena(16000,prec);G=&arena;Summary s;s.seed=seed_end-seed_start;std::vector<Box> stack;stack.reserve((seed_end-seed_start)*2);for(uint64_t ii=seed_end;ii>seed_start;--ii)stack.push_back(seeds[(size_t)(ii-1)]);
    std::ofstream out;if(!dry){out.open(root+"/mpfi_box_certificate.csv");out<<"root_id,chart,n_index,coord_index,coord_index_2,n_lo,n_hi,coord_lo,coord_hi,depth,res_lo,res_hi,invariant_lo,invariant_hi,h_lo,h_hi,hp_lo,hp_hi,k_rad_lo,k_rad_hi,k_orb_lo,k_orb_hi\n";out<<std::hexfloat;}
    auto t0=std::chrono::steady_clock::now();double worstscore=0;Box worst{};Bounds worstb{};
    while(!stack.empty()){
        Box b=stack.back();stack.pop_back(); Bounds o=eval_box(b);s.evaluations++; double fs=fail_score(o);if(fs>worstscore){worstscore=fs;worst=b;worstb=o;}
        if(accepted(o)){
            update_summary(s,b,o);if(!dry)out<<b.root_id<<','<<b.chart<<','<<b.ni<<','<<b.ci<<','<<b.ci2<<','<<b.nlo<<','<<b.nhi<<','<<b.clo<<','<<b.chi<<','<<b.depth<<','<<o.v[0]<<','<<o.v[1]<<','<<o.v[2]<<','<<o.v[3]<<','<<o.v[4]<<','<<o.v[5]<<','<<o.v[6]<<','<<o.v[7]<<','<<o.v[8]<<','<<o.v[9]<<','<<o.v[10]<<','<<o.v[11]<<'\n';
        } else if(b.depth<maxdepth && s.evaluations+stack.size()+2<maxboxes){auto ch=split_box(b);stack.push_back(ch.second);stack.push_back(ch.first);s.subdivisions++;}
        else {s.failed++;if(s.failed<20)std::cerr<<"FAIL depth="<<b.depth<<" chart="<<b.chart<<" n="<<b.nlo<<","<<b.nhi<<" c="<<b.clo<<","<<b.chi<<" score="<<fs<<" res="<<o.v[0]<<","<<o.v[1]<<" inv="<<o.v[2]<<","<<o.v[3]<<" h="<<o.v[4]<<" hp="<<o.v[7]<<"\n";}
        if(s.evaluations%10000==0){auto tt=std::chrono::duration<double>(std::chrono::steady_clock::now()-t0).count();std::cerr<<"eval="<<s.evaluations<<" acc="<<s.accepted<<" stack="<<stack.size()<<" split="<<s.subdivisions<<" fail="<<s.failed<<" sec="<<tt<<"\n";}
    }
    auto secs=std::chrono::duration<double>(std::chrono::steady_clock::now()-t0).count();
    std::ofstream js(root+"/mpfi_certificate_summary.json");js<<std::setprecision(17);js<<"{\n  \"backend\": \"MPFI "<<mpfi_get_version()<<" directed arbitrary-precision interval arithmetic\",\n  \"precision_bits\": "<<prec<<",\n  \"seed_boxes\": "<<s.seed<<",\n  \"accepted_boxes\": "<<s.accepted<<",\n  \"evaluations\": "<<s.evaluations<<",\n  \"subdivisions\": "<<s.subdivisions<<",\n  \"failed_boxes\": "<<s.failed<<",\n  \"max_depth\": "<<s.maxdepth<<",\n  \"max_arena_used\": "<<s.maxarena<<",\n  \"seconds\": "<<secs<<",\n  \"sup_abs_residual\": "<<s.supres<<",\n  \"sup_abs_invariant\": "<<s.supinv<<",\n  \"inf_h\": "<<s.infh<<",\n  \"sup_h_xi\": "<<s.suphp<<",\n  \"inf_K_rad\": "<<s.infkr<<",\n  \"inf_K_orb\": "<<s.infko<<",\n  \"exact_binary64_bounds\": {";
    js<<std::hexfloat
      <<"\n    \"sup_abs_residual\": \""<<s.supres<<"\"," 
      <<"\n    \"sup_abs_invariant\": \""<<s.supinv<<"\"," 
      <<"\n    \"inf_h\": \""<<s.infh<<"\"," 
      <<"\n    \"sup_h_xi\": \""<<s.suphp<<"\"," 
      <<"\n    \"inf_K_rad\": \""<<s.infkr<<"\"," 
      <<"\n    \"inf_K_orb\": \""<<s.infko<<"\"\n  },";
    js<<std::defaultfloat<<"\n  \"depth_counts\": {";bool first=true;for(auto &kv:s.depthcounts){if(!first)js<<',';first=false;js<<"\n    \""<<kv.first<<"\": "<<kv.second;}js<<"\n  }\n}\n";
    std::cout<<"MPFI "<<mpfi_get_version()<<" prec="<<prec<<" seed="<<s.seed<<" accepted="<<s.accepted<<" eval="<<s.evaluations<<" split="<<s.subdivisions<<" failed="<<s.failed<<" maxdepth="<<s.maxdepth<<" sec="<<secs<<"\n";
    std::cout<<std::setprecision(17)<<"bounds res="<<s.supres<<" inv="<<s.supinv<<" h="<<s.infh<<" hp="<<s.suphp<<" kr="<<s.infkr<<" ko="<<s.infko<<" maxarena="<<s.maxarena<<"\n";
    return s.failed?1:0;
}
