"""Girih, islimiy va to'quv naqshlari (asbob/qatlam.py va asbob/saroy.py uchun). Hammasi davriy: chetlari ulanadi.
girih(t,bur): 4.8.8 to'rida Xankin usuli - har qirra o'rtasidan `bur` gradusda chiqqan chiziqlar yulduz hosil qiladi."""
import numpy as np, cv2
from scipy.ndimage import label,distance_transform_edt as edt,gaussian_filter as gf0
gf=lambda a,s:gf0(np.asarray(a,float),s,mode='wrap')
def _yulduz(mrk,k,ap,bosh,bur):
    a=bosh+np.arange(k)*2*np.pi/k; m=np.array(mrk)+ap*np.c_[np.cos(a),np.sin(a)]; L=[]; b=np.radians(bur)
    for i in range(k):
        j=(i+1)%k; yo=lambda q,sg:np.array([np.cos(a[q]+np.pi/2*sg+(np.pi/2-0)*0),np.sin(a[q]+np.pi/2*sg)]); ich=lambda q:-np.array([np.cos(a[q]),np.sin(a[q])])
        d1=yo(i,1)*np.cos(b)+ich(i)*np.sin(b); d2=yo(j,-1)*np.cos(b)+ich(j)*np.sin(b); s=np.linalg.solve(np.c_[d1,-d2],m[j]-m[i])[0]; p=m[i]+d1*s; L+=[(m[i],p),(p,m[j])]
    return L
def girih(t,bur=67.5,ch=.020,n=1024): # -> e (tasmagacha masofa, tasma ichida manfiy), sinf (0 katta yulduz, 1 oraliq, 2 kichik yulduz), d (katak chetidan masofa); bir davr t px
    S=2; T=t*S; L=_yulduz((0,0),8,.5,0,bur)+_yulduz((.5,.5),4,.2071,np.pi/4,bur); im=np.zeros((3*T,3*T),'u1')
    for x in range(-1,4):
        for y in range(-1,4):
            for p,q in L: cv2.line(im,*[tuple(int(v) for v in np.round((np.array([x,y])+w)*T*16)) for w in(p,q)],255,1,cv2.LINE_AA,4)
    d=edt(im<100)/T-ch; o=slice(T,2*T); lab,k=label(d>0); ar=np.bincount(lab.ravel()); sf=np.zeros(k+1,int)
    c0=lab[T+2,T+2]; c2=lab[T+T//2,T+T//2]; A0,A2=ar[c0],ar[c2]; ic=np.unique(lab[o,o]); sf[:]=1
    for i in range(1,k+1): sf[i]=0 if abs(ar[i]-A0)<.06*A0 else 2 if abs(ar[i]-A2)<.06*A2 else 1
    kic=lambda a:cv2.resize(a[o,o].astype('f4'),(t,t),interpolation=cv2.INTER_AREA); e=kic(d); s=sf[lab][o,o][S//2::S,S//2::S]; r=n//t
    return np.tile(e,(r,r)),np.tile(s,(r,r))
def burama(t,n=1024,k=3): # islimiy: spiral novda va barglar, balandlik 0..1
    S=2; T=t*S; im=np.zeros((T,T),'u1')
    def chiz(P,w):
        for dx in(-T,0,T):
            for dy in(-T,0,T): cv2.polylines(im,[np.round((P+[dx,dy])*16).astype(int)],False,255,w,cv2.LINE_AA,4)
    def barg(p,a,l):
        c,s=np.cos(a),np.sin(a); th=np.linspace(0,1,12); w=np.sin(np.pi*th**.7)*.34; B=np.r_[np.c_[th,w],np.c_[th,-w*.6][::-1]]*l; B=B@np.array([[c,s],[-s,c]])+p
        for dx in(-T,0,T):
            for dy in(-T,0,T): cv2.fillPoly(im,[np.round((B+[dx,dy])*16).astype(int)],255,cv2.LINE_AA,4)
    for i in range(k):
        for j in range(k):
            sg=1 if (i+j)%2 else -1; c=np.array([(i+.5)/k,(j+.5)/k])*T; R=T/k*.53; th=np.linspace(0,2.35*np.pi,60); r=R*(1-th/th[-1]*.80); f=th*sg+(i*1.3+j*2.1); P=c+np.c_[r*np.cos(f),r*np.sin(f)]; chiz(P,max(2,T//260))
            for q in range(6,58,7): barg(P[q],f[q]+sg*(np.pi/2+(.9 if q%2 else -.9)),R*.34*(1-q/90))
            for q in range(5): barg(c,q*2*np.pi/5+i,R*.24)
    e=cv2.resize(im,(t,t),interpolation=cv2.INTER_AREA)/255.; return np.tile(e,(n//t,n//t))
def gul(X,Y,t,k,r1,r2): # k bargli gul: ichida musbat
    u,v=((X+t/2)%t)/t-.5,((Y+t/2)%t)/t-.5; R=np.hypot(u,v); A=np.arctan2(v,u); return r1+r2*np.abs(np.cos(k*A/2))**.7-R
def turkman(k=128): # gilam guli, k x k tugun: 0 zamin 1 to'q ko'k 2 oq 3 olov 4 yashil-ko'k 5 tilla
    y,x=np.mgrid[:k,:k]+.5; u,v=np.abs(x/k-.5),np.abs(y/k-.5); g=np.zeros((k,k),int); o=lambda a,b:np.maximum(np.maximum(u/a,v/b),(u/a+v/b)*.72)
    f=o(.42,.34); g[f<1]=1; g[f<.93]=2; g[f<.89]=np.where((u<.0)|((x<k/2)^(y<k/2)),3,0)[f<.89]; g[(f<.89)&(np.minimum(u,v)<.010)]=1
    for a,b in((.16,.22),(.27,.10),(.27,.22),(.09,.27)):
        q=np.abs(u-a)+np.abs(v-b); g[(q<.040)&(f<.89)]=2; g[(q<.022)&(f<.89)]=4
    h=o(.15,.12); g[h<1]=2; g[h<.88]=1; g[h<.66]=5; g[h<.40]=3; g[h<.18]=2
    il=(np.abs(f-1.07)<.035)&((np.floor((x+y)/3).astype(int)%2)==0); g[il]=1 # ilmoqli cheti
    u2,v2=.5-u,.5-v; c=u2+v2; g[c<.17]=1; g[c<.15]=2; g[c<.13]=3; g[(c<.13)&(np.minimum(u2,v2)<.016)]=1; g[c<.055]=5; g[c<.03]=1; z=(c>.17)&(c<.215)&(np.minimum(u2,v2)<.03); g[z]=2
    return g
if __name__=='__main__': # sinov: naqshlar chetida ulanadi
    for a in(girih(512)[0],burama(512)): assert np.abs(a[:,0]-a[:,-1]).mean()<=3*np.abs(np.diff(a,axis=1)).mean()+1e-3 and np.abs(a[0]-a[-1]).mean()<=3*np.abs(np.diff(a,axis=0)).mean()+1e-3
    print('naqsh ulanadi', np.bincount(girih(512)[1].ravel()))
