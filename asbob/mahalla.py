"""Qishloq va shaharlarning atrofi: ko'chalar, hovlilar, dalalar, ariqlar, bog'lar va teraklar. python3 asbob/mahalla.py
Chiqadi: rasm/dala.png (har joylashuvga 256x256 qavat: r tuproq ko'cha va hovli, g ekin zichligi, b ekin turi*2+qator yo'nalishi) va malumot/mahalla.json
(o'lcham, hovlilar [model,x,z,burchak], daraxtlar [tur,x,z,bo'y], ko'cha nuqtalari, dalalar [x,z,tur,yarim en,yarim bo'y]). Joylashuv o'z o'qida: yo'l yoki darvoza +z tomonda"""
import json,numpy as np
from PIL import Image
from scipy.ndimage import gaussian_filter as gf
N=256; BUGDOY,BEDA,SHUDGOR,SABZAVOT,ANGIZ,BOG,SHOLI,ARIQ=range(8); TERAK=6
def joy(nom,R,ichki,uylar,kocha,tur,urug,yaylov=False,tashqi=None): # R metr yarim o'lcham, ichki(x,z): asosiy model egallagan joy
    r=np.random.default_rng(urug); m=2*R/N; zz,xx=(np.mgrid[:N,:N]+.5)*m-R; rad=np.hypot(xx,zz); q=gf(r.standard_normal((N,N)),12/m,mode='wrap'); q/=q.std()
    ich=ichki(xx,zz); H=np.zeros((N,N),bool); K=np.zeros((N,N))
    for _,x,z,a in uylar: c,s=np.cos(a),np.sin(a); u=c*(xx-x)-s*(zz-z); v=s*(xx-x)+c*(zz-z); H|=(np.abs(u)<10.5)&(np.abs(v)<10)
    for y in kocha:
        for (x0,z0),(x1,z1) in zip(y,y[1:]): d=np.array([x1-x0,z1-z0]); t=np.clip(((xx-x0)*d[0]+(zz-z0)*d[1])/(d@d),0,1); K=np.maximum(K,np.clip(3.6-np.hypot(xx-x0-d[0]*t,zz-z0-d[1]*t)+q*.5,0,1))
    band=H|ich|(K>.2); yer=np.maximum(K,gf((H|ich).astype(float),1.6/m)*.95); chet=(tashqi or R*.93)+q*R*.05; G=np.zeros((N,N)); T=np.zeros((N,N)); D=[]; dar=[]; B=[]
    bosh=lambda x,z,k=0:not band[max(0,int((z+R)/m)-k):int((z+R)/m)+k+1,max(0,int((x+R)/m)-k):int((x+R)/m)+k+1].any()
    def bol(x0,z0,x1,z1):
        w,h=x1-x0,z1-z0; L=r.uniform(26,46)*(1.35 if R>150 else 1)
        if max(w,h)>L and min(w,h)>14:
            t=r.uniform(.38,.62)
            if w>h: bol(x0,z0,x0+w*t,z1); bol(x0+w*t,z0,x1,z1)
            else: bol(x0,z0,x1,z0+h*t); bol(x0,z0+h*t,x1,z1)
        else: B.append((x0,z0,x1,z1))
    bol(-R,-R,R,R)
    for x0,z0,x1,z1 in B if not yaylov else []:
        i=(xx>x0+1.6)&(xx<x1-1.6)&(zz>z0+1.6)&(zz<z1-1.6)&(rad<chet); k=i&~band; ulush=k.sum()/max(1,i.sum()); cx,cz=(x0+x1)/2,(z0+z1)/2
        if k.sum()*m*m<120: continue
        t=BOG if ulush<.75 or r.random()<.16 else r.choice(tur); G[k]=1; yo=(x1-x0)<(z1-z0); T[(xx>x0)&(xx<x1)&(zz>z0)&(zz<z1)]=t*2+yo
        if t==BOG:
            e=r.uniform(6.2,7.4); tk=r.integers(0,2)
            for x in np.arange(x0+3.5,x1-2.5,e):
                for z in np.arange(z0+3.5,z1-2.5,e):
                    X,Z=x+r.uniform(-.5,.5),z+r.uniform(-.5,.5)
                    if bosh(X,Z,int(1.5/m)+1) and np.hypot(X,Z)<R*.9 and r.random()<.93: dar.append([int(tk),X,Z,r.uniform(3.9,5.6)])
        elif ulush>.8: D.append([cx,cz,int(t),(x1-x0)/2-2.5,(z1-z0)/2-2.5])
        for (ax,az),(bx,bz) in (((x0,z0),(x1,z0)),((x0,z0),(x0,z1))): # dala chetida ariq, ba'zisida terak qatori
            a_=r.random()
            if a_>.6 or tur is RTUR: continue # shimolda sug'orish arig'i yo'q
            L=np.hypot(bx-ax,bz-az); s=(np.abs((zz-z0) if az==bz else (xx-x0))<max(.55,m*.55))&(xx>=x0)&(xx<=x1)&(zz>=z0)&(zz<=z1)&(rad<chet)&~band; G[s]=1; T[s]=ARIQ*2
            if a_<.34:
                for u in np.arange(2,L-1,r.uniform(3.6,5.)):
                    X,Z=ax+(bx-ax)/L*u+(1.5 if az!=bz else 0),az+(bz-az)/L*u+(1.5 if az==bz else 0)
                    if bosh(X,Z,int(1.5/m)+1) and np.hypot(X,Z)<R*.9: dar.append([TERAK,X,Z,r.uniform(8.5,12.5)])
    for _,x,z,a in uylar: # hovli orqasidagi va darvoza yonidagi daraxtlar
        for u,v,p in((r.uniform(-6,6),-10.6,.6),(10.4*r.choice([-1,1]),r.uniform(-5,5),.5),(-6.5,10.4,.35)):
            X,Z=x+np.cos(a)*u+np.sin(a)*v,z-np.sin(a)*u+np.cos(a)*v
            if r.random()<(p if not yaylov else p*.12) and all(abs(np.cos(b)*(X-c)-np.sin(b)*(Z-d))>9.6 or abs(np.sin(b)*(X-c)+np.cos(b)*(Z-d))>8.7 for _,c,d,b in uylar) and K[int((Z+R)/m)%N,int((X+R)/m)%N]<.3 and not ich[int((Z+R)/m)%N,int((X+R)/m)%N]: dar.append([int(r.choice([0,1,TERAK])),X,Z,r.uniform(5,8.5)])
    n=gf(G*(1-band),.5); im=np.dstack([np.clip(yer*(1-.0*n),0,1)*255,n*255,(T+.5)*16]); im[...,0:2]*=np.clip((R*.985-rad)/4,0,1)[...,None]
    o=lambda l:[[round(float(v),2) if isinstance(v,(float,np.floating)) else v for v in q] for q in l]
    print(nom,'uy',len(uylar),'daraxt',len(dar),'dala',len(D)); return im.clip(0,255).astype('u1'),dict(R=R,uy=o(uylar),dar=o(dar),kocha=[o(k) for k in kocha],dala=o(D))
