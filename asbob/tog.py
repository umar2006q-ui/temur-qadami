"""Uzoq tog'lar: tizmalar + yuz minglab yomg'ir tomchisi yuvgan jarliklar. python3 asbob/tog.py <vaqtinchalik papka>
Chiqadi: model/tog.glb, rasm/tog_n.png (rg qiyalik, b suv yo'llari)"""
import sys,numpy as np
from numba import njit
from scipy.ndimage import gaussian_filter as gf, zoom
from PIL import Image
from jangchi import soddala,yoz
N=1024; Y=560.; r=np.random.default_rng(7); q=np.linspace(-Y,Y,N); X,Z=np.meshgrid(q,q); D=np.maximum(abs(X),abs(Z)); R=np.hypot(X,Z)
def shovqin(n,k): # n katakli silliq shovqin, -1..1
    a=r.normal(size=(n+4,n+4)); a=zoom(a,(N/n),order=3)[:N,:N]; return a/abs(a).max()
def tizma(n0,okt,g=.5):
    h=0;a=1;w=1
    for o in range(okt): t=(1-abs(shovqin(n0*2**o,o)*1.9).clip(0,1))**2; h=h+a*t*w; w=np.clip(t*1.6,0,1); a*=g
    return h
def ss(a,b,x): t=np.clip((x-a)/(b-a),0,1); return t*t*(3-2*t)
T=tizma(7,6); T/=T.max(); K=shovqin(5,0)*.5+.5
H=ss(150,430,R)*(35+120*T*(.45+.75*K))+ss(141,260,D)*14*(shovqin(24,1)*.5+.6)
@njit(cache=True)
def yuv(h,n,urug):
    np.random.seed(urug); S=h.shape[0]; oq=np.zeros_like(h)
    for _ in range(n):
        x=np.random.random()*(S-3)+1; y=np.random.random()*(S-3)+1; dx=dy=0.; v=1.; w=1.; s=0.
        for q in range(48):
            i=int(x);j=int(y);u=x-i;t=y-j
            a,b,c,d=h[j,i],h[j,i+1],h[j+1,i],h[j+1,i+1]
            gx=(b-a)*(1-t)+(d-c)*t; gy=(c-a)*(1-u)+(d-b)*u; h0=a*(1-u)*(1-t)+b*u*(1-t)+c*(1-u)*t+d*u*t
            dx=dx*.08-gx*.92; dy=dy*.08-gy*.92; l=np.hypot(dx,dy)
            if l<1e-7: break
            dx/=l;dy/=l; x+=dx;y+=dy
            if x<1 or y<1 or x>S-3 or y>S-3: break
            i2=int(x);j2=int(y);u2=x-i2;t2=y-j2
            h1=h[j2,i2]*(1-u2)*(1-t2)+h[j2,i2+1]*u2*(1-t2)+h[j2+1,i2]*(1-u2)*t2+h[j2+1,i2+1]*u2*t2
            f=h1-h0; c0=max(-f,.02)*v*w*3.5; oq[j,i]+=w
            if s>c0 or f>0: m=min(f,s) if f>0 else (s-c0)*.25; s-=m; e=m
            else: m=min((c0-s)*.3,-f); s+=m; e=-m
            h[j,i]+=e*(1-u)*(1-t);h[j,i+1]+=e*u*(1-t);h[j+1,i]+=e*(1-u)*t;h[j+1,i+1]+=e*u*t
            v=np.sqrt(max(.01,v*v-f*.8)); w*=.975
    return oq
oq=yuv(H,900000,3); H=gf(H,.7)
# maydon chetiga ulanish: 134 m gacha yer tagida, 146 m dan keyin ko'tariladi
H=np.where(D<150,-4+ss(134,147,D)*10,6+H*ss(147,175,D)); H=gf(H,.8)
B=zoom(H,2,order=1); d=zoom(gf(r.normal(size=(N,N)),1.),2,order=1)+.6*r.normal(size=(2*N,2*N)); st=np.hypot(*np.gradient(B)); B=gf(B,.7)+d*np.clip(st*1.2-.2,0,1)*.35
gz,gx=np.gradient(B,2*Y/(2*N)); n=np.dstack([-gx,np.ones_like(gx),-gz]); n/=np.linalg.norm(n,axis=2,keepdims=True)
su=zoom(np.clip(np.log1p(gf(oq,.6))/5,0,1),2,order=1)
Image.fromarray((np.dstack([n[...,0]*.5+.5,n[...,2]*.5+.5,su]).clip(0,1)*255).astype('uint8')).save('rasm/tog_n.png')
g=np.arange(N*N).reshape(N,N); a,b,c,e=(x.ravel() for x in(g[:-1,:-1],g[:-1,1:],g[1:,:-1],g[1:,1:])); k=(D[:-1,:-1].ravel()>132); F=np.r_[np.c_[a,c,b][k],np.c_[b,c,e][k]]
V=np.c_[X.ravel(),H.ravel(),Z.ravel()]; gz,gx=np.gradient(H,q[1]-q[0]); Nn=np.c_[-gx.ravel(),np.ones(N*N),-gz.ravel()]; Nn/=np.linalg.norm(Nn,axis=1,keepdims=True)
o=np.zeros((N*N,1)); i=np.unique(F); m=np.zeros(N*N,int); m[i]=np.arange(len(i)); F=m[F]
D2=(V[i],Nn[i],V[i][:,[0,2]]/(2*Y)+.5,F,np.zeros(len(i)),np.zeros((len(i),4)))
# yaqin joy mayda, uzoq joy yirik uchburchak: masofaga bo'lib soddalashtiriladi
s=1/np.maximum(np.hypot(V[i][:,0],V[i][:,2]),150)[:,None]*150; r_=soddala((V[i]*1.,Nn[i]*20.,D2[2]*0,F,D2[4],D2[5]),46000)
V=r_[0]; yoz('tog',(V,r_[1]/20,V[:,[0,2]]/(2*Y)+.5,r_[3],r_[4],r_[5]))
