#include <math.h>
#include <stdlib.h>
/* t: n*9 cam-space coords, c: n*4 rgba (shaded) */
void ras(const float*t,const float*c,int n,float k,int W,int H,float*img,float*z){
 for(int i=0;i<n;i++){const float*p=t+i*9,*q=c+i*4;float X[8],Y[8],Z[8];int m=0;
  for(int a=0;a<3;a++){int b=(a+1)%3;float za=p[a*3+2],zb=p[b*3+2];
   if(za>.2f){X[m]=p[a*3];Y[m]=p[a*3+1];Z[m++]=za;}
   if((za>.2f)!=(zb>.2f)){float u=(.2f-za)/(zb-za);X[m]=p[a*3]+u*(p[b*3]-p[a*3]);Y[m]=p[a*3+1]+u*(p[b*3+1]-p[a*3+1]);Z[m++]=.2f;}}
  for(int j=0;j<m;j++){X[j]=W*.5f+X[j]/Z[j]*k;Y[j]=H*.5f-Y[j]/Z[j]*k;Z[j]=1/Z[j];}
  for(int j=1;j+1<m;j++){float ax=X[0],ay=Y[0],bx=X[j],by=Y[j],cx=X[j+1],cy=Y[j+1];float D=(by-cy)*(ax-cx)+(cx-bx)*(ay-cy);if(fabsf(D)<1e-9f)continue;
   int x0=fmaxf(0,fminf(ax,fminf(bx,cx))),x1=fminf(W-1,fmaxf(ax,fmaxf(bx,cx))),y0=fmaxf(0,fminf(ay,fminf(by,cy))),y1=fminf(H-1,fmaxf(ay,fmaxf(by,cy)));
   for(int y=y0;y<=y1;y++)for(int x=x0;x<=x1;x++){float a=((by-cy)*(x+.5f-cx)+(cx-bx)*(y+.5f-cy))/D,b=((cy-ay)*(x+.5f-cx)+(ax-cx)*(y+.5f-cy))/D,g=1-a-b;if(a<0||b<0||g<0)continue;float iz=a*Z[0]+b*Z[j]+g*Z[j+1];float*zz=z+y*W+x;if(iz<=*zz)continue;*zz=iz;for(int e=0;e<3;e++)img[(y*W+x)*3+e]=q[e];}}}}