def togri(ax,az): return lambda x,z:(np.abs(x)<ax)&(np.abs(z)<az)
def doira(q): return lambda x,z:np.hypot(x,z)<q
def qator(r,modul,boshi,n,amp,ik=1): # ko'cha bo'ylab ikki yoqda hovlilar
    U=[]; f=lambda x:amp*np.sin(x/34.)
    for y in(-1,1):
        for i in range(n):
            for e in(-1,1):
                if r.random()<.12: continue
                x=y*(boshi+10+i*19.6+r.uniform(-.4,.4)); a=np.arctan(-amp/34.*np.cos(x/34.)); U.append([modul(),x,f(x)+e*(13.2+r.uniform(0,.8)),a+(np.pi if e>0 else 0.)])
    k=boshi+n*19.6+16; return U,[[[x,f(x)] for x in np.linspace(-k,k,25)]]
O=[]; J={}
def qosh(nom,*a,**k): im,j=joy(nom,*a,**k); j['q']=len(O); O.append(im); J[nom]=j
TUR=[BUGDOY]*4+[BEDA]*2+[SHUDGOR]*2+[SABZAVOT]*3+[ANGIZ]*2; RTUR=[BUGDOY]*5+[ANGIZ]*3+[SHUDGOR]*3+[SABZAVOT]+[BEDA]*2; XTUR=[SHOLI]*6+[SABZAVOT]*2+[BUGDOY]*2+[BEDA]
for i,(b,n,amp,ich) in enumerate(((33,3,2.5,togri(33,16)),(26,3,5.,doira(27)),(33,2,-4.,togri(33,29)))):
    r=np.random.default_rng(20+i); U,Kc=qator(r,lambda:f'hovli{r.choice(4,p=[.32,.28,.25,.15])}',b,n,amp)
    if i: # ikkinchi, orqa ko'cha
        for x in(-29.,-9.5,10.,29.5): U.append([f'hovli{r.integers(0,3)}',x,-(44 if i==1 else 46),0.]) if i==2 or abs(x)>5 else 0
        Kc.append([[-52.,-34. if i==1 else -36.],[0.,-33. if i==1 else -35.],[52.,-34. if i==1 else -36.]]); Kc.append([[52.,-34.],[60.,0.]])
    Kc.append([[0.,0.],[2.,40.],[0.,92.]]); qosh(f'qishloq{i}',128.,ich,U,Kc,TUR,30+i)
