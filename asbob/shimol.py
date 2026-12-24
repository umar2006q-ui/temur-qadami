"""Shimol me'morchiligi (Rus, Litva, Bulg'or qishloqlari): yog'och devorli shahar, oq tosh cherkov, xo'rda va hovlilar.
qala.py dan keyin ishlatiladi: python3 asbob/shimol.py <vaqtinchalik papka> <asbob/material.py chiqargan papka>
Chiqadi: model/{rus,rqishloq0,rqishloq1,hovli8,hovli9,hovli10,qamalr_*}{,_uzoq}.glb, rasm/shimol{,_n}.jpg; malumot/tosiq.json ga qo'shiladi"""
import json,re
exec(open('asbob/qala.py').read().split('# 15 Xitoy')[0].replace(".save('rasm/mayda.png')","")) # quruvchi Q, quy, fbm, nor shu yerdan
A=Image.new('RGB',(2048,2048),(110,90,70)); B=Image.new('RGB',(2048,2048),(128,128,255)); r=np.random.default_rng(7)
XODA,TAXTA,ESHIK,UCH,DERAZA,YOG,SOMON,OQ,GUMB,GOR,OYNA=range(11) # atlas kataklari; 12-15 cherkov modeli
def dog(c): return np.asarray(c,float)
# xoda devor: 16 qator, moxli choklar, yorilgan yog'och
q=(Y%32)/32; yum=np.sqrt(np.clip(1-(2*q-1)**2,0,1)); ot=fbm(3,1.,.12,2.); yo=np.exp(-(fbm(6,1.,.1,2.2)/.06)**2)*(q>.25)*(q<.8); idd=np.random.default_rng(1).random(16)[Y//32]
c=dog([122,92,64])*(.62+.44*yum+.10*ot+.16*(idd-.5)-.28*yo+.05*fbm(30,.6))[...,None]; mox=np.exp(-(np.minimum(q,1-q)/.055)**2)[...,None]; c=c*(1-mox*.75)+dog([58,56,34])*mox*.75; c=c*.82+c.mean(2,keepdims=True)*[.19,.18,.17]; quy(XODA,c.clip(0,255),nor(gf(yum*7+ot*.35-yo*1.4,.7),.8))
# tom taxtasi: qoraygan lemex, uch qavat
k=(X//32+(Y//171)*5)%16; id2=np.random.default_rng(2).random((3,16))[Y//171,k]; ch=np.exp(-(np.minimum(X%32,32-X%32)/1.8)**2); qa=np.exp(-((170-Y%171)/5.)**2); soy=np.exp(-((Y%171)/14.)**2)
c=dog([116,108,98])*(1+.26*(id2-.5)+.12*fbm(3,1.,2.4,.12)-.5*ch-.35*soy+.06*fbm(4,1.))[...,None]; ym=(fbm(3,1.3)>.9)[...,None]; c=np.where(ym,c*.6+dog([70,84,48])*.4,c); quy(TAXTA,c.clip(0,255),nor(gf(-ch*1.6+qa*2-soy*2,.8),.8))
ch=np.exp(-(np.minimum(X%73,73-X%73)/2.)**2); tm=(np.abs(Y-120)<16)|(np.abs(Y-390)<16); c=np.where(tm[...,None],[52,50,50],dog([112,80,52])*(1+.14*fbm(3,1.,2.4,.12)-.55*ch+.05*fbm(30,.6))[...,None]); quy(ESHIK,c.clip(0,255),nor(gf(-ch*2+tm*2.,.8),.8))
u_,v_=X%128-64,(Y+(X//128%2)*64)%128-64; q=np.hypot(u_,v_); quy(UCH,(np.where((q<58)[...,None],dog([164,126,86])*(1+.13*np.sin(q*.55))[...,None],[46,34,24])*(1+.1*fbm(5,.9))[...,None]).clip(0,255),nor(np.where(q<58,1.,0.)*1.5,.8))
# kichik deraza: o'yma hoshiya, tortma qopqoq
rom=(np.abs(X-256)>150)|(np.abs(Y-256)>150); nq=((X//32+Y//32)%2==0)&rom; ichk=(np.abs(X-256)<120)&(np.abs(Y-256)<120); xo=(np.abs(X-256)<9)|(np.abs(Y-256)<9)
c=np.where(ichk[...,None]&~xo[...,None],[20,17,14],np.where(nq[...,None],[150,112,72],[118,82,52]))*(1+.1*fbm(4,.9))[...,None]; quy(DERAZA,c.clip(0,255),nor(gf((~ichk|xo)*4.+nq*1.5,1.5),1.))
quy(YOG,(dog([104,78,54])*(1+.16*fbm(3,1.,2.4,.12)+.6*Yo)[...,None]).clip(0,255),MK['yogoch'][0])
s1=fbm(5,.6,1.6,.1)+.6*fbm(3,1.2); qa=np.exp(-((Y%128)/9.)**2); quy(SOMON,(dog([140,118,78])*(1+.2*s1-.35*qa)[...,None]).clip(0,255),nor(gf(s1*.6-qa*2,.7),1.))
# oq tosh: yirik silliq bloklar
bh,bw=64,102.4; row=Y//bh; xx=(X+(row%2)*bw/2)%512; g_=np.minimum(np.minimum(xx%bw,bw-xx%bw),np.minimum(Y%bh,bh-Y%bh)); ch=np.exp(-(g_/1.8)**2); idd=np.random.default_rng(3).random((8,6))[row,(xx//bw).astype(int)%6]
quy(OQ,(dog([206,200,184])*(1+.09*(idd-.5)+.05*fbm(2,1.5)+.04*fbm(20,.7)-.24*ch)[...,None]).clip(0,255),nor(gf(-ch*1.6+fbm(20,.8)*.15,.8),.7))
ch=np.exp(-(np.minimum(X%64,64-X%64)/2.)**2); quy(GUMB,(dog([168,132,58])*(1+.1*fbm(2,1.4)+.06*fbm(20,.7)-.4*ch)[...,None]).clip(0,255),nor(gf(-ch*2,1.),.6))
quy(GOR,(dog([84,66,46])*(1+.16*fbm(3,1.2)+.12*fbm(30,.6))[...,None]).clip(0,255),nor(fbm(12,.9)*.5,.7))
c=np.full((512,512,3),0.)+dog([206,200,184])*(1+.05*fbm(4,1.))[...,None]; R_=np.hypot(X-256,np.minimum(Y-190,0)*1.); tuy=(np.abs(X-256)<62)&(Y>190)|(np.hypot(X-256,Y-190)<62); hosh=((np.abs(X-256)<100)&(Y>190)|(np.hypot(X-256,Y-190)<100))&~tuy; c=np.where(hosh[...,None],c*.8,c); c=np.where(tuy[...,None],[26,24,24],c); quy(OYNA,c.clip(0,255),nor(gf(~tuy*5.+~hosh*2.,2.),1.))
# cherkov (Karelian Orthodox Chapel): 1024 teksturasi 12-15 ga (2x2 emas, 12..13 va 8..9 band: pastki yarmi uchun alohida)
MANBA.update(cher='0dbc0ad6',ombor='3f654e80')
P=list(yukla('cher')); im=P[0][4].baseColorTexture.convert('RGB'); nm=P[0][4].normalTexture.convert('RGB')
for a,b in((A,im),(B,nm)): a.paste(b.resize((1020,508),Image.LANCZOS),(2,1538))
def atl(L): return birlash([(np.asarray(v,float),np.asarray(N,float),np.c_[2+u[:,0].clip(0,1)*1020,1538+(1-u[:,1].clip(0,1))*508]/2048,np.asarray(f)) for v,N,u,f,m in L])
CH=atl(P); CH=(CH[0]-[(CH[0][:,0].min()+CH[0][:,0].max())/2,CH[0][:,1].min(),(CH[0][:,2].min()+CH[0][:,2].max())/2],*CH[1:]); CH1=kes(CH,6500); CH2=kes(CH,500)
P=list(yukla('ombor')); 
for a,q_ in((A,P[0][4].baseColorTexture.convert('RGB')),): a.paste(q_.resize((508,508),Image.LANCZOS),(1026,1538))
v,N,u,f,_=P[0]; OM=(np.asarray(v,float)*[1,1,1]-[0,np.asarray(v)[:,1].min(),0],np.asarray(N,float),np.c_[1026+u[:,0].clip(0,1)*508,1538+(1-u[:,1].clip(0,1))*508]/2048,np.asarray(f)); OM1=kes(OM,900); OM2=kes(OM,60)
print('cherkov',len(CH1[3]),len(CH2[3]),np.ptp(CH[0],0).round(1),'ombor',len(OM1[3]),np.ptp(OM[0],0).round(1))
def om(s,x,z,a,uz,b=1.4): s.qoy(OM2 if uz else OM1,x,z,a,b)
XM=4.8 # bir katak = 16 xoda
def xoda(s,x,z,w,d,h,y,a,uz,uch=1): # xoda qafas: burchakdan chiqib turgan uchlar bilan
    s.quti(x,z,w,d,h,y,a,XODA,None,XM)
    if uz or not uch: return
    c,q=np.cos(a),np.sin(a)
    for e in(-1,1):
        for g in(-1,1):
            for U,V,wx,wz in((e*(w/2+.16),g*(d/2-.13),.34,.26),(e*(w/2-.13),g*(d/2+.16),.26,.34)): s.quti(x+c*U+q*V,z-q*U+c*V,wx,wz,h,y,a,XODA,UCH,XM)
def ikkinishab(s,x,z,w,d,h,y,a,uz,i=TAXTA,ov=.7,peshi=TAXTA): # ikki nishabli tom, uchi z o'qi bo'ylab
    c,q=np.cos(a),np.sin(a); f=lambda u,t,v:(x+c*u+q*v,t,z-q*u+c*v); hw=w/2; k=h/hw; W=hw+ov; D=d/2+ov; yb=y-ov*k; ty=y+h; n=1 if uz else 2
    for e in(-1,1):
        for g in range(n):
            v0,v1=-D+2*D*g/n,-D+2*D*(g+1)/n; Pq=[f(e*W,yb,v1),f(e*W,yb,v0),f(0,ty,v0),f(0,ty,v1)]; s.p([Pq if e>0 else Pq[::-1][2:]+Pq[::-1][:2]],i,max(5.,2*D/n))
            if not uz: s.p([[(p[0],p[1]-.16,p[2]) for p in(Pq[::-1] if e>0 else Pq)]],YOG,6.)
        # peshtoq uchburchagi: taxta
        s.p([[f(-e*hw,y,e*d/2),f(e*hw,y,e*d/2),f(0,ty,e*d/2),f(0,ty,e*d/2)]],ESHIK if peshi==TAXTA else peshi,max(w,4.))
        if not uz:
            for t in(-1,1): # tom cheti taxtasi
                p0,p1=np.array(f(t*W,yb-.05,e*D)),np.array(f(0,ty-.05,e*D)); yogq(s,p0,p1,.2)
    if not uz: yogq(s,np.array(f(0,ty+.06,-D-.25)),np.array(f(0,ty+.06,D+.35)),.3)
def yogq(s,a,b,w,i=YOG):
    d=(b-a)/np.linalg.norm(b-a); u=np.cross(d,[0,1,0] if abs(d[1])<.9 else [1,0,0]); u*=w/2/np.linalg.norm(u); v=np.cross(d,u); c=[u+v,v-u,-u-v,u-v]
    Pq=np.array([[a+c[k],a+c[(k+1)%4],b+c[(k+1)%4],b+c[k]] for k in range(4)]+[[b+x for x in c],[a+x for x in c][::-1]]); m=(a+b)/2; N=np.cross(Pq[:,1]-Pq[:,0],Pq[:,3]-Pq[:,0]); t=(N*(Pq.mean(1)-m)).sum(1)<0; Pq[t]=Pq[t][:,::-1]; s.p(Pq,i,3.)
def chodir(s,x,z,w,h,y,a=0.,ov=.6,i=TAXTA): # to'rt qirrali chodir tom, ostida yon soyasi
    c,q=np.cos(a),np.sin(a); f=lambda u,t,v:(x+c*u+q*v,t,z-q*u+c*v); W=w/2+ov; b=[(-W,W),(W,W),(W,-W),(-W,-W)]
    for k in range(4):
        (u0,v0),(u1,v1)=b[k],b[(k+1)%4]; T=((0,1.),(.16,.76),(1.,.0))
        for (t0,k0),(t1,k1) in zip(T,T[1:]): s.p([[f(u0*k0,y+h*t0,v0*k0),f(u1*k0,y+h*t0,v1*k0),f(u1*k1,y+h*t1,v1*k1),f(u0*k1,y+h*t1,v0*k1)]],i,max(w*1.4,5.))
    s.p([[f(*[(e*W) for e in(-1,)],y,-W),f(W,y,-W),f(W,y,W),f(-W,y,W)]],YOG,9.)
def izba(s,x,z,a,uz,w=0,d=0,h=0,som=None): # uchi ko'chaga qaragan xoda uy
    w,d,h=w or r.uniform(5.2,6.6),d or r.uniform(6.4,8.6),h or r.choice([3.1,3.4,3.9]); c,q=np.cos(a),np.sin(a); f=lambda u,v:(x+c*u+q*v,z-q*u+c*v); som=r.random()<.35 if som is None else som
    s.quti(x,z,w-.1,d-.1,1.8,-1.7,a,GOR,None); xoda(s,x,z,w,d,h,.0,a,uz); ikkinishab(s,x,z,w,d,w*r.uniform(.46,.58),h,a,uz,SOMON if som else TAXTA)
    if uz: return
    for u in((-1.55,0,1.55) if w>5.6 else (-1.1,1.1)): X_,Z_=f(u,d/2+.04); s.quti(X_,Z_,.95,.14,.95,1.35,a,DERAZA,YOG,.95)
    e=r.choice([-1,1])
    for v in(-1.4,1.2): X_,Z_=f(e*(w/2+.04),v); s.quti(X_,Z_,.9,.14,.9,1.4,a+np.pi/2*e,DERAZA,YOG,.9)
    X_,Z_=f(-e*(w/2+.05),-d*.18); s.quti(X_,Z_,1.15,.16,1.95,.35,a-np.pi/2*e,ESHIK,YOG,2.) # ayvoncha va zina
    X_,Z_=f(-e*(w/2+1.),-d*.18); s.quti(X_,Z_,2.,2.2,.35,0,a,YOG,ESHIK,3.); X_,Z_=f(-e*(w/2+2.35),-d*.18); s.quti(X_,Z_,.7,1.5,.18,0,a,YOG,ESHIK,3.)
    for v in(-1.,1.): X_,Z_=f(-e*(w/2+1.85),-d*.18+v); s.quti(X_,Z_,.17,.17,2.3,.35,a,YOG,None,3.)
    ikkinishab(s,*f(-e*(w/2+.9),-d*.18),2.2,2.1,.9,2.55,a+np.pi/2,1,TAXTA,.25)
def terem(s,x,z,a,uz,b=1.): # knyaz uyi: ikki qavatli, baland tomli
    xoda(s,x,z,11*b,8.5*b,6.4*b,0,a,uz); ikkinishab(s,x,z,11*b,8.5*b,6.6*b,6.4*b,a,uz); c,q=np.cos(a),np.sin(a); f=lambda u,v:(x+c*u+q*v,z-q*u+c*v)
    X_,Z_=f(8.*b,-1.); xoda(s,X_,Z_,5.2*b,5.2*b,9.4*b,0,a,uz); chodir(s,X_,Z_,5.2*b,6.5*b,9.4*b,a)
    if uz: return
    for y in(1.4,4.4):
        for u in(-4,-2,0,2,4): X_,Z_=f(u*b,4.25*b+.05); s.quti(X_,Z_,1.,.14,1.15,y*b,a,DERAZA,YOG,1.1)
    X_,Z_=f(8.*b,-1.+2.6*b+.05); [s.quti(X_,Z_,1.,.14,1.1,y*b,a,DERAZA,YOG,1.1) for y in(2.,5.,7.6)]
    X_,Z_=f(-1.5*b,5.6*b); s.quti(X_,Z_,3.4,2.6,3.,0,a,YOG,ESHIK,3.); ikkinishab(s,X_,Z_,3.4,2.6,1.9,5.4,a,1,TAXTA,.3); [s.quti(*f(-1.5*b+e*1.5,5.6*b+1.1),.2,.2,2.5,3.,a,YOG,None,3.) for e in(-1,1)]
def sobor(s,x,z,uz,b=1.): # oq tosh cherkov: uch apsida (sharq, +x), zarhal gumbaz
    s.quti(x,z,15.*b,14.*b,.8,-.1,0,OQ,OQ); n=8 if uz else 18
    for k in range(3): u=(k-1)*4.; s.quti(x,z+u*b,12.6*b,3.7*b,11.4*b,.6,0,OQ,TAXTA); s.quti(x+u*b,z,3.7*b,12.*b,11.4*b,.6,0,OQ,TAXTA); s.dum(x+6.3*b,z+u*b,[(1.75*b,.5),(1.75*b,7.6*b),(1.9*b,7.8*b),(.01,9.2*b)],OQ,8 if uz else 12)
    for e in(-1,1): # zakomara: yarim doira peshtoqlar
        for k in range(3):
            u=(k-1)*4.
            for ax in(0,1):
                g=lambda t,y,o:(x+(t if ax else e*o)*b,y*b,z+(e*o if ax else t)*b); L=[]; t=np.linspace(0,np.pi,(4 if uz else 9)); o1,o0=(6.02,4.6) if ax else (6.32,4.9)
                for t0,t1 in zip(t,t[1:]): p=lambda q,o,rr=1.85:g(u+np.cos(q)*rr,12.+np.sin(q)*rr*.95,o); L+=[[g(u,12.,o1),p(t0,o1),p(t1,o1),p(t1,o1)],[p(t0,o1,2.),p(t1,o1,2.),p(t1,o0-2.,2.),p(t0,o0-2.,2.)]]
                L=np.array(L); N=np.cross(L[:,1]-L[:,0],L[:,2]-L[:,0]); m=np.array(g(u,12.,o0-1.)); w=(N*(L.mean(1)-m)).sum(1)<0; L[w]=L[w][:,::-1]; w=np.abs(L[:,2]-L[:,3]).sum(1)<1e-6; s.p(L[::2],OQ,6.); s.p(L[1::2],TAXTA,6.)
                if not uz: a_=(0 if e>0 else np.pi) if ax else e*np.pi/2; X_,_,Z_=g(u,0,o1+.0); s.quti(X_,Z_,1.7*b,.12,3.2*b,6.6*b,a_,OYNA,OQ,3.2*b)
    H=11.6*b; s.dum(x,z,[(2.7*b,H),(2.7*b,H+6.2*b),(3.*b,H+6.4*b)],OQ,n)
    if not uz: [s.quti(x+np.sin(t)*2.68*b,z+np.cos(t)*2.68*b,.9*b,.16,3.4*b,H+1.6*b,t,OYNA,OQ,3.4*b) for t in np.arange(8)*np.pi/4]
    y=H+6.4*b; s.dum(x,z,[(2.8*b,y),(3.1*b,y+1.*b),(3.*b,y+1.9*b),(2.2*b,y+3.1*b),(1.05*b,y+4.1*b),(.35*b,y+4.8*b),(.12,y+5.4*b),(.01,y+5.5*b)],GUMB,n+2)
    for w_,h_,yy in((.14,2.4,0),(1.3,.14,1.5),(.7,.12,1.95)): s.quti(x,z,w_*b,.12*b,h_*b,y+(5.2+yy)*b,np.pi/2,GUMB,GUMB)
    s.quti(x-6.4*b,z,.3,2.3*b,4.2*b,.6,0,ESHIK,OQ,4.4)
def devorx(s,a,b,h,uz,wd=3.4): # xoda devor (gorodnya), ustida tomli yo'lak
    d=b-a; L=np.hypot(*d); q=np.arctan2(-d[1],d[0]); c=(a+b)/2; s.quti(*c,L,wd+1.6,2.2,-1.4,q,GOR,GOR,6.,.06); xoda(s,*c,L,wd,h,.5,q,1)
    n=max(1,int(L/5.)); 
    if not uz:
        for k in range(n+1): p=a+d*k/n; s.quti(*p,.34,wd+.7,h,.5,q,XODA,None,XM) # ko'ndalang xodalar
        for k in range(n): p=a+d*(k+.5)/n; o=np.array([-d[1],d[0]])/L; o=o if o@p>0 else -o; p2=p+o*(wd/2+.62); s.quti(*p2,.5,.12,.5,h+1.15,q+(0 if o@[np.sin(q),np.cos(q)]>0 else np.pi),DERAZA,None,1.2)
    s.quti(*c,L,wd+1.2,1.5,h+.5,q,ESHIK if uz else XODA,YOG,XM); ikkinishab(s,*c,wd+1.2,L,2.3,h+2.,q+np.pi/2,1,TAXTA,.5)
def burj(s,x,z,a,uz,w=7.,h=10.5,t=8.):
    s.quti(x,z,w+1.6,w+1.6,2.2,-1.4,a,GOR,GOR,6.,.08); xoda(s,x,z,w,w,h,.5,a,uz); xoda(s,x,z,w+1.4,w+1.4,2.6,h+.5,a,uz); chodir(s,x,z,w+1.4,t,h+3.1,a,.7); s.quti(x,z,1.5,1.5,1.4,h+3.1+t*.66,a,YOG,None,3.); chodir(s,x,z,1.5,1.9,h+4.5+t*.66,a,.35)
    if uz: return
    c,q=np.cos(a),np.sin(a)
    for k in range(4):
        q=a+k*np.pi/2
        for u in(-1.8,1.8): s.quti(x+np.cos(q)*u+np.sin(q)*(w/2+.74),z-np.sin(q)*u+np.cos(q)*(w/2+.74),.7,.12,.7,h+1.4,q,DERAZA,None,1.1)
def rus(uz):
    global r; r=np.random.default_rng(19); s=Q(); R,k=50.,9; t=np.linspace(0,2*np.pi,k+1)[:-1]+np.pi/k; rr=R*(1+r.uniform(-.05,.05,k)); rr[[0,-1]]=R; P=np.c_[np.sin(t)*rr,np.cos(t)*rr]
    for i in range(k):
        a,b=P[i],P[(i+1)%k]; dar=i==k-1; q=np.arctan2(a[0],a[1]); burj(s,*a,q,uz,7.,r.choice([9.5,10.5,11.5]),r.uniform(7.,9.))
        if dar: z=(a[1]+b[1])/2; devorx(s,a,np.array([6.4,z]),6.2,uz); devorx(s,np.array([-6.4,z]),b,6.2,uz)
        else: devorx(s,a,b,6.2,uz)
    # darvoza minorasi: oq tosh asos, ustida yog'och minora
    for e in(-1,1): s.quti(e*4.7,z,4.4,9.,9.,-.6,0,OQ,OQ)
    s.quti(0,z,5.4,9.,3.2,5.6,0,OQ,OQ); s.quti(0,z-1.4,5.2,.4,6.,-.2,0,ESHIK,None,6.); xoda(s,0,z,12.4,9.6,3.8,8.6,0,uz); chodir(s,0,z,11.,11.,12.4,0,.9); s.quti(0,z,2.4,2.4,2.4,20.2,0,YOG,None,3.); chodir(s,0,z,2.4,3.4,22.6,0,.5)
    if not uz: [s.quti(e*3.3,z+4.86,1.,.14,1.2,10.,0,DERAZA,YOG,1.1) for e in(-1,0,1)]; s.quti(0,z+4.55,1.6,.1,1.9,6.,0,OYNA,OQ,2.)
    sobor(s,-15,-14,uz,1.12); terem(s,17,-20,0,uz); s.qoy(CH2 if uz else CH1,20,8,-np.pi/2,1.15)
    s.dum(-2,-22,[(2.,0),(1.8,13.)],OQ,8 if uz else 14); chodir(s,-2,-22,3.4,6.,13.,0,.4) # qo'ng'iroqxona
    for R1 in(39.,29.,19.):
        c=int(2*np.pi*R1/11.5)
        for i in range(c):
            q=i/c*2*np.pi+r.uniform(-.05,.05); x,Z=np.sin(q)*R1,np.cos(q)*R1; a=q+np.pi+r.uniform(-.12,.12); w=r.uniform(5,6)
            if abs(x)<4.5 and Z>0 or np.hypot(x+13,Z+15)<18 or np.hypot(x-19,Z+20)<14 or np.hypot(x-20,Z-8)<12: continue
            (om(s,x,Z,a,uz,1.3) if r.random()<.2 else izba(s,x,Z,a,1,w,6.4,3.4))
    if not uz:
        for i in range(6): q=(-1 if i%2 else 1)*(.33+.17*(i//2)); izba(s,np.sin(q)*(R+13+i%3*2),np.cos(q)*(R+13+i%3*2),q+r.uniform(-.2,.2),0)
    return s
def panj(s,x,z,w,d,uz): # xoda to'siqli hovli, old darvozasi bilan
    if uz: return
    T=lambda x0,z0,x1,z1:[yogq(s,np.array([x0,y,z0]),np.array([x1,y,z1]),.13) for y in(.35,.75,1.15)]
    for e in(-1,1): T(x+e*w/2,z-d/2,x+e*w/2,z+d/2); T(x+e*w/2,z+d/2,x+e*2.,z+d/2); s.quti(x+e*2.,z+d/2,.26,.26,2.6,-.4,0,YOG,UCH,3.)
    T(x-w/2,z-d/2,x+w/2,z-d/2); s.quti(x,z+d/2,4.6,.3,.22,2.2,0,YOG,YOG)
    for e in np.arange(-w/2,w/2+.1,w/6): s.quti(x+e,z-d/2,.16,.16,1.9,-.5,0,YOG,UCH,3.)
    for v in np.arange(-d/2,d/2+.1,d/5): [s.quti(x+e*w/2,z+v,.16,.16,1.9,-.5,0,YOG,UCH,3.) for e in(-1,1)]
def gumbala(s,x,z,b,uz): s.dum(x,z,[(1.5*b,-.4),(1.75*b,.6*b),(1.6*b,1.5*b),(1.,2.5*b),(.01,3.2*b)],SOMON,6 if uz else 13,3.); uz or yogq(s,np.array([x,2.6*b,z]),np.array([x+.05,4.*b,z]),.1)
def otinx(s,x,z,a,w=2.6): s.quti(x,z,w,.9,1.3,0,a,UCH,TAXTA,2.4)
def quduqx(s,x,z,uz): # turna quduq
    if uz: return
    s.quti(x,z,1.5,1.5,1.1,-.2,0,XODA,GOR,XM); yogq(s,np.array([x+2.6,-.5,z]),np.array([x+2.6,3.6,z]),.26); yogq(s,np.array([x+5.4,1.5,z]),np.array([x-.1,5.4,z]),.16); yogq(s,np.array([x-.1,5.4,z]),np.array([x-.1,1.2,z]),.05)
def rhovli(k,uz):
    s=Q(); panj(s,0,0,18,16.4,uz)
    if k==0: izba(s,-4.4,2.,0,uz,6.2,8.2,3.4,False); om(s,5.4,-4.6,0,uz,1.35); gumbala(s,5.8,3.6,.9,uz); uz or(otinx(s,.6,-6.8,0),quduqx(s,1.2,3.4,uz))
    if k==1: izba(s,4.2,1.6,0,uz,5.8,7.6,3.1,True); izba(s,-5.6,-4.4,np.pi/2,uz,4.6,5.6,2.6,True); uz or(otinx(s,-7.6,2.6,np.pi/2),[yogq(s,np.array([-3.4+u,-.1,4.4]),np.array([-3.4,2.2,4.4]),.09) for u in(-.9,.9)])
    if k==2: # badavlat: ikki qavatli uy
        xoda(s,-3.4,-1.4,7.6,9.,6.,0,0,uz); ikkinishab(s,-3.4,-1.4,7.6,9.,4.4,6.,0,uz); om(s,6.,-3.4,np.pi/2,uz,1.25)
        if not uz:
            for y in(1.3,4.1):
                for u in(-2.2,0,2.2): s.quti(-3.4+u,3.14,1.,.14,1.05,y,0,DERAZA,YOG,1.05)
            s.quti(1.6,-1.4,2.4,3.4,2.9,0,0,YOG,ESHIK,3.); ikkinishab(s,1.6,-1.4,3.4,2.4,1.3,5.2,np.pi/2,1,TAXTA,.3); [s.quti(2.6,-1.4+e*1.5,.18,.18,2.4,2.9,0,YOG,None,3.) for e in(-1,1)]; otinx(s,6.6,5.8,0); quduqx(s,1.4,5.2,uz)
    return s
def rqish(k,uz):
    s=Q()
    if k==0: # ko'cha bo'ylab
        for i in range(8): x,z=-25+16.5*(i//2)+r.uniform(-1,1),(10 if i%2 else -10); izba(s,x,z,np.pi if z>0 else 0,uz)
        quduqx(s,0,0,uz); [gumbala(s,x,z,1.,uz) for x,z in((-14,-15),(17,16))]
    else: # yog'och cherkov atrofida
        s.qoy(CH2 if uz else CH1,0,-17,-np.pi/2,1.05)
        for i in range(7): q=(i-3)*.72; q=q+(.35 if q>=0 else -.35); izba(s,np.sin(q)*20,np.cos(q)*20,q+np.pi+r.uniform(-.2,.2),uz)
        quduqx(s,3,0,uz)
    return s
TOS=json.load(open('malumot/tosiq.json')); s=rus(0); s.yoz('rus'); TOS['rus']=[k for k in s.K if np.hypot(k[0],k[1])+max(k[2],k[3])>45]; rus(1).yoz('rus_uzoq')
for nom,fn,u in[(f'hovli{8+k}',rhovli,k) for k in range(3)]+[(f'rqishloq{k}',rqish,k) for k in range(2)]:
    for uz in(0,1):
        r=np.random.default_rng(70+u); s=fn(u,uz); s.yoz(nom+('_uzoq' if uz else ''))
        if not uz: TOS[nom]=s.K
json.dump(TOS,open('malumot/tosiq.json','w'),separators=(',',':')); print({k:len(v) for k,v in TOS.items() if k[0]=='r' or k in('hovli8','hovli9','hovli10')})
# qamal qismlari: o'lchamlari qala.py dagi bilan bir xil (devor 14 m, balandligi 7.5)
HD=7.5; r=np.random.default_rng(23); src=open('asbob/qala.py').read(); exec(re.search(r'def bolak\(hol,G=0\):.*?return s\n',src,re.S)[0])
for k in range(3): bolak(k,XODA).yoz(f'qamalr_devor{k}')
s=Q(); xoda(s,0,1.6,6.2,6.2,HD+1.,-1.,0,0)
for u,v,w,d in((0,4.6,6.6,.3),(3.2,1.6,.3,6.),(-3.2,1.6,.3,6.)): s.quti(u,v,w,d,1.1,HD,0,ESHIK,YOG,3.)
[s.quti(e*3.,1.6+g*3.,.28,.28,3.3,HD,0,YOG,None,3.) for e in(-1,1) for g in(-1,1)]; chodir(s,0,1.6,6.4,6.,HD+3.2,0,.8); s.yoz('qamalr_burj')
s=Q(); [s.quti(q*5.9,0,5.3,4.9,9.4,-1.,0,OQ,OQ,5.) for q in(-1,1)]; [s.quti(q*3.3,2.5,.5,.3,7.7,0,0,YOG,YOG) for q in(-1,1)]; s.quti(0,0,6.6,4.9,.8,7.62,0,OQ,OQ,5.); s.quti(0,2.5,7.2,.3,.7,7.3,0,YOG,YOG); s.quti(0,0,17.6,5.3,.35,8.4,0,OQ,ESHIK)
xoda(s,0,-.3,11.,4.4,3.4,8.7,0,0); ikkinishab(s,0,-.3,4.4,11.,3.4,12.1,np.pi/2,0); [s.quti(u,1.98,.8,.12,.8,10.,0,DERAZA,YOG,1.) for u in(-3.6,-1.2,1.2,3.6)]; s.yoz('qamalr_darvoza')
s=Q(); s.quti(1.62,0,3.24,.28,7.7,i=ESHIK,tom=YOG,m=4.); [s.quti(1.62,.17,3.1,.1,.34,y,0,YOG,YOG) for y in(1.2,3.8,6.4)]; s.yoz('qamalr_eshik')
s=Q()
for k in range(20): s.quti(.25+k*.5,0,.5,1.9,HD*(1-k/20),0,0,XODA,ESHIK,XM)
s.yoz('qamalr_zina')
for uz in(0,1):
    r=np.random.default_rng(47); s=Q()
    for x in np.arange(-124,125,11.):
        for z in np.arange(-66,-139,-11.):
            if abs(x)<51 and z>-104 or abs(x)<6 or (abs(x+30)<17 and z<-104) or (abs(x-36)<13 and z<-104): continue
            (om(s,x,z,0,uz,1.35) if r.random()<.18 else izba(s,x,z+r.uniform(-.6,.6),(-np.pi/2 if x>0 else np.pi/2) if abs(x)<62 and z>-100 else 0,uz or z<-95))
    sobor(s,-30,-121,uz,1.25); terem(s,33,-120,0,uz,1.1); s.yoz('qamalr_shahar'+('_uzoq' if uz else ''))
A.save('rasm/shimol.jpg',quality=88); B.save('rasm/shimol_n.jpg',quality=88)
