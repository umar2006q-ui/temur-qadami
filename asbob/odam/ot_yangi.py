"""Ot modelini boyitadi: to'liq va egilgan dum, uzun yol, yo'g'onroq oyoq va bo'yin. Kirish: 0.48 dagi model/odam/ot.res (git show 3be31d6:model/odam/ot.res).
ot_ol.gd ol -> python3 asbob/odam/ot_yangi.py <papka> -> ot_ol.gd yoz"""
import sys,numpy as np
from scipy.spatial import cKDTree
D=sys.argv[1]+'/'; W=dict(p=('f4',3),n=('f4',3),t=('f4',4),u=('f4',2),c0=('u1',4),c1=('u1',4),i=('i4',3))
nz=lambda v:v/(np.linalg.norm(v,axis=-1,keepdims=True)+1e-9); ss=lambda a,b,x:(lambda t:t*t*(3-2*t))(np.clip((x-a)/(b-a),0,1))
DS=np.linspace(0,1,7); DY=[1.42,1.385,1.27,1.07,.80,.50,.20]; DZ=[.85,.935,1.02,1.08,1.10,1.08,1.05]; DR=[.026,.038,.064,.092,.098,.080,.030]
def dum_c(s): return np.c_[0*s,np.interp(s,DS,DY),np.interp(s,DS,DZ)],np.interp(s,DS,DR)
def silliq(X,k=2): # siniq chiziqni yumshatadi, uchlari joyida
    for _ in range(k): X=np.r_[X[:1],(X[:-2]+2*X[1:-1]+X[2:])/4,X[-1:]]
    return X
def dum_v(y): s=ss(1.30,.95,y); w=np.zeros((len(y),4)); w[:,1]=np.round(255*s); w[:,0]=255-w[:,1]; return np.tile([3,4,0,0],(len(y),1)),w
def tasma(X,yon,en,nm,r): # bitta tutam: uchi ingichka tasma
    k=len(X); z=en*np.sin(np.pi*np.clip(np.linspace(.18,1,k),0,1))**.6; z[-1]=0; u=r.uniform(.62,.97); v=np.linspace(.95,.45,k); eu=en*1.1
    p=np.stack([X-yon*z[:,None]/2,X+yon*z[:,None]/2],1).reshape(-1,3); q=np.repeat(nm,2,0)+np.stack([-yon,yon],1).reshape(-1,3)*.35
    uv=np.stack([np.c_[np.full(k,u-eu/2),v],np.c_[np.full(k,u+eu/2),v]],1).reshape(-1,2); t=np.c_[np.repeat(yon,2,0),np.ones(2*k)]
    f=np.concatenate([[[2*a,2*a+1,2*a+3],[2*a,2*a+3,2*a+2]] for a in range(k-1)])[:-1] if k>1 else []
    return p,nz(q),t,uv,f
