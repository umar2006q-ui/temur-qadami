"""Shahar, qal'a, o'rda, xaroba va daraxtlar: CC-BY modellar + hisoblangan paxsa devorlar. python3 asbob/qala.py <vaqtinchalik papka>
Chiqadi: model/{shahar,qala,orda,xaroba,xitoy}{,_uzoq}.glb, rasm/qala{,_n}.jpg, model/daraxt{0,1,2}{,_uzoq}.glb, rasm/daraxt.png. Darvoza +z tomonda"""
import sys,numpy as np
from PIL import Image
from scipy.ndimage import gaussian_filter as gf
sys.argv=[sys.argv[0],sys.argv[1]]; from jangchi import MANBA,yukla,yoz,soddala
MANBA.update(uylar='86153c62',gumbaz='542ce00e',ravoq='21b2aa70',dar1='736ac8cc',dar2='b2379f57',buta='7a0f2bf2',otov='30b1f49a')
r=np.random.default_rng(5); n=512
def fbm(lo,p,ax=1.,ay=1.):
    q=np.hypot(*np.meshgrid(np.fft.fftfreq(n)*n*ax,np.fft.fftfreq(n)*n*ay)); a=np.where(q>=lo,1/np.maximum(q,1)**p,0); x=np.fft.ifft2(np.fft.fft2(r.standard_normal((n,n)))*a).real; return (x-x.mean())/x.std()
def nor(h,k): gy,gx=(np.roll(h,-1,0)-np.roll(h,1,0),np.roll(h,-1,1)-np.roll(h,1,1)); q=np.dstack([-gx*k,gy*k,np.ones_like(h)]); return ((q/np.linalg.norm(q,axis=2,keepdims=True)*.5+.5)*255).astype('u1')
A=Image.new('RGB',(2048,2048),(150,125,95)); B=Image.new('RGB',(2048,2048),(128,128,255))
def quy(i,c,m=None):
    x,y=i%4*512,i//4*512
    for a,q in((A,c),(B,m)):
        if q is not None: a.paste((q if isinstance(q,Image.Image) else Image.fromarray(np.uint8(q))).convert('RGB').resize((512,512),Image.LANCZOS),(x,y))