for i in(0,1):
    r=np.random.default_rng(40+i); U=[]
    for k in range(9): a=k*2*np.pi/9+r.uniform(-.12,.12); q=r.uniform(44,72); U.append([f'hovli{6+k%2}',np.sin(a)*q,np.cos(a)*q,a+np.pi+r.uniform(-.4,.4)])
    U=[u for u in U if not(abs(u[1])<14 and u[2]>0) and abs(u[2]-14)>14]
    qosh(f'ovul{i}',128.,doira(20) if i==0 else togri(31,14),U,[[[0.,0.],[-3.,40.],[0.,92.]],[[-60.,20.],[0.,14.],[62.,10.]]],TUR,50+i,yaylov=True)
for i in(0,1):
    r=np.random.default_rng(60+i); U,Kc=qator(r,lambda:f'hovli{r.integers(4,6)}',36 if i==0 else 32,3,1.5); Kc.append([[0.,0.],[0.,92.]]); qosh(f'xqishloq{i}',128.,togri(36,16) if i==0 else togri(32,25),U,Kc,XTUR,70+i)
def shahar(nom,ds,ichki,modul,aylana,ulush,R,urug,**k): # devor atrofida halqa ko'chalar: aylana [(radius, qaragani)]
    r=np.random.default_rng(urug); U=[]; Kc=[]
    for q in(ds+13,*[a for a,_ in aylana if _==0]): Kc.append([[np.sin(t)*q,np.cos(t)*q] for t in np.linspace(0,2*np.pi,49)])
    nur=[t+(0 if i==0 else r.uniform(-.15,.15)) for i,t in enumerate(np.linspace(0,2*np.pi,8)[:-1])]; tash=max(a for a,_ in aylana)+14
    for t in nur: Kc.append([[np.sin(t)*q,np.cos(t)*q] for q in(ds+6 if t else ds-4,R*.94)])
    for q,y in aylana:
        if y==0: continue
        n=int(2*np.pi*q/20.4)
        for i in range(n):
            t=(i+.5)*2*np.pi/n
            if any(abs((t-u+np.pi)%(2*np.pi)-np.pi)*q<(14.5 if u else 19) for u in nur) or r.random()>ulush*(1 if q<150 else .8): continue
            U.append([modul(r),np.sin(t)*q,np.cos(t)*q,t+(np.pi if y<0 else 0)])
    for e in(-1,1): U.append(['bozor',e*13.,ds+30.,-e*np.pi/2])
    bk=min([a for a,_ in aylana if _==0],default=ds+33) # bozor halqa ko'chaning narigi tomonida davom etadi
    for q in(14,31):
        for e in(-1,1): U.append(['bozor',e*13.,bk+q,-e*np.pi/2])
    qosh(nom,R,doira(ds+4),U,Kc,k.pop('tur',TUR),urug+1,**k)
for i in(0,1):
    r=np.random.default_rng(90+i); U,Kc=qator(r,lambda:f'hovli{r.choice([8,9,10],p=[.42,.38,.2])}',36 if i==0 else 33,3,3.); Kc.append([[0.,0.],[0.,92.]]); qosh(f'rqishloq{i}',128.,togri(36,17) if i==0 else togri(29,27),U,Kc,RTUR,100+i)
SH=lambda r:f'hovli{r.choice(4,p=[.24,.26,.2,.3])}'
shahar('shahar',56,None,SH,[(90,-1),(104,0),(118,1),(136,-1),(150,0),(164,1),(183,-1)],.86,250.,80)
shahar('xitoy',62,None,lambda r:f'hovli{r.integers(4,6)}',[(96,-1),(110,0),(124,1),(142,-1),(156,0),(170,1)],.86,250.,82,tur=XTUR)
shahar('rus',56,None,lambda r:f'hovli{r.choice([8,9,10],p=[.4,.35,.25])}',[(90,-1),(104,0),(118,1),(136,-1),(150,0),(164,1)],.8,250.,88,tur=RTUR)
shahar('qala',39,None,lambda r:f'hovli{r.choice(4,p=[.34,.3,.26,.1])}',[(74,-1),(88,0),(102,1),(120,-1)],.72,190.,84)
shahar('orda',46,None,lambda r:f'hovli{r.integers(6,8)}',[(78,-1),(98,-1),(120,-1)],.6,190.,86,yaylov=True)
Image.fromarray(np.vstack(O)).save('rasm/dala.png'); json.dump(J,open('malumot/mahalla.json','w'),separators=(',',':'))