for L in range(4):
    A={k:np.fromfile(f'{D}{L}_{k}.bin',t).reshape(-1,w) for k,(t,w) in W.items()}; p,u,b,w=A['p'].astype(float),A['u'],A['c0'],A['c1']; r=np.random.default_rng(4)
    anjom=u[:,1]<.406; soch=(u[:,0]>.594)&~anjom; dum=soch&np.isin(b[:,0],(3,4)); tana=~anjom&~soch
    # oyoqlar: o'z o'qi atrofida yo'g'onlashadi
    oy=tana&(p[:,1]<1.05)&(b[:,0]>=5)&(b[:,0]<=18)
    for s in(1,-1):
        for lo,hi in((5,10),(11,18)):
            m=oy&(p[:,0]*s>0)&(b[:,0]>=lo)&(b[:,0]<=hi)
            if m.sum()<4: continue
            q=p[m]; ys=np.linspace(0,1.05,15); c=np.array([[(q[abs(q[:,1]-y)<.07][:,e].min()+q[abs(q[:,1]-y)<.07][:,e].max())/2 if (abs(q[:,1]-y)<.07).any() else np.nan for e in(0,2)] for y in ys])
            ok=~np.isnan(c[:,0]); cx,cz=[np.interp(q[:,1],ys[ok],c[ok,e]) for e in(0,1)]; k=np.interp(q[:,1],[0,.08,.16,.3,.45,.65,.85,1.05],[.13,.12,.10,.10,.10,.15,.10,0]); p[m,0]+=(q[:,0]-cx)*k; p[m,2]+=(q[:,2]-cz)*k
    # ko'krak, sag'ri va bo'yin to'laroq (anjomi bilan birga), chavandoz oyog'i turadigan joy o'zgarmaydi
    m=~dum; y,z=p[:,1],p[:,2]; k=.07*ss(-.22,-.40,z)*ss(.80,1.0,y)*ss(1.50,1.30,y)+.07*ss(.48,.66,z)*ss(.85,1.05,y)+.10*ss(-.16,-.34,z)*ss(1.35,1.5,y)*ss(-.64,-.50,z); p[m,0]*=1+k[m]
    i=A['i'][~dum[A['i']].any(1)]; ish=np.unique(i); yn=np.full(len(p),-1); yn[ish]=np.arange(len(ish)); i=yn[i]
    C=dict(p=[p[ish]],n=[A['n'][ish]],t=[A['t'][ish]],u=[u[ish]],c0=[b[ish]],c1=[w[ish]],i=[i]); n0=len(ish)
    def qosh(P,N,T,U,c0,c1,F):
        global n0
        for k_,x in zip(('p','n','t','u','c0','c1','i'),(P,N,T,U,c0,c1,np.asarray(F)+n0)): C[k_].append(x)
        n0+=len(P)
    if L==0:
        for j in range(330): # dum tutamlari: o'qi atrofida, ba'zisi kaltaroq
            s0=r.uniform(0,.30)*(j%3>0); s1=r.uniform(.72,1.0) if j%4 else r.uniform(.5,.75); s=np.linspace(s0,s1,8); X,R=dum_c(s); a=r.uniform(0,2*np.pi); rh=r.uniform(.35,1)**.5; f=np.linspace(0,1,8)
            tg=nz(np.gradient(X,axis=0)); yn_=np.cross(tg,[1,0,0]); o=np.cos(a)*np.array([1.,0,0])+np.sin(a)*yn_*.8; X=silliq(X+o*(R*rh)[:,None]+r.normal(0,.010,3)*f[:,None]+np.c_[.008*np.sin(f*6+a),0*f,.008*np.cos(f*5+a)])
            d=nz(np.cross(tg,o)*1.0+o*r.normal(0,.35)); q=tasma(X,d,r.uniform(.016,.026),o,r); qosh(*q[:4],*dum_v(q[0][:,1]),q[4])
    else: # uzoqroqda: dum bo'ylab naycha
        q_,k_={1:(9,7),2:(5,5),3:(4,4)}[L]; s=np.linspace(0,1,q_); X,R=dum_c(s); R=R.copy(); R[-1]=.012; g=np.arange(k_)*2*np.pi/k_; P=(X[:,None]+R[:,None,None]*np.stack([np.cos(g),0*g,.8*np.sin(g)],-1)[None]).reshape(-1,3); N=np.tile(np.stack([np.cos(g),.15+0*g,np.sin(g)],-1),(q_,1))
        U=np.stack([np.repeat(np.linspace(.95,.45,q_),k_)],-1); U=np.c_[np.tile(.63+.30*np.arange(k_)/k_,q_),U]; F=[[a*k_+c,a*k_+(c+1)%k_,(a+1)*k_+(c+1)%k_] for a in range(q_-1) for c in range(k_)]+[[a*k_+c,(a+1)*k_+(c+1)%k_,(a+1)*k_+c] for a in range(q_-1) for c in range(k_)]
        T=np.tile(np.stack([-np.sin(g),0*g,np.cos(g),0*g+1],-1),(q_,1)); qosh(P,nz(N),T,U,*dum_v(P[:,1]),F)
    if L<2: # yol: qirradan o'ng tomonga oqib tushadi, bo'yin yuzasidan chiqib turadi
        tm=np.flatnonzero(tana); tr=cKDTree(p[tm]); nt=A['n'][tm]
        ky=np.array([(-.66,2.05),(-.60,2.05),(-.50,2.015),(-.42,1.965),(-.36,1.92),(-.30,1.868),(-.24,1.80),(-.19,1.715),(-.14,1.63)])
        for j in range(230 if L==0 else 90):
            z0=r.uniform(-.60,-.16); s=1 if j%5 else -1; h=(.30+.09*np.sin((z0+.64)/.48*np.pi))*r.uniform(.72,1.1)*(1 if s>0 else .55); k=7 if L==0 else 4; X=[np.array([r.normal(0,.008),np.interp(z0,ky[:,0],ky[:,1])+.004,z0])]; d=np.array([s*.9,.35,.10]); N=[]; 
            for a in range(k-1): # og'irlik pastga tortadi, bo'yin itaradi
                x=X[-1]+nz(d)*h/(k-1); e,g=tr.query(x,4); nn=nz((nt[g]/(e[:,None]+.01)).sum(0)); o=(x-(p[tm[g]]*(1/(e+.01))[:,None]).sum(0)/(1/(e+.01)).sum())@nn; lim=.010+.018*r.random()+.012*a/k
                if o<lim: x=x+nn*(lim-o)
                X.append(x); N.append(nn); d=np.array([s*.12+r.normal(0,.05),-1.,.16+r.normal(0,.10)])
            X=silliq(np.array(X),1); N=np.array([N[0]]+N); tg=nz(np.gradient(X,axis=0)); yo=nz(np.cross(tg,N)); q=tasma(X,yo,r.uniform(.016,.027) if L==0 else .034,N,r); g=tm[tr.query(np.repeat(X,2,0))[1]]; qosh(*q[:4],b[g],w[g],q[4])
    for k_,(t,_) in W.items(): np.concatenate(C[k_]).astype(t).tofile(f'{D}{L}_{k_}.bin')
    print(L,'nuqta',n0,'uch',sum(len(x) for x in C['i']))