Y,X=np.mgrid[:n,:n]
# 0 paxsa: qatlam-qatlam urilgan loy, yomg'ir izlari, yoriqlar
q=(Y%128)/128; chok=np.exp(-(np.minimum(q,1-q)*128/3.5)**2); yor=np.exp(-(fbm(3,1.1)/.05)**2)*(fbm(2,1.5)>.5); iz=fbm(3,1.1,1,6.)
h=fbm(2,1.5)*.5+fbm(24,.8)*.35-chok*1.6-yor*1.8; c=np.array([176,146,108])*(1+.055*fbm(2,1.5)+.05*fbm(30,.7)+.05*iz-.22*chok-.25*yor)[...,None]; quy(0,c.clip(0,255),nor(gf(h,.8),.55))
# 1 g'isht
bh,bw=16,42.667; row=Y//bh; xx=(X+(row%2)*bw/2)%512; gx=np.minimum(xx%bw,bw-xx%bw); gy=np.minimum(Y%bh,bh-Y%bh); ch=np.exp(-(np.minimum(gx,gy)/1.6)**2); idd=((xx//bw).astype(int)*131+row*977)%997/997
ch0=ch; c=np.array([186,142,98])*(1+.16*(idd-.5)+.05*fbm(20,.7)+.05*fbm(2,1.4)-.28*ch)[...,None]; quy(1,c.clip(0,255),nor(gf(-ch*1.4+fbm(30,.7)*.25,.7),.7))
# 2 firuza koshin: girih naqshi
t=64; u,v=(X%t)/t-.5,(Y%t)/t-.5; a=np.arctan2(v,u); R=np.hypot(u,v); yul=np.abs(np.cos(a*4))*.16+.22; k1=R<yul; k2=np.abs(R-yul)<.035; k3=np.maximum(abs(u),abs(v))>.46
c=np.where(k1[...,None],[36,72,142],[42,142,150]); c=np.where((k2|k3)[...,None],[226,214,184],c)*(1+.07*fbm(12,.9)+.05*fbm(2,1.4))[...,None]; quy(2,c.clip(0,255),nor(gf((k2|k3)*.8+fbm(40,.6)*.15,.8),.5))
# 3 tom: somonli loy; 4 firuza gumbaz qirralari
c=np.array([158,132,98])*(1+.06*fbm(2,1.5)+.07*fbm(40,.5))[...,None]; quy(3,c.clip(0,255),nor(fbm(30,.7)*.4,.4))
ch=np.exp(-(np.minimum(Y%32,32-Y%32)/1.5)**2); c=np.array([44,138,148])*(1+.12*np.sin(X/512*np.pi*16)+.08*fbm(8,1.)-.3*ch+.05*fbm(40,.6))[...,None]; quy(4,c.clip(0,255),nor(gf(-ch+np.sin(X/512*np.pi*16)*1.5,.8),.5))
# 5 yog'och eshik
c=np.array([92,62,38])*(1+.12*fbm(3,1.,.2,3.)-.4*np.exp(-(np.minimum(X%64,64-X%64)/2.)**2))[...,None]; quy(5,c.clip(0,255))
def model(k,joy): # yuklangan model qismlari -> atlas kataklari
    o=[]
    for v,N,u,f,m in yukla(k):
        if m.name not in joy: continue
        i=joy[m.name]
        if i not in model.b: model.b.add(i); quy(i,np.asarray(m.baseColorTexture.convert('RGB'),float)*[1.,.93,.78] if k=='uylar' else m.baseColorTexture,m.normalTexture)
        u=np.c_[u[:,0],1-u[:,1]]; w=(u-np.floor(u.min(0)+1e-4)); w=np.where(w.max(0)>1.02,u%1.,w).clip(.004,.996); o.append((np.asarray(v,float),np.asarray(N,float),np.c_[(i%4+w[:,0])/4,(i//4+w[:,1])/4],np.asarray(f)))
    return o
model.b=set()
def kes(D,nn): # soddalashtirish
    v,N,u,f=D; q=soddala((v,N,u,f,np.zeros(len(v)),np.zeros((len(v),4))),nn); return q[0],q[1],q[2],q[3]
def birlash(L):
    k=0;o=[[],[],[],[]]
    for v,N,u,f in L: o[0].append(v);o[1].append(N);o[2].append(u);o[3].append(f+k);k+=len(v)
    return tuple(np.vstack(x) for x in o)
uy=[birlash([p]) for p in model('uylar',{'House_03':8,'House_01':9,'House_02':10})]
def meyor(D,b): # pastini 0 ga, balandligini b ga
    v,N,u,f=D; v=v-np.r_[(v.min(0)+v.max(0))[0]/2,v.min(0)[1],(v.min(0)+v.max(0))[2]/2]; return v*b/v[:,1].max(),N,u,f
uy=[meyor(d,b) for d,b in zip(uy,(4.2,3.6,6.2))]
rav=birlash(model('ravoq',{'stone_1':11,'muqarnas_ent_MAT':12})); rav=kes(meyor(rav,9.6),3600); gum=meyor(birlash(model('gumbaz',{'smallDome_MAT':13})),6.)
g_=gum[0]; k=np.abs(g_[gum[3]][...,1]).max(1)>.06; gum=(gum[0],gum[1],gum[2],gum[3][k]) # tagidagi taxta olib tashlanadi
print('ravoq',rav[0].min(0).round(1),rav[0].max(0).round(1),'gumbaz',g_.min(0).round(1),g_.max(0).round(1),[ (d[0].min(0).round(1),d[0].max(0).round(1),len(d[3])) for d in uy])
# 14 kigiz: o'tov usti, arqonlar, naqshli belbog'
ar=np.exp(-(np.minimum(X%128,128-X%128)/3.)**2)+np.exp(-(np.minimum(Y%170,170-Y%170)/3.)**2); bel=(Y>392)&(Y<440); nq=bel&((np.abs((X%64)-32)+np.abs(Y-416))<22)
c=np.array([206,196,176])*(1+.05*fbm(2,1.5)+.05*fbm(14,.9))[...,None]; c=np.where(bel[...,None],[128,44,34],c); c=np.where(nq[...,None],[214,176,96],c)*(1-.38*ar.clip(0,1))[...,None]; quy(14,c.clip(0,255),nor(gf(ar*1.2+fbm(20,.8)*.3,1.),.6))
def otov(s,x,z,b,a,seg): s.dum(x,z,[(3.*b,0),(3.05*b,1.75*b)],14,seg,2.1*b); s.dum(x,z,[(3.2*b,1.72*b),(2.3*b,2.65*b),(.75*b,3.35*b),(.7*b,3.5*b),(.01,3.55*b)],14,seg,9.*b); s.quti(x+np.sin(a)*3.02*b,z+np.cos(a)*3.02*b,1.1*b,.16,1.6*b,a=a,i=5,tom=None)
class Q: # quruvchi
    def __init__(s): s.L=[]
    def p(s,P,i,m=6.,uv=None): # to'rtburchak(lar): P (k,4,3) soat miliga teskari; m metr = bitta katak
        P=np.asarray(P,float).reshape(-1,4,3); N=np.cross(P[:,1]-P[:,0],P[:,3]-P[:,0]); N/=np.linalg.norm(N,axis=1,keepdims=True)+1e-9
        if uv is None:
            e=np.linalg.norm(P[:,1]-P[:,0],axis=1); b=np.linalg.norm(P[:,3]-P[:,0],axis=1); sx=r.random(len(P))*np.maximum(0,1-e/m); E=np.minimum(e/m,1); H=np.minimum(b/m,1); y0=P[:,0,1]/m%1; y0=np.where(y0+H>1,1-H,y0)
            uv=np.stack([np.c_[sx,1-y0],np.c_[sx+E,1-y0],np.c_[sx+E,1-y0-H],np.c_[sx,1-y0-H]],1)
        uv=np.asarray(uv).clip(.004,.996); U=np.stack([(i%4+uv[...,0])/4,(i//4+uv[...,1])/4],-1) if i<16 else np.stack([(3+(i%2+uv[...,0])/2)/4,(3+(i//2-8+uv[...,1])/2)/4],-1); a=np.arange(len(P))[:,None]*4; s.L.append((P.reshape(-1,3),np.repeat(N,4,0),U.reshape(-1,2),np.r_[a+[0,1,2],a+[0,2,3]]))
    def quti(s,x,z,w,d,h,y=0.,a=0.,i=0,tom=3,m=6.,kes=0.):
        c,q=np.cos(a),np.sin(a); f=lambda u,v,t:(x+c*u+q*v,t,z-q*u+c*v); b=[(-w/2,d/2),(w/2,d/2),(w/2,-d/2),(-w/2,-d/2)]
        for k in range(4):
            A_,B_=b[k],b[(k+1)%4]; L=np.hypot(A_[0]-B_[0],A_[1]-B_[1]); nx=max(1,int(np.ceil(L/m))); ny=max(1,int(np.ceil(h/m))); g=lambda t,e:f(*(np.array(A_)*(1-t)+np.array(B_)*t)*(1-kes*e),y+h*e)
            s.p([[g(j/nx,e/ny),g((j+1)/nx,e/ny),g((j+1)/nx,(e+1)/ny),g(j/nx,(e+1)/ny)] for j in range(nx) for e in range(ny)],i,m)
        if tom is not None: s.p([[f(*np.array(b[k])*(1-kes),y+h) for k in range(4)]],tom,max(w,d,m))
    def dum(s,x,z,prof,i,seg=12,m=6.,ur=None): # aylanma jism, prof [(r,y)...]
        t=np.linspace(0,2*np.pi,seg+1); P=[];U=[];N=[];l=0
        for (r0,y0),(r1,y1) in zip(prof,prof[1:]):
            dl=np.hypot(r1-r0,y1-y0)
            for k in range(seg):
                f=lambda rr,tt,yy:(x+rr*np.sin(tt),yy,z+rr*np.cos(tt)); P.append([f(r0,t[k],y0),f(r0,t[k+1],y0),f(r1,t[k+1],y1),f(r1,t[k],y1)]); q=(k%4)/4; v0=min(l%1.,1-min(dl/m,1)); v1=v0+min(dl/m,1); U.append([(q,1-v0),(q+.25,1-v0),(q+.25,1-v1),(q,1-v1)])
                ny=(r0-r1)/dl; nr=(y1-y0)/dl; N+=[(nr*np.sin(w),ny,nr*np.cos(w)) for w in(t[k],t[k+1],t[k+1],t[k])]
            l+=dl/m
        s.p(P,i,m,U); v,_,u,f=s.L[-1]; s.L[-1]=(v,np.array(N),u,f)
    def qoy(s,D,x,z,a=0.,b=1.,y=0.):
        v,N,u,f=D; c,q=np.cos(a),np.sin(a); M=np.array([[c,0,-q],[0,1,0],[q,0,c]]); s.L.append((v*b@M+[x,y,z],N@M,u,f))
    def yoz(s,nom):
        v,N,u,f=birlash(s.L); soya=np.clip(.62+v[:,1]*.12,0,1)*(1-.1*(v[:,1]<.05)); print(end=''); yoz(nom,(v,N,u,f,np.zeros(len(v)),np.c_[soya,soya,soya,np.zeros(len(v))]))
def devor(s,R,k,h,uz,xar=0.,burj=3.1):
    t=np.linspace(0,2*np.pi,k+1)[:-1]+np.pi/k; rr=R*(1+r.uniform(-.05,.05,k)); rr[[0,-1]]=R; P=np.c_[np.sin(t)*rr,np.cos(t)*rr]
    for i in range(k):
        a,b=P[i],P[(i+1)%k]; dar=i==k-1; d=b-a; L=np.hypot(*d); d=d/L; o=np.array([-d[1],d[0]]); o=o if o@(a+b)>0 else -o
        nx=max(1,int(L/(6. if not uz else 1e9))); kes=[]
        for j in range(nx):
            u0,u1=j/nx*L,(j+1)/nx*L
            if dar: # darvoza oralig'i
                G=4.6
                if uz: kes+=[(0,L/2-G),(L/2+G,L)]; break
                if u0<L/2-G: kes.append((u0,min(u1,L/2-G)))
                if u1>L/2+G: kes.append((max(u0,L/2+G),u1))
            else: kes.append((u0,u1))
        hh=lambda u:h*(1 if not xar else np.clip(.75+.55*np.sin(u*.9+i*2.1)*np.sin(u*.37+i),.12,1.))
        for u0,u1 in kes:
            if xar and r.random()<.16: continue
            f=lambda u,y,w:(a+d*u+o*w)[[0]].tolist()+[y]+(a+d*u+o*w)[[1]].tolist()
            h0,h1=hh(u0),hh(u1); q=[]
            for z0,z1 in ((0,.5),(.5,1.)) if not uz else ((0,1.),):
                w=lambda z,yon:(1.7-.75*z)*yon
                q.append([f(u0,h0*z0,w(z0,1)),f(u1,h1*z0,w(z0,1)),f(u1,h1*z1,w(z1,1)),f(u0,h0*z1,w(z1,1))]); q.append([f(u1,h1*z0,w(z0,-1)),f(u0,h0*z0,w(z0,-1)),f(u0,h0*z1,w(z1,-1)),f(u1,h1*z1,w(z1,-1))])
            q.append([f(u0,h0,.95),f(u1,h1,.95),f(u1,h1,-.95),f(u0,h0,-.95)])
            q=np.array(q); yo=np.array(([[o[0],0,o[1]],[-o[0],0,-o[1]]]*(len(q)//2))+[[0,1,0]]); t_=(np.cross(q[:,1]-q[:,0],q[:,3]-q[:,0])*yo).sum(1)<0; q[t_]=q[t_][:,[1,0,3,2]]; s.p(q,0,6.)
            if not uz and not xar:
                for u in np.arange(u0+.7,u1-.3,1.75): c=a+d*u+o*.62; s.quti(c[0],c[1],1.05,.55,1.05,h,np.arctan2(-d[1],d[0]),0,3)
        if not (xar and r.random()<.3):
            hb=h*(1.28 if not xar else r.uniform(.5,1.1)); s.dum(a[0],a[1],[(burj*1.12,0),(burj*.95,hb*.55),(burj*.82,hb)]+([(burj*.98,hb+.05),(burj*.98,hb+.9),(burj*.7,hb+.9),(0.01,hb+.35)] if not uz else [(0.01,hb+.1)]),0,14 if not uz else 7)
            if not uz and not xar:
                for q in np.linspace(0,2*np.pi,9)[:-1]: s.quti(a[0]+np.sin(q)*burj*.88,a[1]+np.cos(q)*burj*.88,.95,.5,.9,hb+.9,q,0,3)
    return (P[-1]+P[0])/2
def darvoza(s,m,uz,katta):
    x,z=m; b=1. if katta else .82; H=13.*b
    for q in(-1,1):
        s.quti(x+q*5.6*b,z,3.4*b,5.4*b,H,i=1,tom=3); s.dum(x+q*8.*b,z+.6,[(2.3*b,0),(2.*b,H*.7),(1.75*b,H*1.12),(2.1*b,H*1.13),(2.1*b,H*1.2),(1.5*b,H*1.22)],1,12 if not uz else 6); s.dum(x+q*8.*b,z+.6,[(1.5*b,H*1.22),(1.62*b,H*1.28),(1.3*b,H*1.36),(.6*b,H*1.42),(.01,H*1.46)],4,12 if not uz else 6)
    s.quti(x,z,7.9*b,5.4*b,H-9.4*b,9.4*b,i=1,tom=3); s.quti(x,z+2.75*b,14.4*b,.25,1.5*b,H-1.9*b,i=2,tom=2); s.quti(x,z,14.8*b,6.*b,.5,H,i=1,tom=3)
    for q in(-1,1): s.quti(x+q*5.6*b,z+2.75*b,1.5*b,.2,H*.62,1.,i=2,tom=2)
    s.quti(x,z-1.6*b,7.9*b,.4,9.4*b,i=5,tom=None)
    if not uz: s.qoy(rav,x,z+1.3*b,b=b)
# 15 Xitoy: to'rtga bo'lingan: 16 sopol tom, 17 kulrang g'isht, 18 qizil ustun va panjara, 19 qizil devor
_r=r; r=np.random.default_rng(6); y4=np.zeros((512,512,3)); n4=np.zeros((512,512,3),'u1')
def chorak(i,c,m): a,b=(i//2)*256,(i%2)*256; y4[a:a+256,b:b+256]=np.asarray(Image.fromarray(np.uint8(c.clip(0,255))).resize((256,256),Image.LANCZOS)); n4[a:a+256,b:b+256]=np.asarray(Image.fromarray(m).resize((256,256),Image.LANCZOS))
to=np.abs(np.sin(X/512*np.pi*16)); qa=np.exp(-((Y%43)/4.)**2); chorak(0,np.array([84,94,92])*(.55+.6*to-.3*qa+.06*fbm(4,1.))[...,None],nor(gf(to*3.-qa,1.),1.))
chorak(1,np.array([128,126,120])*(1+.16*(idd-.5)+.06*fbm(20,.7)+.06*fbm(2,1.4)-.3*ch0)[...,None],nor(gf(-ch0*1.4+fbm(30,.7)*.25,.7),.7))
us=(np.abs(X%128-64)>50); pa=(np.minimum(X%16,16-X%16)<2)|(np.minimum(Y%16,16-Y%16)<2); de=(Y>150)&(Y<400); ko=Y<60
c=np.where(us[...,None],[142,34,24],np.where(de[...,None],np.where(pa[...,None],[104,40,26],[58,42,32]),[116,34,24])); c=np.where((ko&~us)[...,None],np.where((X//32+Y//30)[...,None]%2==0,[40,96,92],[44,70,120]),c); chorak(2,c*(1+.05*fbm(6,.9))[...,None],nor(gf(us*1.5+(pa&de)*.6,1.2),1.))
chorak(3,np.array([138,46,34])*(1+.07*fbm(2,1.4)+.05*fbm(24,.7))[...,None],nor(fbm(24,.8)*.3,.5)); quy(15,y4,Image.fromarray(n4)); r=_r
def tomx(s,x,z,w,d,h,y,uz,a=0.,ov=1.5): # egma sopol tom: burchaklari yuqoriga qayrilgan
    c,q=np.cos(a),np.sin(a); hw,hd=w/2+ov,d/2+ov; rx=max(hw-hd,.12*w); T=(0,.18,.45,1.) if not uz else (0,.4,1.); k=6 if not uz else 2
    def f(t,j,u):
        A,B=hw+(rx-hw)*t,hd*(1-t)+.12*t; X_,Z_=[(u*A,B),(A,-u*B),(-u*A,-B),(-A,u*B)][j]; return (x+c*X_+q*Z_,y+h*(.35*t+.65*t**2)+(.09*w**.5+.35)*abs(u)**3*(1-t)**2,z-q*X_+c*Z_)
    u=np.linspace(-1,1,k+1); s.p([[f(t0,j,u[i]),f(t0,j,u[i+1]),f(t1,j,u[i+1]),f(t1,j,u[i])] for j in range(4) for t0,t1 in zip(T,T[1:]) for i in range(k)],16,5.)
    s.p([[f(0,0,1),f(0,0,-1),f(0,2,1),f(0,2,-1)]],18,9.)
    if not uz: s.quti(x,z,2*rx+.5,.45,.55,y+h-.12,a,16,16); [s.quti(x+c*rx*e,z-q*rx*e,.5,.5,1.15,y+h-.12,a,16,16) for e in(-1,1)]
def saroy(s,x,z,w,d,h,qav,uz,a=0.,y=0.,i=18): # qavat-qavat bino
    for k in range(qav):
        s.quti(x,z,w,d,h,y,a,i,None,h); y+=h; b=k==qav-1; tomx(s,x,z,w,d,min(w,d)*(.42 if b else .16),y-.15,uz,a); y+=0 if b else min(w,d)*.10; w*=.82; d*=.82
def xitoy(uz): # to'rtburchak g'isht devor, darvoza minorasi, saroy, pagoda, hovlilar
    s=Q(); R=60.; m=devor(s,R,4,8.5,uz,0.,4.); s.L=[(v,N,np.c_[(3+.5+(u[:,0]*4%1)*.5)/4,(3+(u[:,1]*4%1)*.5)/4],f) if u[:,1].max()<=.25 and u[:,0].max()<=.25 else (v,N,u,f) for v,N,u,f in s.L]; x,z=m; Rz=z
    for q in(-1,1): s.quti(q*8.2,z,7.6,9.,9.6,i=17,tom=17,kes=.08)
    s.quti(0,z,9.,8.6,3.2,6.4,i=17,tom=17); s.quti(0,z-1.2,8.8,.4,6.6,i=5,tom=None); saroy(s,0,z,19.,6.6,4.2,2,uz,0.,9.6)
    for a_,b_ in((-1,-1),(1,-1),(-1,1),(1,1)): saroy(s,a_*Rz,b_*Rz,6.4,6.4,3.4,2,uz,0.,10.6)
    for k in range(3): s.quti(0,-17,30-3*k,19-2.4*k,.9,.9*k,0.,17,17)
    saroy(s,0,-17,22,12,5.4,2,uz,0.,2.7)
    for q in(-1,1): saroy(s,q*17,2,6,15,3.6,1,uz)
    y=0.; rr=4.6 # pagoda
    for k in range(7): s.dum(-27,-27,[(rr,y),(rr*.97,y+2.9)],18,8,3.); s.dum(-27,-27,[(rr*1.42,y+2.75),(rr*1.12,y+3.1),(rr*.9,y+3.7)],16,8,3.); s.dum(-27,-27,[(rr*.9,y+2.9),(rr*1.42,y+2.75)],18,8,3.); y+=3.55; rr*=.9
    s.dum(-27,-27,[(rr,y),(rr*.5,y+1.6),(.28,y+2.2),(.24,y+5.),(.01,y+5.6)],16,8)
    for gx in np.arange(-34,35,9.5):
        for gz in np.arange(-34,33,8.5):
            if abs(gx)<6 and gz>-5 or (abs(gx)<23 and -31<gz<14) or np.hypot(gx+27,gz+27)<10 or r.random()<.12: continue
            w,d,h=r.uniform(6,7.6),r.uniform(4.6,5.6),r.uniform(2.7,3.4); saroy(s,gx,gz,w,d,h,2 if r.random()<.14 else 1,uz,(0 if r.random()<.7 else np.pi/2),0.,r.choice([17,18,19],p=[.45,.35,.2]))
    for q in(-1,1): # darvoza oldi: rasta va ustunli ravoq
        s.quti(q*5.4,z+15,.6,.6,6.6,i=19,tom=19); s.quti(q*5.4,z+15,1.3,1.6,.8,i=17,tom=17); [saroy(s,q*(15+r.uniform(0,2)),z+8.5+7*k,6,4.6,2.9,1,uz,-q*np.pi/2,0.,18) for k in range(2)]
    s.quti(0,z+15,12.4,.45,.8,5.,i=18,tom=18); tomx(s,0,z+15,11.5,.8,1.5,6.5,uz,0.,.8); return s
def shahar(tur,uz):
    if tur=='xitoy':
        global r; r=np.random.default_rng(15); return xitoy(uz)
    r=np.random.default_rng({'shahar':11,'qala':12,'xaroba':13,'orda':14}[tur]); s=Q()
    if tur=='orda':
        for i in range(26):
            q=i*2.399; R=9+5.6*np.sqrt(i)*1.25; x,z=np.sin(q)*R,np.cos(q)*R
            otov(s,x,z,r.uniform(.85,1.2),r.random()*6,16 if not uz else 7)
        otov(s,0,0,1.9,0,24 if not uz else 9); return s
    R,k,h=(50.,16,8.5) if tur!='qala' else (33.,11,7.8); m=devor(s,R,k,h,uz,1. if tur=='xaroba' else 0.)
    if tur!='xaroba': darvoza(s,m,uz,tur=='shahar')
    # ichkaridagi uylar: ko'chalar bo'ylab halqa-halqa
    N=0
    for R1 in np.arange(R-9,8,-9.5):
        c=int(2*np.pi*R1/11)
        for i in range(c):
            q=i/c*2*np.pi+r.uniform(-.06,.06); x,z=np.sin(q)*R1,np.cos(q)*R1
            if abs(x)<4 and z>0 or (tur=='shahar' and np.hypot(x+13,z+16)<17): continue
            if tur=='xaroba' and r.random()<.5: continue
            w,d,hh=r.uniform(5,8),r.uniform(5,7.5),r.choice([3.2,3.6,4.4,6.2]); a=q+r.uniform(-.12,.12); N+=1
            if tur=='xaroba': s.quti(x,z,w,d,hh*r.uniform(.25,.8),a=a,i=0,tom=None); continue
            s.quti(x,z,w,d,hh,a=a,i=r.choice([0,0,1]),tom=None); s.quti(x,z,w-.5,d-.5,.01,hh-.45,a=a,i=3,tom=3)
            if not uz and r.random()<.3: s.quti(x+r.uniform(-1,1),z+r.uniform(-1,1),w*.5,d*.5,2.4,hh-.45,a=a,i=0,tom=3)
            if not uz and r.random()<.22: s.qoy(gum,x,z,a,.36,hh-.5)
    if tur=='shahar': # jome masjid: peshtoq, firuza gumbaz, minora
        x,z=-13,-16; s.quti(x,z,20,16,7,i=1,tom=3); s.quti(x,z+8.6,10,3,12.5,i=1,tom=3); s.quti(x,z+10.15,9.4,.2,2.,10.2,i=2,tom=2); s.quti(x,z+10.15,5.4,.24,8.2,.2,i=5,tom=None)
        for q in(-1,1): s.quti(x+q*3.75,z+10.15,1.3,.2,9.4,.6,i=2,tom=2)
        s.dum(x,z-1,[(5.2,7),(5.2,10.5),(5.5,10.6)],2,20 if not uz else 9); s.dum(x,z-1,[(5.5,10.6),(5.75,12.2),(5.3,14.2),(3.9,16.4),(2.,17.9),(.35,18.7),(.12,19.8),(.01,20.6)],4,24 if not uz else 9)
        s.dum(x+14,z+7,[(2.1,0),(1.6,12),(1.3,21),(1.9,21.6),(1.9,22.2),(1.15,22.3),(1.05,24.6),(1.5,24.8),(.01,27)],1,14 if not uz else 6); s.dum(x+14,z+7,[(1.52,15.),(1.44,16.6)],2,14)
    elif tur=='qala': s.quti(-8,-9,13,11,9,i=0,tom=3); s.quti(-8,-9,9,8,4,9,i=0,tom=3); s.qoy(gum,8,-6,.4,.85)
    if tur!='xaroba' and not uz: # darvoza oldidagi haqiqiy uylar
        for i in range(9 if tur=='shahar' else 5):
            q=(-1 if i%2 else 1)*(.32+.17*(i//2)); R1=R+13+(i%3)*2; s.qoy(uy[i%3],np.sin(q)*R1,np.cos(q)*R1,-q+r.uniform(-.3,.3)+np.pi*(i%2))
    return s
for t in('xitoy','shahar','qala','xaroba','orda'):
    for uz in(0,1): shahar(t,uz).yoz(t+('_uzoq' if uz else ''))
A.save('rasm/qala.jpg',quality=90); B.save('rasm/qala_n.jpg',quality=90)
# ---- daraxtlar: atlas 2048x1024: barg 512x1024, tana 512, buta 512, uzoqdagi suratlar 3x512
T=Image.new('RGBA',(2048,1024)); D={}
for j,k in enumerate(('dar1','dar2','buta')):
    P=[]
    for v,N,u,f,m in yukla(k):
        im=m.baseColorTexture.convert('RGBA'); barg='Leaf' in m.name; x,y,w,h=(0,0,512,1024) if barg else (512,512,512,512) if k=='buta' else (512,0,512,512); T.paste(im.resize((w,h),Image.LANCZOS),(x,y))
        u=np.c_[u[:,0],1-u[:,1]]; u=u-np.floor(u.mean(0)) if u.max()>1.02 or u.min()<-.02 else u; u=(u%1. if not barg and k!='buta' else u).clip(.003,.997); P.append((np.asarray(v,float),np.asarray(N,float),np.c_[(x+u[:,0]*w)/2048,(y+u[:,1]*h)/1024],np.asarray(f)))
    d=meyor(birlash(P),1.); D[j]=d
a=np.asarray(T,float)/255
for j,(v,N,u,f) in D.items(): # uzoq uchun yon ko'rinishi suratga tushiriladi
    P=v[f]; ar=np.linalg.norm(np.cross(P[:,1]-P[:,0],P[:,2]-P[:,0]),axis=1); q=r.choice(len(f),6000000,p=ar/ar.sum()); b=r.random((len(q),2)); s1=np.sqrt(b[:,0]); w=np.c_[1-s1,s1*(1-b[:,1]),s1*b[:,1]]; p=(P[q]*w[...,None]).sum(1); t=(u[f][q]*w[...,None]).sum(1); en=max(np.abs(v[:,[0,2]]).max()*2,1.)
    c=a[(t[:,1]*1023).astype(int),(t[:,0]*2047).astype(int)]; k=c[:,3]>.5; p,c=p[k],c[k]; x=((p[:,0]/en+.5)*511).astype(int); y=((1-p[:,1])*511).astype(int); o=np.argsort(p[:,2]); im=np.zeros((512,512,4)); im[y[o],x[o]]=c[o]; im[...,:3]*=np.clip(.72+.28*np.interp(0,[0,1],[0,1])+.0*im[...,:1],0,1)
    X0,Y0=((1024,0),(1536,0),(1024,512))[j]; T.paste(Image.fromarray((im*255).astype('u1')),(X0,Y0)); D[j]=(v,N,u,f,en,X0,Y0)
a=np.asarray(T,float); op=a[...,3:]/255; o=a[...,:3]*op; b=np.dstack([gf(o[...,k],10) for k in range(3)])/np.maximum(gf(op[...,0],10),1e-3)[...,None]; a[...,:3]=np.where(op>.5,a[...,:3],b.clip(0,255)); Image.fromarray(a.astype('u1')).save('rasm/daraxt.png')
def dyoz(nom,v,N,u,f): N=N*(.45 if len(f)>9 else .15)+np.array([0,.6,0])+(v-[0,.55,0])*.8; N/=np.linalg.norm(N,axis=1,keepdims=True); w=np.repeat(np.clip(.55+v[:,1:2]*.55,0,1),4,1); yoz(nom,(v,N,u,f,np.zeros(len(v)),w))
for j,(v,N,u,f,en,X0,Y0) in D.items():
    dyoz(f'daraxt{j}',v,N,u,f); q=[]
    for a_ in(0,np.pi/2): c,s=np.cos(a_)*en/2,np.sin(a_)*en/2; q.append((np.array([[-c,0,-s],[c,0,s],[c,1,s],[-c,1,-s]]),np.tile([-np.sin(a_),0,np.cos(a_)],(4,1)),np.array([[X0+2,Y0+510],[X0+510,Y0+510],[X0+510,Y0+2],[X0+2,Y0+2]])/[2048,1024],np.array([[0,1,2],[0,2,3]])))
    dyoz(f'daraxt{j}_uzoq',*birlash(q))
# ---- qamal qismlari: devor bo'lagi 14 m (0 butun, 1 shikastlangan, 2 yorilgan), burj, darvoza, eshik, zina, manjaniq, narvon, shahar ichi
r=np.random.default_rng(21); HD=7.5
def yog(s,a,b,w,i=5): # ikki nuqta orasidagi yog'och
    a,b=np.array(a,float),np.array(b,float); d=(b-a)/np.linalg.norm(b-a); u=np.cross(d,[0,1,0] if abs(d[1])<.9 else [1,0,0]); u*=w/2/np.linalg.norm(u); v=np.cross(d,u); c=[u+v,v-u,-u-v,u-v]
    Pq=np.array([[a+c[k],a+c[(k+1)%4],b+c[(k+1)%4],b+c[k]] for k in range(4)]+[[b+x for x in c],[a+x for x in c]]); m=(a+b)/2; N=np.cross(Pq[:,1]-Pq[:,0],Pq[:,3]-Pq[:,0]); t=(N*(Pq.mean(1)-m)).sum(1)<0; Pq[t]=Pq[t][:,::-1]; s.p(Pq,i,3.)
def bolak(hol):
    s=Q(); x=np.linspace(-7,7,15); h=np.full(15,HD)
    if hol==1: h[3:12]-=[.5,1.3,.9,2.1,1.5,2.4,1.1,.6,.3]
    if hol==2: h[2:13]=[6.4,4.2,1.9,.7,.2,.1,.2,.5,1.6,3.9,5.8]
    W=lambda y,q:(2.3-.6*y/HD)*q
    for k in range(14):
        x0,x1,h0,h1=x[k],x[k+1],h[k],h[k+1]; ny=3
        for e in range(ny):
            a,b=e/ny,(e+1)/ny
            s.p([[(x0,h0*a,W(h0*a,1)),(x1,h1*a,W(h1*a,1)),(x1,h1*b,W(h1*b,1)),(x0,h0*b,W(h0*b,1))],[(x1,h1*a,W(h1*a,-1)),(x0,h0*a,W(h0*a,-1)),(x0,h0*b,W(h0*b,-1)),(x1,h1*b,W(h1*b,-1))]],0,6.)
        s.p([[(x0,h0,W(h0,1)),(x1,h1,W(h1,1)),(x1,h1,W(h1,-1)),(x0,h0,W(h0,-1))]],3 if h0==h1==HD else 0,4.)
        if h0==h1==HD: s.quti((x0+x1)/2,1.45,1. if k%2 else .98,.5,.7 if k%2 else 1.55,HD,i=0)
    if hol==2: # uyum: devor bo'laklari ikki tomonga to'kilgan
        for k in range(46):
            g=abs(r.normal())*2.6; b=r.uniform(.35,1.25)*(1.25-min(g,5)*.12); s.quti(r.normal()*2.9,(1 if r.random()<.55 else -1)*(1.2+g),b*1.4,b,b*.75,max(0,.75-g*.2)-.25,r.random()*6,0,0,6.,.15)
    s.quti(0,0,14,4.7,1.2,-1.2,i=0,tom=None); return s
for k in range(3): bolak(k).yoz(f'qamal_devor{k}')
s=Q(); s.dum(0,1.6,[(3.7,-1.),(3.15,HD*.6),(2.9,HD)],0,16); s.dum(0,1.6,[(2.9,HD),(.01,HD+.01)],3,16)
for a in np.linspace(-1.45,1.45,8): s.quti(np.sin(a)*2.65,1.6+np.cos(a)*2.65,.92,.5,1.5,HD,a,0)
s.yoz('qamal_burj')
s=Q(); darvoza(s,(0,0),0,False); s.L=s.L[:-2] # taxta eshik alohida modelda, tor ravoq otliqqa xalaqit beradi
s.yoz('qamal_darvoza')
s=Q(); s.quti(1.62,0,3.24,.28,7.7,i=5,tom=5,m=3.) # o'qi x=0 da
for y in(1.2,3.8,6.4): s.quti(1.62,.17,3.1,.1,.34,y,i=5,tom=5)
s.yoz('qamal_eshik')
s=Q()
for k in range(20): s.quti(.25+k*.5,0,.5,1.9,HD*(1-k/20),i=0,tom=3)
s.yoz('qamal_zina')
s=Q() # manjaniq: rom
for q in(-1,1):
    yog(s,(q*1.5,.25,-3.2),(q*1.5,.25,3.6),.42); yog(s,(q*1.5,.3,-2.4),(q*1.2,5.2,0),.34); yog(s,(q*1.5,.3,2.4),(q*1.2,5.2,0),.34); yog(s,(q*1.35,2.5,-1.3),(q*1.35,2.5,1.3),.24); yog(s,(q*2.6,.2,0),(q*1.25,4.4,0),.22)
for z in(-3.,0,3.2): yog(s,(-2.7 if z==0 else -1.7,.2,z),(2.7 if z==0 else 1.7,.2,z),.36)
yog(s,(-1.6,5.2,0),(1.6,5.2,0),.3); s.yoz('qamal_manjaniq')
s=Q(); yog(s,(0,0,-1.9),(0,0,3.),.36); yog(s,(0,0,3.),(0,0,7.),.24); s.quti(0,-1.9,1.9,1.5,1.6,-2.,i=5,tom=0,m=3.) # yelka: yuk -z da, palaxmon +z da
for q in(-1,1): yog(s,(q*.7,-.5,-1.9),(0,.1,-1.9),.14)
s.yoz('qamal_yelka')
s=Q()
for q in(-1,1): yog(s,(q*.32,0,0),(q*.32,8.6,0),.11)
for y in np.arange(.4,8.5,.42): yog(s,(-.36,y,0),(.36,y,0),.07)
s.yoz('qamal_narvon')
for uz in(0,1): # shahar ichi: maydon va ko'cha ochiq, uylar atrofida
    r=np.random.default_rng(31); s=Q(); f=min
    for x in np.arange(-124,125,10.5):
        for z in np.arange(-66,-139,-10.):
            if abs(x)<50 and z>-104: continue
            if abs(x)<5: continue
            if abs(x+30)<18 and -140<z<-104: continue
            w,d,hh=r.uniform(6.5,9.5),r.uniform(6,8.5),r.choice([3.4,3.8,4.6,6.4]); a=r.uniform(-.1,.1); X,Z=x+r.uniform(-1,1),z+r.uniform(-1,1)
            s.quti(X,Z,w,d,hh,a=a,i=r.choice([0,0,1]),tom=None); s.quti(X,Z,w-.5,d-.5,.01,hh-.45,a=a,i=3,tom=3)
            if not uz:
                s.quti(X+np.sin(a)*(d/2+.02),Z+np.cos(a)*(d/2+.02),1.2,.12,2.1,a=a,i=5,tom=None)
                if r.random()<.3: s.quti(X+r.uniform(-1,1),Z+r.uniform(-1,1),w*.5,d*.5,2.4,hh-.45,a=a,i=0,tom=3)
                if r.random()<.2: s.qoy(gum,X,Z,a,.36,hh-.5)
    x,z=-30,-122; s.quti(x,z,24,16,8,i=1,tom=3); s.quti(x,z+8.6,11,3,14,i=1,tom=3); s.quti(x,z+10.15,10.4,.2,2.2,11.4,i=2,tom=2); s.quti(x,z+10.15,5.6,.24,8.6,.2,i=5,tom=None)
    for q in(-1,1): s.quti(x+q*4.1,z+10.15,1.4,.2,10.6,.6,i=2,tom=2)
    k=24 if not uz else 9; s.dum(x,z-1,[(5.6,8),(5.6,11.6),(5.9,11.7)],2,k); s.dum(x,z-1,[(5.9,11.7),(6.2,13.4),(5.7,15.6),(4.2,18.),(2.2,19.6),(.4,20.5),(.12,21.7),(.01,22.5)],4,k)
    s.dum(x+17,z+7,[(2.2,0),(1.7,13),(1.4,23),(2.,23.6),(2.,24.2),(1.2,24.3),(1.1,26.8),(1.6,27.),(.01,29.4)],1,14 if not uz else 6)
    if not uz:
        for i in range(8): q=1 if i%2 else -1; s.qoy(uy[i%3],q*(54+r.uniform(0,3)),-62-10*(i//2),-q*np.pi/2+r.uniform(-.1,.1))
    s.yoz('qamal_shahar'+('_uzoq' if uz else ''))
