// analytic distance fields + corridor burning
#include <math.h>
#include <stdlib.h>
#define MAX(a,b) ((a)>(b)?(a):(b))
#define MIN(a,b) ((a)<(b)?(a):(b))
// seg: x0,y0,x1,y1,hw  -> g=min(g, dist-hw)
void segs(float*g,int n,double ox,double oy,double c,const double*s,int m,double r){
 for(int k=0;k<m;k++){const double*q=s+5*k;double hw=q[4],R=hw+r;
  int i0=MAX(0,(int)floor((MIN(q[0],q[2])-R-ox)/c)),i1=MIN(n-1,(int)ceil((MAX(q[0],q[2])+R-ox)/c));
  int j0=MAX(0,(int)floor((MIN(q[1],q[3])-R-oy)/c)),j1=MIN(n-1,(int)ceil((MAX(q[1],q[3])+R-oy)/c));
  double dx=q[2]-q[0],dy=q[3]-q[1],L=dx*dx+dy*dy; if(L<1e-9)L=1e-9;
  for(int j=j0;j<=j1;j++)for(int i=i0;i<=i1;i++){double x=ox+i*c-q[0],y=oy+j*c-q[1],t=(x*dx+y*dy)/L;t=t<0?0:t>1?1:t;x-=t*dx;y-=t*dy;
   float d=(float)(sqrt(x*x+y*y)-hw); if(d<g[j*n+i])g[j*n+i]=d;}}}
// polygon rings (evenodd) -> signed distance, min-combined
void poly(float*g,int n,double ox,double oy,double c,const double*p,const int*len,int nr,double r){
 double X0=1e18,X1=-1e18,Y0=1e18,Y1=-1e18;int tot=0;for(int k=0;k<nr;k++)tot+=len[k];
 for(int k=0;k<tot;k++){X0=MIN(X0,p[2*k]);X1=MAX(X1,p[2*k]);Y0=MIN(Y0,p[2*k+1]);Y1=MAX(Y1,p[2*k+1]);}
 int i0=MAX(0,(int)floor((X0-r-ox)/c)),i1=MIN(n-1,(int)ceil((X1+r-ox)/c)),j0=MAX(0,(int)floor((Y0-r-oy)/c)),j1=MIN(n-1,(int)ceil((Y1+r-oy)/c));
 int w=i1-i0+1,h=j1-j0+1; if(w<=0||h<=0)return;
 float*d=malloc(sizeof(float)*w*h);unsigned char*in=calloc(w*h,1);for(int k=0;k<w*h;k++)d[k]=(float)r;
 const double*q=p;for(int k=0;k<nr;k++){int L=len[k];for(int a=0;a<L;a++){int b=(a+1)%L;double ax=q[2*a],ay=q[2*a+1],bx=q[2*b],by=q[2*b+1],dx=bx-ax,dy=by-ay,LL=dx*dx+dy*dy;if(LL<1e-9)continue;
   int a0=MAX(i0,(int)floor((MIN(ax,bx)-r-ox)/c)),a1=MIN(i1,(int)ceil((MAX(ax,bx)+r-ox)/c)),b0=MAX(j0,(int)floor((MIN(ay,by)-r-oy)/c)),b1=MIN(j1,(int)ceil((MAX(ay,by)+r-oy)/c));
   for(int j=b0;j<=b1;j++)for(int i=a0;i<=a1;i++){double x=ox+i*c-ax,y=oy+j*c-ay,t=(x*dx+y*dy)/LL;t=t<0?0:t>1?1:t;x-=t*dx;y-=t*dy;float e=(float)sqrt(x*x+y*y);float*D=&d[(j-j0)*w+i-i0];if(e<*D)*D=e;}
   int s0=MAX(j0,(int)floor((MIN(ay,by)-oy)/c)),s1=MIN(j1,(int)ceil((MAX(ay,by)-oy)/c));
   for(int j=s0;j<=s1;j++){double y=oy+j*c;if((ay>y)==(by>y))continue;double x=ax+(y-ay)/(by-ay)*(bx-ax);int e=(int)floor((x-ox)/c);if(e>i1)e=i1;if(e>=i0){in[(j-j0)*w+e-i0]^=1;}}}
  q+=2*L;}
 for(int j=0;j<h;j++){int s=0;for(int i=w-1;i>=0;i--){s^=in[j*w+i];float e=s?-d[j*w+i]:d[j*w+i];float*G=&g[(j+j0)*n+i+i0];if(e<*G)*G=e;}}
 free(d);free(in);}
// burn: seg x0,y0,h0,x1,y1,h1,hw -> weighted target height. best = min dist-hw
void burn(float*H,float*B,int W,int Hh,double ox,double oy,double c,const double*s,int m,double in,double out,double drop){
 for(int k=0;k<m;k++){const double*q=s+7*k;double hw=q[6],R=hw+out;
  int i0=MAX(0,(int)floor((MIN(q[0],q[3])-R-ox)/c)),i1=MIN(W-1,(int)ceil((MAX(q[0],q[3])+R-ox)/c));
  int j0=MAX(0,(int)floor((MIN(q[1],q[4])-R-oy)/c)),j1=MIN(Hh-1,(int)ceil((MAX(q[1],q[4])+R-oy)/c));
  double dx=q[3]-q[0],dy=q[4]-q[1],L=dx*dx+dy*dy;if(L<1e-9)L=1e-9;
  for(int j=j0;j<=j1;j++)for(int i=i0;i<=i1;i++){double x=ox+i*c-q[0],y=oy+j*c-q[1],t=(x*dx+y*dy)/L;t=t<0?0:t>1?1:t;double u=x-t*dx,v=y-t*dy;
   double d=sqrt(u*u+v*v)-hw;if(d>out)continue;long id=(long)j*W+i;if(d<B[id]){B[id]=(float)d;H[id]=(float)(q[2]+t*(q[5]-q[2]));}}}}
