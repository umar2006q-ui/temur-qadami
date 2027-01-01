"""Usta: bino, devor, qamal quroli va buyum modellarining qismlari (asbob/meros.py ishlatadi). Material: rasm/bino.jpg qatlamlari (asbob/qatlam.py), UV metrda,
nuqta rangining alfasi qatlam raqami/32 (1.0 eski atlas). Soya burchaklari (AO) Blender moduli bilan pishiriladi: pip install bpy"""
import ctypes,os,json,struct,numpy as np
from contextlib import contextmanager
QAT={k:i for i,k in enumerate('loy paxsa gisht xgisht taxta yog somon tom cherep qizil boz adras tosh koshin gumbaz oyma panjara temir sopol xoda kigiz bannoiy gilam yonma'.split())}
OLCH=dict(loy=2.6,paxsa=2.8,gisht=1.9,xgisht=2.2,taxta=1.5,yog=.9,somon=1.1,tom=2.8,cherep=2.4,qizil=2.6,boz=1.1,adras=1.7,tosh=1.7,koshin=1.5,gumbaz=2.2,oyma=1.1,panjara=.8,temir=.9,sopol=.9,xoda=2.,kigiz=1.6,bannoiy=3.2,gilam=1.3,yonma=2.4)
VY={'gisht','xgisht','bannoiy','koshin','tosh','yonma','paxsa','gumbaz','loy','qizil'} # vertikali balandlikka bog'langan: qo'shni bo'laklarda g'isht qatori uzilmaydi
rr=np.random.default_rng(1); J=np.array
nrm=lambda a:a/np.maximum(np.linalg.norm(a,axis=-1,keepdims=True),1e-9)
def shov(P,q=1.): # silliq shovqin -1..1
    x,y,z=np.moveaxis(np.asarray(P,float)*q,-1,0); return (np.sin(1.7*x+2.3*z+.9*np.sin(1.1*y+z))+np.sin(2.9*y-1.3*x+1.7*np.sin(.7*z+.3*x))+np.sin(2.1*z+1.9*y+.8*np.sin(1.9*x)))/3
TUS={'somon':J([.86,.80,.80]),'xgisht':J([.72,.72,.74]),'adras':J([.84,.78,.72]),'qizil':J([.80,.82,.88])} # quyoshda oqargan somon
SIF=0 # 1: o'rta masofa modeli, qirra va bo'g'imlari kam (nom_orta.glb); 2: o'rta va uzoq modelning o'zi (1: yaqin model ichidagi soddaroq joy ham)
@contextmanager
def sodda(n=1):
    global SIF; e=SIF; SIF=max(SIF,n)
    try: yield
    finally: SIF=e
class U:
    def __init__(s): s.L=[]; s.K=[]; s.R=np.eye(3); s.t=np.zeros(3); s.jim=0; s.aov=1.
    @contextmanager
    def joy(s,x=0.,y=0.,z=0.,a=0.,qiya=0.,yon=0.): # a: y o'qi, qiya: x o'qi, yon: z o'qi atrofida
        R0,t0=s.R,s.t; c,q=np.cos(a),np.sin(a); A=J([[c,0,q],[0,1,0],[-q,0,c]]); c,q=np.cos(qiya),np.sin(qiya); B=J([[1,0,0],[0,c,-q],[0,q,c]]); c,q=np.cos(yon),np.sin(yon); C=J([[c,-q,0],[q,c,0],[0,0,1]])
        s.t=R0@J([x,y,z],float)+t0; s.R=R0@A@B@C
        try: yield s
        finally: s.R,s.t=R0,t0
    @contextmanager
    def oq(s,a,b): # mahalliy y o'qi a dan b ga: beriladi uzunligi
        a,b=J(a,float),J(b,float); L=np.linalg.norm(b-a); Y=(b-a)/L; X=nrm(np.cross(Y,[0,0,1.] if abs(Y[2])<.9 else [0,1.,0])); X=X if X[0]>=0 or abs(X[0])<1e-6 else -X; Z=np.cross(X,Y); R0,t0=s.R,s.t; s.t=R0@a+t0; s.R=R0@np.stack([X,Y,Z],1)
        try: yield L
        finally: s.R,s.t=R0,t0
    def bar(s,a,b,w,d=None,q='yog',rang=1.,b_=.03,uz=0.): # qirrali yo'nilgan to'sin a dan b gacha
        with s.oq(a,b) as L: s.t=s.t-s.R@J([0,uz,0]); s.blok(w,L+2*uz,d or w,q,b_,rang,past=1)
    def tasma_(s,a,b,t,w,h=.09,q='temir',rang=1.): # to'singa qoqilgan temir belbog': t ulushda
        with s.oq(a,b) as L: s.t=s.t+s.R@J([0,L*t-h/2,0]); s.blok(w+.035,h,w+.035,q,.008,rang,past=1)
    def arqon(s,a,b,t,r,n=4,g=.028): # to'singa o'ralgan arqon
        with s.oq(a,b) as L:
            for i in range(n): y=L*t+(i-n/2)*g*1.9; s.chark([(r,y),(r+g,y+g*.35),(r+g,y+g*1.3),(r,y+g*1.8)],'somon',7,.72,m=.5)
    def soch(s,V,N,UV,F,q,rang=1.): # tayyor bo'lak
        if s.jim: return
        a=1. if q is None else QAT[q]/32; c=np.broadcast_to(np.asarray(rang,float),(len(V),3))*TUS.get(q,1.); s.L.append((np.asarray(V,float)@s.R.T+s.t,np.asarray(N,float)@s.R.T,np.asarray(UV,float),np.asarray(F),np.c_[c,np.full(len(V),a),np.full(len(V),s.aov)]))
    def tor(s,P,q,rang=1.,buk=0,m=None,N=None,kes=None,uv=None,sil=1): # P (qator,ustun,3): ustun o'ngga, qator yuqoriga; kes: olib tashlanadigan kataklar
        if s.jim: return
        P=np.asarray(P,float); a,b=P.shape[:2]; m=m or OLCH.get(q,1.)
        if N is None:
            du=np.gradient(P,axis=1) if b>2 else np.repeat((P[:,-1:]-P[:,:1]),b,1); dv=np.gradient(P,axis=0) if a>2 else np.repeat((P[-1:]-P[:1]),a,0); N=nrm(np.cross(du,dv))
        if uv is None:
            u=np.r_[0,np.cumsum(np.linalg.norm(np.diff(P,axis=1),axis=2).mean(0))]; v=np.r_[0,np.cumsum(np.linalg.norm(np.diff(P,axis=0),axis=2).mean(1))]
            u=np.broadcast_to(u,(a,b)); v=np.broadcast_to(v[:,None],(a,b)); o=rr.random(2)
            if q in VY and np.abs(N[...,1]).mean()<.5: W=P@s.R.T+s.t; v=W[...,1]; o[1]=0; tik=1
            uv=np.stack([u/m+o[0],-v/m+o[1]],-1) if not buk else np.stack([v/m+o[0],u/m+o[1]],-1)
        uv=np.asarray(uv,float); uv=uv-np.floor(uv.reshape(-1,2).min(0)); i=(np.arange(a-1)[:,None]*b+np.arange(b-1)); i=i[~kes] if kes is not None else i.ravel(); F=np.r_[np.c_[i,i+1,i+b+1],np.c_[i,i+b+1,i+b]]
        rang=np.asarray(rang,float); rang=rang.reshape(-1,3) if rang.ndim==3 else rang
        if not sil: # har yuz alohida: qirrali
            V=P.reshape(-1,3)[F].reshape(-1,3); T=V.reshape(-1,3,3); n=np.repeat(nrm(np.cross(T[:,1]-T[:,0],T[:,2]-T[:,0])),3,0); s.soch(V,n,uv.reshape(-1,2)[F].reshape(-1,2),np.arange(len(V)).reshape(-1,3),q,rang if rang.ndim<2 else rang[F].reshape(-1,3)); return
        s.soch(P.reshape(-1,3),N.reshape(-1,3),uv.reshape(-1,2),F,q,rang)
    def yuz(s,p,q,**k): p=J(p,float); s.tor([[p[0],p[1]],[p[3],p[2]]],q,**k) # to'rtburchak, soat miliga teskari
    # ---- asosiy jismlar
    def blok(s,w,h,d,q,b=.02,rang=1.,past=0,buk=None,m=None,tomq=None): # qirrasi silliqlangan quti: markazi x,z da, pasti y=0
        if s.jim: return
        b=0 if SIF else min(b,w/3,h/3,d/3); H=J([w,h,d])/2; yo=int(np.argmax([w,h,d])); yogoch=q in('yog','taxta','oyma','xoda')
        for ax in range(3):
            for sg in(-1,1):
                if ax==1 and sg<0 and not past: continue
                n=np.zeros(3); n[ax]=sg; e1=np.zeros(3); e2=np.zeros(3)
                if ax==1: e1[0]=1; e2[2]=-sg
                else: e1[2 if ax==0 else 0]=(-sg if ax==0 else sg); e2[1]=1
                a1,a2=int(np.argmax(np.abs(e1))),int(np.argmax(np.abs(e2))); h1,h2=H[a1]-b,H[a2]-b; c=n*H[ax]+[0,H[1],0]
                P=J([[c-e1*h1-e2*h2,c+e1*h1-e2*h2],[c-e1*h1+e2*h2,c+e1*h1+e2*h2]]); s.tor(P,tomq if tomq and ax==1 else q,rang,buk=(yogoch and a1==yo) if buk is None else buk,m=m)
        if b<=0: return
        V=[];N=[];F=[]
        for a0 in range(3): # 12 qirra
            a1,a2=(a0+1)%3,(a0+2)%3
            for s1 in(-1,1):
                for s2 in(-1,1):
                    k=len(V)
                    for e in(-1,1):
                        for n1 in(1,0):
                            p=np.zeros(3); p[a0]=e*(H[a0]-b); p[a1]=s1*(H[a1]-(0 if n1 else b)); p[a2]=s2*(H[a2]-(b if n1 else 0)); n=np.zeros(3); n[a1 if n1 else a2]=s1 if n1 else s2; V.append(p+[0,H[1],0]); N.append(n)
                    F+=[[k,k+1,k+3],[k,k+3,k+2]] if s1*s2>0 else [[k,k+3,k+1],[k,k+2,k+3]]
        for sx in(-1,1):
            for sy in(-1,1):
                for sz in(-1,1):
                    if sy<0 and not past: continue
                    k=len(V); sg=J([sx,sy,sz])
                    for ax in range(3): p=sg*(H-b); p[ax]=sg[ax]*H[ax]; n=np.zeros(3); n[ax]=sg[ax]; V.append(p+[0,H[1],0]); N.append(n)
                    F.append([k,k+1,k+2] if sx*sy*sz>0 else [k,k+2,k+1])
        V=J(V); mm=m or OLCH.get(q,1.); s.soch(V,N,np.c_[(V[:,0]+V[:,2])/mm+3,-V[:,1]/mm+9],F,q,rang)
    def gola(s,a,b,r0,r1=None,n=7,q='yog',rang=1.,uch=3,egri=0.,m=None): # ikki nuqta orasidagi xoda; uch: 1 boshi, 2 oxiri yopiq
        a,b=J(a,float),J(b,float); r1=r0 if r1 is None else r1; d=nrm(b-a)
        if SIF: n=max(3,int(n*.6)); egri=0; uch=uch if max(r0,r1)>=.1 else 0
        u=nrm(np.cross(d,[0,1,.01] if abs(d[1])<.9 else [1,0,.01])); v=np.cross(d,u); th=np.linspace(0,2*np.pi,n+1); k=2 if not egri else 5; t=np.linspace(0,1,k); o=np.cos(th)[:,None]*u+np.sin(th)[:,None]*v
        eg=nrm(u*rr.uniform(-1,1)+v*rr.uniform(-1,1))*egri; P=np.stack([a+(b-a)*x+eg*np.sin(np.pi*x)+o*(r0+(r1-r0)*x) for x in t]); N=np.broadcast_to(o,P.shape); s.tor(P,q,rang,N=N,m=m)
        for e,(c,R,sg) in enumerate(((a,r0,-1),(b,r1,1))):
            if uch>>e&1: V=np.r_[[c],c+o[:-1]*R]; k=np.arange(n); F=np.c_[k*0,1+k,1+(k+1)%n]; s.soch(V,np.repeat((d*sg)[None],n+1,0),np.c_[(V-c)@u,(V-c)@v]/.9+.5,F if sg>0 else F[:,::-1],q,np.asarray(rang)*1.18)
    def chark(s,prof,q,n=14,rang=1.,m=None,qir=None,uv=None,yoy=(0,2*np.pi),qirra=0): # aylanma jism [(r,y)...] pastdan yuqoriga; qir(burchak,ulush): radius ko'paytmasi
        n=max(6,int(n*.6)) if SIF and not qirra else n
        p=J(prof,float); d=np.diff(p,axis=0); nn=nrm(np.c_[d[:,1],-d[:,0]]); th=np.linspace(*yoy,n+1); sn,cs=np.sin(th),np.cos(th); L=np.r_[0,np.cumsum(np.hypot(*d.T))]; m=m or OLCH.get(q,1.); Rm=p[:,0].max(); dv_=2 if q in('bannoiy','oyma','adras','koshin','gilam','kigiz','gumbaz') else 4; ay=max(1,round((yoy[1]-yoy[0])*Rm/m*dv_)/dv_) # naqshning davri 1/2 yoki 1/4: aylanaga butun son marta sig'masa chokda uziladi
        g=[0]+[i for i in range(1,len(p)-1) if nn[i-1]@nn[i]<.72]+[len(p)-1] # keskin burilgan joyda qirra
        for a,b in zip(g,g[1:]):
            r,y=p[a:b+1].T; N2=J([nrm(nn[max(a,i-1)]+nn[min(b-1,i)]) for i in range(a,b+1)]); k=np.ones((b-a+1,n+1)) if qir is None else qir(th,(L[a:b+1]/L[-1])[:,None])
            P=np.stack([r[:,None]*k*sn,np.broadcast_to(y[:,None],(b-a+1,n+1)),r[:,None]*k*cs],-1); N=np.stack([N2[:,:1]*sn,np.broadcast_to(N2[:,1:],(b-a+1,n+1)),N2[:,:1]*cs],-1) if qir is None else None
            if qir is not None: du=np.gradient(P,axis=1); du[:,[0,-1]]=(P[:,1:2]-P[:,-2:-1])/2; dv=np.gradient(P,axis=0) if b-a>1 else np.repeat(P[-1:]-P[:1],2,0); N=nrm(np.cross(du,dv)); N[r<.02]=[0,1,0]
            W=(s.t[1]+y) if q in VY else L[a:b+1]; s.tor(P,q,rang,N=N,uv=np.stack(np.broadcast_arrays(np.linspace(0,ay,n+1)[None],(-W/m)[:,None]),-1) if uv is None else uv,sil=not qirra)
    def tosh_(s,c,R,q='tosh',rang=1.,urug=None,m=.8): # qirrali tosh yoki devor siniqlari: buzilgan ikosaedr
        g=np.random.default_rng(int(rr.integers(1e9)) if urug is None else urug); V,F=IKO; v=V*(1+g.uniform(-.24,.24,(len(V),1)))*np.asarray(R)*g.uniform(.8,1.2,3); A=nrm(g.normal(size=(3,3))); A[1]=nrm(np.cross(A[0],A[1])); A[2]=np.cross(A[0],A[1]); v=v@A+J(c,float); T=v[F]; n=nrm(np.cross(T[:,1]-T[:,0],T[:,2]-T[:,0])); o=(n*(T.mean(1)-J(c))).sum(1)<0; T[o]=T[o][:,::-1]; n[o]*=-1; ax=np.abs(n).argmax(1); uv=J([[[p[(a+1)%3],p[(a+2)%3]] for p in t] for t,a in zip(T,ax)])/m
        s.soch(T.reshape(-1,3),np.repeat(n,3,0),uv.reshape(-1,2)+g.random(2)+5,np.arange(len(T)*3).reshape(-1,3),q,rang)
    # ---- me'morchilik
    def tana(s,w,d,h,q='loy',ock=(),qad=2.4,par=.42,T=.34,past=-.4,tomq='tom',nois=.045,R=.12,rang=1.,poy=None): # uy tanasi: dumaloq burchakli devor, chetdan pastda tom. ock [(tomon 0..3, u, y, eni, bo'yi, chuqurligi)]
        ich=nois if SIF else 0 # o'rta model yaqinnikining soyasini ham tushiradi: yuzasi undan chiqib turmasin
        if SIF: nois=0; qad=99.
        ys=sorted(({past,h-R} if SIF else {past,.3,h-R} if not ock else {past,.02,.5,h*.62,h-R})|{v for o in ock for v in(o[2],o[2]+o[4])}); ys=[y for i,y in enumerate(ys) if i==0 or y-ys[i-1]>.02 or any(abs(y-v)<1e-6 for o in ock for v in(o[2],o[2]+o[4]))]; ny=len(ys)
        ust=[(-R*.3,h-R*.3,np.pi/5),(-R,h,np.pi/2.4),(-T+R*.5,h,np.pi/1.7),(-T,h-R*.7,np.pi*.92),(-T,h-par,np.pi)] if not SIF else [(-R*.6,h,np.pi/3),(-T,h,np.pi*.7),(-T,h-par,np.pi)]
        prof=[(0,y) for y in ys]+[q[:2] for q in ust]
        for k in range(4):
            a=(0,np.pi/2,np.pi,-np.pi/2)[k]; W,D=(w,d) if k%2==0 else (d,w); oc=[o for o in ock if o[0]==k]; e=W/2-R; xs=np.unique(np.r_[np.linspace(-e,e,max(2,int(round(2*e/qad))+1)),[v for o in oc for v in(o[1]-o[3]/2,o[1]+o[3]/2)]]) if oc else np.linspace(-e,e,max(2,int(round(2*e/qad))+1)); xs=xs[np.r_[True,np.diff(xs)>.12]] if not oc else J([x for i,x in enumerate(xs) if any(abs(x-v)<1e-6 for o in oc for v in(o[1]-o[3]/2,o[1]+o[3]/2)) or i in(0,len(xs)-1) or not any(abs(x-v)<.3 for o in oc for v in(o[1]-o[3]/2,o[1]+o[3]/2))])
            fi=J([-np.pi/4,-np.pi/8]+[0]*len(xs)+[np.pi/8,np.pi/4]) if not SIF else J([-np.pi/4]+[0]*len(xs)+[np.pi/4]); u=np.r_[[-e]*(1 if SIF else 2),xs,[e]*(1 if SIF else 2)]; P=np.zeros((len(prof),len(u),3)); N=np.zeros_like(P)
            for i,(off,y) in enumerate(prof):
                uu=u+(R+off)*np.sin(fi)*(1 if off>-R else 0)+(np.sign(fi)*(off+R)*(np.abs(fi)>.5) if off<=-R else 0); zz=D/2-R+(R+off)*np.cos(fi) if off>-R else np.full(len(u),D/2+off); P[i]=np.stack([uu,np.full(len(u),y),zz],-1)
                th=0 if i<ny else ust[i-ny][2]; N[i]=np.stack([np.sin(fi)*np.cos(th),np.full(len(u),np.sin(th)),np.cos(fi)*np.cos(th)],-1)
            c,z=np.cos(a),np.sin(a); Wd=P@J([[c,0,z],[0,1,0],[-z,0,c]]).T; A=(-.5+.5*shov(Wd+[w,0,d],.9))*nois-ich; A[:,:]*=np.clip((P[...,1]+.1)*2,0,1)
            for o in oc: A[(np.abs(P[...,0]-o[1])<o[3]/2+.02)&(P[...,1]>o[2]-.02)&(P[...,1]<o[2]+o[4]+.02)]=0
            A[ny:]=A[ny-1]*.7+A[ny:]*.3; P=P+N*[1,0,1]*A[...,None]; g=np.gradient(A[:ny],axis=0)/np.maximum(np.gradient(P[:ny,:,1],axis=0),.05); N[:ny,:,1]-=g; N=nrm(N)
            mx,my=(u[1:]+u[:-1])/2,(P[1:,0,1]+P[:-1,0,1])/2; kes=np.zeros((len(prof)-1,len(u)-1),bool)
            for o in oc: kes[:ny-1]|=(np.abs(mx-o[1])<o[3]/2)[None]&((my>o[2])&(my<o[2]+o[4]))[:ny-1,None]
            with s.joy(a=a):
                s.tor(P,q,rang,N=N,kes=kes)
                for o in oc: s.chuqur(o[1],o[2],D/2,o[3],o[4],o[5],q,rang)
        i=T*1.; s.yuz([[-w/2+i,h-par,d/2-i],[w/2-i,h-par,d/2-i],[w/2-i,h-par,-d/2+i],[-w/2+i,h-par,-d/2+i]],tomq)
        if poy: s.poydevor(w,d,poy,past)
    def poydevor(s,w,d,h,past=-.4,q='tosh',e=.05):
        for k in range(4):
            W,D=(w,d) if k%2==0 else (d,w)
            with s.joy(a=k*np.pi/2): s.tor([[(-W/2-e,past,D/2+e),(W/2+e,past,D/2+e)],[(-W/2-e,h,D/2+e),(W/2+e,h,D/2+e)],[(-W/2-e*.2,h+.05,D/2-.03),(W/2+e*.2,h+.05,D/2-.03)]],q,sil=0)
    def chuqur(s,x,y,z,en,by,ch,q,rang=1.): # devordagi o'yiq yon yuzlari
        a,b,c,e=x-en/2,x+en/2,y,y+by; o=np.asarray(rang)*.95
        for p in([(a,c,z),(a,c,z-ch),(a,e,z-ch),(a,e,z)],[(b,c,z-ch),(b,c,z),(b,e,z),(b,e,z-ch)],[(b,e,z),(a,e,z),(a,e,z-ch),(b,e,z-ch)],[(b,c,z-ch),(a,c,z-ch),(a,c,z),(b,c,z)]): s.yuz(p,q,rang=o)
    def eshik(s,en=1.25,by=2.15,z=0.,q='oyma',ochiq=0.,boy=1.): # ikki tabaqali o'yma eshik, romi bilan; orqasi z da
        r=.09; k=J([1.,.97,.93])*boy
        if SIF: s.yuz([(-en/2,0,z+.1),(en/2,0,z+.1),(en/2,by,z+.1),(-en/2,by,z+.1)],'yog',rang=k*.8); s.yuz([(-en/2+r,.09,z+.12),(en/2-r,.09,z+.12),(en/2-r,by-r,z+.12),(-en/2+r,by-r,z+.12)],q,m=en*.86,rang=k); return
        for e in(-1,1):
            with s.joy(e*(en/2-r/2),0,z+.05): s.blok(r,by,.16,'yog',.012,k)
        with s.joy(0,by-r,z+.05): s.blok(en,r,.17,'yog',.012,k)
        with s.joy(0,0,z+.07): s.blok(en+.1,.09,.24,'yog',.02,k)
        w=en/2-r
        for e in(-1,1):
            with s.joy(e*w,.09,z+.02,-e*ochiq):
                h=by-r-.1; x0,x1=(0,-e*w); a,b=min(x0,x1)+.006,max(x0,x1)-.006; s.yuz([(a,0,0),(b,0,0),(b,h,0),(a,h,0)],q,m=en*.86,rang=k); s.yuz([(b,0,-.05),(a,0,-.05),(a,h,-.05),(b,h,-.05)],'taxta',rang=k)
                for y,hh in((0,.1),(h*.44,.09),(h-.1,.1)):
                    with s.joy((a+b)/2,y,.012): s.blok(b-a,hh,.036,'yog',.008,k)
                for xx in(a+.035,b-.035):
                    with s.joy(xx,0,.012): s.blok(.07,h,.034,'yog',.008,k)
                with s.joy(-e*(w-.1),h*.52,.045): s.halqa(.055,.009)
    def halqa(s,R,r,n=8,k=4,q='temir'):
        if SIF: return
        a=np.linspace(0,2*np.pi,n+1); b=np.linspace(0,2*np.pi,k+1); P=np.stack([np.stack([(R+r*np.cos(y))*np.sin(a),-(R+r*np.cos(y))*np.cos(a)-R,np.full(n+1,r*np.sin(y))],-1) for y in b]); s.tor(P[::-1] if 0 else P,q)
    def deraza(s,en=.85,by=1.05,z=0.,qanot=0,k=1.): # panjarali deraza; qanot: ochiq darchalar
        r=.075; k=J([1.,.97,.93])*k; bur=rr.random() if qanot else 0
        if SIF:
            s.yuz([(-en/2,-.05,z+.09),(en/2,-.05,z+.09),(en/2,by,z+.09),(-en/2,by,z+.09)],'yog',rang=k*.85); s.yuz([(-en/2+r,r,z+.1),(en/2-r,r,z+.1),(en/2-r,by-r,z+.1),(-en/2+r,by-r,z+.1)],'panjara',rang=k)
            if not qanot: return
        s.yuz([(-en/2,0,z+.02),(en/2,0,z+.02),(en/2,by,z+.02),(-en/2,by,z+.02)],'panjara',rang=k)
        for e in(-1,1):
            with s.joy(e*(en/2-r/2),0,z+.05): s.blok(r,by,.13,'yog',.01,k)
        for y in(0,by-r):
            with s.joy(0,y,z+.05): s.blok(en,r,.135,'yog',.01,k)
        with s.joy(0,by*.5-.02,z+.04): s.blok(en-.1,.04,.07,'yog',.0,k)
        with s.joy(0,-.07,z+.1): s.blok(en+.22,.07,.3,'yog',.015,k)
        if qanot:
            for e in(-1,1):
                with s.joy(e*en/2,0,z+.12,-e*(2.3+.25*bur)): 
                    with s.joy(-e*en/4,.02,0): s.blok(en/2-.02,by-.04,.035,'oyma',.0,k,m=en*.8)
    def tosinlar(s,W,y,z,qad=.8,r=.062,l=.34): # devordan chiqib turgan dumaloq to'sin uchlari
        n=max(2,int((W-.6)/qad)); 
        for u in np.linspace(-W/2+.45,W/2-.45,n+1): e=rr.uniform(-.04,.04); s.gola((u,y+e*.4,z-.05),(u+e,y+e*.4,z+l+e),r*rr.uniform(.85,1.15),n=6,uch=2,rang=rr.uniform(.8,1.))
    def ustun(s,h,b=1.): # o'yma yog'och ustun: tosh taglik, "ko'za", ingichkalashgan tana, qoshlar
        with s.joy(0,-.02,0): s.blok(.36*b,.2,.36*b,'yonma',.03)
        p=[(.10,.18),(.125,.22),(.1,.28),(.075,.31),(.13,.42),(.155,.54),(.13,.66),(.08,.74),(.07,.77),(.105,.8),(.12,.9),(.115,h*.5),(.092,h-.62),(.075,h-.58),(.1,h-.54),(.105,h-.5),(.085,h-.46),(.13,h-.32),(.17,h-.24)]; s.chark([(r*b,y) for r,y in p],'yog',10,rang=(1,.95,.88),m=.7)
        with s.joy(0,h-.24,0): s.blok(.36*b,.1,.36*b,'oyma',.012,m=.4)
        with s.joy(0,h-.14,0): s.blok(.95*b,.14,.2*b,'yog',.04)
    def ayvon(s,w,dp,h,nu=2,z=0.,past=-.3,somon=1): # peshayvon: ustunlar, to'sin, xodalar, qamish va loy tom. Devor z da
        zu=z+dp-.25
        for u in np.linspace(-w/2+.3,w/2-.3,nu):
            with s.joy(u,0,zu): s.ustun(h)
        with s.joy(0,h,zu): s.blok(w+.2,.2,.2,'yog',.02,(.95,.92,.88))
        for u in np.linspace(-w/2+.15,w/2-.15,max(3,int(w/.62))): s.gola((u,h+.27,z-.05),(u+rr.uniform(-.03,.03),h+.24,z+dp+.22+rr.uniform(-.05,.08)),.055,n=6,uch=2,rang=rr.uniform(.8,1.))
        with s.joy(0,h+.31,z+dp/2+.02):
            s.blok(w+.3,.05,dp+.3,'somon',.0,.8,past=1,m=.8)
        n=max(3,int(w/1.1)); P=[]; pf=[(dp/2+.12,0),(dp/2+.18,.07),(dp/2+.08,.17),(dp/2-.25,.2),(-dp/2,.24)]
        us=np.linspace(-w/2-.12,w/2+.12,n+1); P=J([[(u,h+.36+y+.02*np.sin(u*3.1+i),z+dp/2+zz+.03*np.sin(u*2.3)) for u in us] for i,(zz,y) in enumerate(pf)]); s.tor(P,'tom')
        for e in(-1,1): p=[(e*(w/2+.12),h+.36,z+dp/2+pf[0][0]),(e*(w/2+.12),h+.36,z),(e*(w/2+.12),h+.6,z),(e*(w/2+.12),h+.53,z+dp/2+pf[2][0])]; s.yuz(p if e>0 else [p[1],p[0],p[3],p[2]],'tom')
    def paxsa(s,a,b,h,T=.42,q='paxsa',past=-1.5,qad=1.5,nois=.05,uch=3,rang=1.,poy=0): # hovli devori: a dan b gacha, ikki yuzi, usti dumaloq va yemirilgan
        a,b=J(a,float),J(b,float); L=np.hypot(*(b-a)); d=(b-a)/L; o=J([-d[1],d[0]]); n=max(2,int(round(L/(qad*(2.5 if SIF else 1))))+1); u=np.linspace(0,L,n); hh=h+.10*shov(np.c_[a[0]+d[0]*u,u*0,a[1]+d[1]*u],1.7)*(1 if nois else 0)
        pf=[(T*.62,past),(T*.6,.02),(T*.52,.45),(T*.46,.78),(T*.42,.94),(T*.22,1.0),(-T*.22,1.0),(-T*.42,.94),(-T*.46,.78),(-T*.52,.45),(-T*.6,.02),(-T*.62,past)]; P=np.zeros((len(pf),n,3))
        for i,(w,y) in enumerate(pf): Y=np.full(n,y) if y<.1 else .02+(hh-.02)*y; W=w+np.sign(w)*nois*(-1. if SIF else shov(np.c_[a[0]+d[0]*u,Y,a[1]+d[1]*u]+i,1.3)); P[i]=np.stack([a[0]+d[0]*u+o[0]*W,Y,a[1]+d[1]*u+o[1]*W],-1)
        s.tor(P,q,rang)
        for e,(k,sg) in enumerate(((0,1),(-1,-1))):
            if uch>>e&1: E=P[:,k]; m=len(pf)//2; s.tor(np.stack([E[:m],E[::-1][:m]] if sg>0 else [E[::-1][:m],E[:m]],1),q,rang)
    def kungura(s,w=1.,h=1.15,t=.46,q='paxsa',n=5,rang=1.,tosh_q=None): # tepasi yarim doira kungura, o'rtasida nayza tirqishi
        n=2 if SIF else n; th=np.linspace(0,np.pi,n+1); X=np.r_[w/2,np.cos(th)*w/2,-w/2]; Yy=np.r_[0,h*.50+h*(.36*np.sin(th)+.14*(1-np.abs(np.cos(th)))**1.4),0]; f=J([X,Yy]).T
        for z,sg in((t/2,1),(-t/2,-1)):
            c=J([0,h*.4]); V=np.r_[[c],f]; V=np.c_[V,np.full(len(V),z)]; k=np.arange(1,len(V)); F=np.c_[k*0,k,k%(len(V)-1)+1]; s.soch(V,np.repeat([[0,0,sg]],len(V),0),np.c_[V[:,0],-V[:,1]-s.t[1]]/OLCH[q]+7,F if sg>0 else F[:,::-1],q,rang)
        P=np.stack([np.c_[f,np.full(len(f),-t/2)],np.c_[f,np.full(len(f),t/2)]]); s.tor(P,q,rang)
        s.yuz([(-.045,h*.18,t/2+.004),(.045,h*.18,t/2+.004),(.045,h*.52,t/2+.004),(-.045,h*.52,t/2+.004)],'panjara',rang=.12)
    def ravoq_y(s,x,w,hs,ko): x=np.abs(np.asarray(x,float))/w; return hs+ko*(.80*np.sqrt(np.clip(1-x**2,0,1))+.20*(1-x)) # nayza uchli ravoq chizig'i: yarim eni w, pasti hs, ko'tarilishi ko
    def ravoqli(s,W,H,w,hs,ko,z,ch,q,n=8,past=0.,qi='gisht',rang=1.,ichi=1,tesk=0): # ravoq o'yilgan tik devor: W x H, ichki yuzi ch chuqurlikda
        th=np.linspace(0,np.pi/2,n+1); x=np.r_[-np.cos(th[:-1]),[0],np.cos(th[:-1])[::-1]]*w; y=s.ravoq_y(x,w,hs,ko); g=J([x,y]).T; tp=np.c_[x*W/2/w,np.full(len(x),H)]
        k=lambda A,B:s.tor(J([np.c_[A,np.full(len(A),z)],np.c_[B,np.full(len(B),z)]]),q,rang,N=np.broadcast_to([0.,0.,-1. if tesk else 1.],(2,len(A),3)),uv=J([[(p[0]/OLCH[q]+9,-p[1]/OLCH[q]+9-s.t[1]/OLCH[q]) for p in L] for L in(A,B)])) # yuzasi: UV tekislikda
        if tesk: k(g[::-1],tp[::-1])
        else: k(g,tp)
        for e in(-1,1):
            a=J([[-W/2,past],[-w,past]]) if e<0 else J([[w,past],[W/2,past]]); b=J([[-W/2,hs],[-w,hs]]) if e<0 else J([[w,hs],[W/2,hs]]); c=J([[-W/2,hs],[-w,hs]]); 
            if tesk: a,b=a[::-1],b[::-1]
            k(a,b); t=J([[-W/2,hs],[-w,hs]] if e<0 else [[w,hs],[W/2,hs]]); u=J([[-W/2,H],[-W/2,H]] if e<0 else [[W/2,H],[W/2,H]])
            if tesk: t,u=t[::-1],u[::-1]
            k(t,u)
        if ichi: L=np.r_[[[-w,past]],g,[[w,past]]]; zi=z+ch if tesk else z-ch; A,B=np.c_[L,np.full(len(L),z)],np.c_[L,np.full(len(L),zi)]; s.tor(J([B,A]) if not tesk else J([A,B]),qi,rang)
        return g
    def gumbaz(s,R,h,n=32,q='gumbaz',qov=24,kk=.035,uz=0,rang=1.): # qovurg'ali firuza gumbaz, uchida qubba
        t=np.linspace(0,1,12 if not uz else 6); pr=[(R*1.04*(np.cos(t_*np.pi/2)**.78)*(1+.07*np.sin(np.pi*min(1,t_*2.4))),h*.92*np.sin(t_*np.pi/2)**.92+h*.08*t_**6) for t_ in t]; pr[-1]=(.02,h); s.chark(pr,q,n,rang,qir=None if uz else (lambda th,u:1+kk*(np.abs(np.cos(th*qov/2))-.5)*np.sin(np.pi*np.clip(u*1.05,0,1))**.5))
        if not uz:
            with s.joy(0,h-.05,0): b=R/5.; s.chark([(.12*b,0),(.3*b,.2*b),(.34*b,.42*b),(.12*b,.7*b),(.2*b,.95*b),(.1*b,1.15*b),(.04*b,1.3*b),(.015,1.9*b)],'temir',8,rang=(2.6,2.1,1.15))
    # ---- buyumlar
    def kuza(s,b=1.,q='sopol',rang=None,dasta=2,xil=None):
        rang=J([rr.uniform(.82,1.08)]*3) if rang is None else rang; x=rr.integers(3) if xil is None else xil
        p=[[(.10,0),(.12,.02),(.2,.12),(.28,.28),(.29,.42),(.22,.56),(.12,.66),(.095,.74),(.13,.82),(.15,.84),(.12,.845),(.075,.74),(.03,.6)],[(.13,0),(.15,.02),(.24,.2),(.33,.42),(.34,.58),(.27,.74),(.17,.82),(.19,.89),(.21,.9),(.17,.905),(.12,.8),(.03,.6)],[(.11,0),(.13,.02),(.17,.1),(.24,.2),(.25,.32),(.16,.46),(.075,.6),(.06,.78),(.095,.9),(.085,.905),(.03,.8)]][x]
        s.chark([(r*b,y*b) for r,y in (p[::2]+p[-1:] if SIF==2 else p)],q,12,rang,m=.8)
        for k in range(dasta if x!=1 and SIF<2 else 0):
            t=np.linspace(0,1,5); e=1-2*k; r0,r1,y0,y1=((.10,.27,.76,.47) if x==0 else (.07,.24,.8,.36)); c=J([[(r0+(r1-r0)*u+.12*np.sin(np.pi*u)),y0+(y1-y0)*u+.05*np.sin(np.pi*u),0] for u in t])*b*[e,1,1]
            for i in range(4): s.gola(c[i],c[i+1],.018*b,n=4,q=q,uch=0,rang=rang)
    def qop(s,b=1.,rang=(.86,.72,.52),yot=0): # bug'doy qopi
        g=rr.random(3)*9
        with s.joy(0,.24*b if yot else 0,0,rr.random()*6,np.pi/2 if yot else rr.uniform(-.08,.08)):
            s.chark([(.02,.0),(.24*b,.02),(.3*b,.14*b),(.31*b,.36*b),(.27*b,.58*b),(.15*b,.72*b),(.06*b,.77*b),(.07*b,.8*b),(.13*b,.9*b),(.03*b,.88*b)],'boz',10,rang,m=.5,qir=lambda th,u:1+.06*np.sin(3*th+g[0]+u*4)+.05*np.sin(5*th+g[1])*np.sin(np.pi*u)); s.chark([(.075*b,.755*b),(.085*b,.78*b),(.075*b,.8*b)],'somon',6,.7)
    def savat(s,b=1.,meva=None): # to'qilgan savat, ichida meva yoki don
        s.chark([(.2*b,0),(.22*b,.02*b),(.27*b,.12*b),(.3*b,.24*b),(.325*b,.27*b),(.32*b,.3*b),(.28*b,.29*b),(.24*b,.2*b),(.01,.19*b)],'somon',12,(.86,.74,.58),m=.35)
        meva=meva or ['don','anor','olma','kovun','quruq'][rr.integers(5)]
        if meva in('don','quruq'): s.chark([(.27*b,.24*b),(.22*b,.29*b),(.12*b,.34*b),(.01,.36*b)],'tom',10,(1.25,1.05,.62) if meva=='don' else (.75,.45,.32),m=.5); return
        R,n,c={'anor':(.052,13,(.95,.34,.27)),'olma':(.047,14,(.9,.62,.3)),'kovun':(.095,6,(1.3,1.1,.55))}[meva]
        if SIF==2: s.chark([(.27*b,.24*b),(.2*b,.33*b),(.01,.37*b)],'sopol',8,J(c)*.9,m=.5); return # uzoqdan: bitta uyum
        for i in range(n):
            a=i*2.4; q=(.24-R*.8)*np.sqrt((i+.4)/n)*b; s.shar((np.sin(a)*q,(.25+.09*(1-i/n)+R*.3)*b,np.cos(a)*q),R*b*rr.uniform(.9,1.1),'sopol',J(c)*rr.uniform(.8,1.1),(1,1,1) if meva!='kovun' else (1,.86,1.35))
    def shar(s,c,R,q,rang=1.,sh=(1,1,1)): V,F=IKO0 if SIF else IKO; v=V*R*J(sh); s.soch(v+J(c,float),nrm(V/J(sh)),V[:,[0,1]]*.12+.5,F,q,rang)
    def otin(s,w=2.2,d=.7,h=1.05,r=.085): # taxlangan o'tin
        k=0
        for j in range(int(h/(1.72*r))):
            for i in range(int(w/(2*r))-j%2):
                R=r*rr.uniform(.72,1.05); x=-w/2+r+(j%2)*r+i*2*r; y=r+j*1.72*r; e=rr.uniform(-.07,.07); s.gola((x,y,-d/2+e),(x+rr.uniform(-.02,.02),y,d/2+e),R,R*rr.uniform(.85,1.),n=6,uch=2 if j<int(h/(1.72*r))-1 else 3,rang=J([1.08,1.,.92])*rr.uniform(.75,1.1),m=.7)
    def xirmon(s,b=1.): # somon g'arami: notekis, tepasida qoziq
        g=rr.random(4)*9; s.chark([(1.42*b,-.6),(1.5*b,0),(1.72*b,.45*b),(1.74*b,1.*b),(1.5*b,1.6*b),(1.05*b,2.2*b),(.5*b,2.72*b),(.12*b,2.98*b),(.02,3.02*b)],'somon',18,(1.06,1.,.86),qir=lambda th,u:1+.05*np.sin(3*th+g[0]+5*u)+.035*np.sin(7*th+g[1]-9*u)+.02*np.sin(13*th+g[2]+17*u))
        s.gola((.05,2.6*b,0),(.0,3.45*b,.04),.045*b,.03*b,n=5)
    def mato(s,w,h,q='boz',rang=1.,tol=.05,n=6,m=None): # arqonga ilingan mato: burma-burma
        s.aov=.25; u=np.linspace(-w/2,w/2,n+1); v=J([-h,-h*.6,-h*.25,-.03,0,-.12,-h*.5]); zz=J([1.,.7,.35,.1,0,-.25,-.6]); f=rr.random()*6; P=J([[(x,y+.03*np.sin(x*5+f)*(-y),tol*np.sin(x*9+f)*abs(z)*1.0+(.03 if i<4 else -.03 if i>4 else .0)) for x in u] for i,(y,z) in enumerate(zip(v,zz))]); s.tor(P,q,rang,m=m); s.tor(P[:,::-1],q,J(rang)*.92,m=m); s.aov=1.
    def dor(s,w): # kir yoyilgan arqon
        for e in(-1,1): s.gola((e*w/2,-.5,0),(e*w/2+rr.uniform(-.04,.04),2.05,rr.uniform(-.05,.05)),.05,.04,n=6,uch=2)
        t=np.linspace(0,1,7); c=np.c_[(t-.5)*w,1.98-.16*np.sin(np.pi*t),t*0]
        for i in range(6): s.gola(c[i],c[i+1],.009,n=3,q='somon',uch=0,rang=.8)
        u=-w/2+.35
        while u<w/2-.6:
            e=rr.uniform(.5,1.05)
            with s.joy(u+e/2,1.98-.16*np.sin(np.pi*(u+e/2+w/2)/w)+.01,0): q=['boz','boz','adras','boz','gilam'][rr.integers(5)]; s.mato(e,rr.uniform(.7,1.2),q,J([[1,.97,.9],[.62,.72,.86],[.95,.95,.95],[.93,.62,.5],[.9,.9,.9]][rr.integers(5)]) if q=='boz' else .95)
            u+=e+rr.uniform(.12,.4)
    def tandir(s): # loy supadagi tandir: og'zi qurum
        with s.joy(0,-.6,0): s.tana(1.75,1.5,1.32,'loy',qad=.9,par=.02,T=.2,past=0.,nois=.06,R=.16)
        with s.joy(0,.7,0): s.chark([(.6,0),(.66,.18),(.62,.46),(.44,.72),(.38,.76),(.33,.74),(.36,.55),(.4,.2),(.01,.05)],'loy',14,1.,m=1.4); s.chark([(.345,.70),(.37,.5),(.36,.3),(.02,.28)][::-1],'loy',12,.16)
        with s.joy(.55,.72,.45): s.kuza(.5,xil=1)
    def sori(s,w=2.6,d=2.2): # so'ri: panjarali to'shak, gilam va yostiqlar
        for x in(-1,1):
            for z in(-1,1):
                with s.joy(x*(w/2-.08),0,z*(d/2-.08)): s.chark([(.07,0),(.085,.05),(.05,.12),(.08,.24),(.06,.34),(.075,.4),(.05,.5),(.06,.78),(.075,.82),(.02,.9)],'yog',8,.9)
        with s.joy(0,.36,0): s.blok(w,.12,d,'yog',.015,.9)
        with s.joy(0,.48,0): s.blok(w-.14,.05,d-.14,'gilam',.02,.95)
        for z,l,a in((-d/2+.06,w-.2,0),):
            for y in(.6,.76): s.gola((-l/2,y,z),(l/2,y,z),.022,n=5,uch=0)
            for x in np.linspace(-l/2,l/2,9): s.gola((x,.48,z),(x,.78,z),.014,n=4,uch=0)
        for x in(-.7,.1,.8):
            with s.joy(x*w/2.6,.52,-d/2+.36,rr.uniform(-.2,.2),-.5): s.blok(.62,.34,.17,['adras','gilam','boz'][rr.integers(3)],.07,.95,past=1)
        with s.joy(.1,.53,.35): s.blok(.8,.05,.55,'oyma',.01,m=.5); 
        with s.joy(.0,.58,.35): s.kuza(.3,xil=2)
        for x in(.26,-.2):
            with s.joy(x,.58,.42): s.chark([(.03,0),(.05,.03),(.06,.06),(.055,.062),(.02,.02)],'koshin',8,1.2,m=.3)
    def chorpoya(s): 
        for x in(-.95,.95):
            for z in(-.28,.28): s.gola((x,0,z),(x*.97,.42,z*.95),.045,.035,n=6)
        with s.joy(0,.4,0): s.blok(2.1,.07,.7,'taxta',.012)
        with s.joy(0,.47,0): s.blok(1.6,.03,.62,'gilam',.01,.9)
    def quduq(s): # g'isht og'izli quduq, chig'iriq va chelak
        s.chark([(1.06,-1.),(1.04,.02),(.98,.06),(.97,.74),(1.04,.78),(1.05,.9),(1.0,.94),(.76,.94),(.72,.88),(.72,-.2),(.01,-.22)],'gisht',18,m=1.6); 
        with s.joy(0,.0,0): s.chark([(1.55,-.4),(1.52,.1),(1.46,.13),(1.0,.14)],'tosh',14)
        for e in(-1,1): s.gola((e*1.02,0,0),(e*.98,2.15,0),.085,.07,n=7,rang=.9); s.gola((e*.98,1.98,0),(e*.6,2.32,0),.045,n=5)
        s.gola((-1.25,1.72,0),(1.3,1.72,0),.085,n=8); s.gola((1.28,1.72,0),(1.28,1.38,.0),.03,n=5); s.gola((1.26,1.4,0),(1.55,1.4,0),.03,n=5); s.gola((-1.3,2.3,0),(1.3,2.3,0),.07,n=6)
        for u in(-.25,-.17,-.09,.0): s.chark([(.09,-.03),(.105,0),(.09,.03)],'somon',8,.7) if 0 else s.gola((u,1.72,0),(u+.07,1.72,0),.105,n=8,q='somon',rang=.75)
        s.gola((.05,1.66,.09),(.05,1.18,.09),.012,n=3,q='somon',uch=0,rang=.7)
        with s.joy(.05,.9,.09): s.chark([(.12,0),(.14,.02),(.165,.26),(.15,.27),(.125,.05),(.01,.04)],'taxta',10,.85,m=.7)
        for e in(-1,1): s.gola((.05,1.2,.09),(.05+e*.155,1.15,.09),.01,n=3,q='temir',uch=0)
        for e in(-1,1): s.tor([[(-1.35,1.98,e*.95),(1.35,1.98,e*.95)][::e],[(-1.35,2.42,0),(1.35,2.42,0)][::e]],'taxta',.95,buk=1); s.tor([[(-1.35,1.95,e*.95),(1.35,1.95,e*.95)][::-e],[(-1.35,2.39,0),(1.35,2.39,0)][::-e]],'taxta',.7,buk=1)
    def gildirak(s,R=.95,k=14,en=.09): # arava g'ildiragi: o'qi x bo'ylab
        n=20; th=np.linspace(0,2*np.pi,n+1)[::-1]; o=J([np.zeros(n+1),np.cos(th),np.sin(th)]).T; P=J([[o_*r+[x,0,0] for o_ in o] for x,r in((-en/2,R-.13),(-en/2,R),(en/2,R),(en/2,R-.13),(-en/2,R-.13))]); s.tor(P,'yog',.92,sil=1,m=.7)
        for i in range(k): a=i/k*2*np.pi; c=J([0,np.cos(a),np.sin(a)]); s.gola(c*.12,c*(R-.1),.032,.026,n=5,uch=0,rang=.95)
        s.gola((-en*1.6,0,0),(en*1.6,0,0),.15,.13,n=9,rang=.9); s.gola((-en*2.6,0,0),(en*2.6,0,0),.05,n=6,q='temir')
    def arava(s,yuk=1): # O'rta Osiyo aravasi: ikkita baland g'ildirak, shotilari +z ga
        for e in(-1,1):
            with s.joy(e*.98,.98,0): s.gildirak(.98)
            s.gola((e*.42,1.2,-1.5),(e*.4,.98,3.1),.055,.04,n=7,egri=.03)
        s.gola((-1.1,.98,0),(1.1,.98,0),.07,n=7)
        with s.joy(0,1.17,-.15,0,.045): s.blok(1.45,.06,2.5,'taxta',.01)
        for z in np.linspace(-1.35,1.05,5): s.gola((-.72,1.16-.045*z,z),(.72,1.16-.045*z,z),.035,n=5)
        for e in(-1,1):
            for z in np.linspace(-1.3,.95,6): s.gola((e*.7,1.2-.045*z,z),(e*.78,1.72-.045*z,z),.022,n=5)
            s.gola((e*.78,1.76,-1.4),(e*.78,1.66,1.05),.03,n=5); s.gola((e*.74,1.5,-1.4),(e*.74,1.4,1.05),.02,n=5)
        s.gola((-.45,.95,2.75),(.45,.95,2.75),.04,n=6)
        if yuk:
            for x,z in((-.35,-.8),(.32,-.75),(-.3,-.1),(.36,0.)):
                with s.joy(x,1.22,z): s.qop(.95)
            with s.joy(.0,1.78,-.55): s.qop(.85,yot=1)
    def soyabon(s,w,d,h,q='adras',old=1.5,orqa=None,uz=0,rang=1.): # salqi mato soyabon, oldi hoshiyali. old/orqa z
        s.aov=.4; orqa=-d/2 if orqa is None else orqa; n,k=8,5; u=np.linspace(-1,1,n+1); v=np.linspace(0,1,k+1); y0,y1=h,h+.42; P=J([[(x*w/2,y0+(y1-y0)*t-.13*np.sin(np.pi*t)*(1-x**4)-.05*(1-x*x)*(1-t),old+(orqa-old)*t) for x in u] for t in v]); s.tor(P,q,rang); s.tor(P[:,::-1]-[0,.015,0],q,J(rang)*.72)
        nn=14; u=np.linspace(-1,1,nn+1); et=J([[(x*w/2,(y0-.05*(1-x*x))-.24-.06*abs(np.sin(i*np.pi/2)),old+.05) for i,x in enumerate(u)],[(x*w/2,y0-.05*(1-x*x),old+.01) for x in u]]); s.tor(et,q,J(rang)*.95); s.tor(et[:,::-1]-[0,0,.012],q,J(rang)*.7); s.aov=1.
    def chiroq(s): # devordagi temir fonus: yelkasi yog'och, ichida alanga
        with s.joy(0,-.32,.03): s.blok(.12,1.25,.07,'yog',.015,.85)
        s.gola((0,.78,.04),(0,.78,.82),.035,.028,n=6); s.gola((0,.32,.05),(0,.75,.5),.026,n=5); s.gola((0,.77,.72),(0,.6,.72),.008,n=4,q='temir',uch=0)
        with s.joy(0,.14,.72):
            s.chark([(.13,0),(.15,.02),(.15,.05),(.12,.06)],'temir',6); s.chark([(.165,.36),(.15,.4),(.07,.47),(.03,.49),(.04,.52),(.01,.54)],'temir',6); 
            for i in range(6): a=i/6*2*np.pi; s.gola((np.sin(a)*.128,.05,np.cos(a)*.128),(np.sin(a)*.15,.37,np.cos(a)*.15),.01,n=4,q='temir',uch=0)
            V=J([(np.sin(a)*r,y,np.cos(a)*r) for y,r in((.07,.10),(.36,.118)) for a in np.linspace(0,2*np.pi,7)]); i=np.arange(6); s.soch(V,nrm(V*[1,0,1]),np.full((14,2),.4),np.r_[np.c_[i,i+1,i+8],np.c_[i,i+8,i+7]],None,(1.,0,0)) # rangi (1,0,0): fonus oynasi (bino.gdshader)
def ikos():
    p=(1+5**.5)/2; v=nrm(J([(-1,p,0),(1,p,0),(-1,-p,0),(1,-p,0),(0,-1,p),(0,1,p),(0,-1,-p),(0,1,-p),(p,0,-1),(p,0,1),(-p,0,-1),(-p,0,1)],float)); f=J([(0,11,5),(0,5,1),(0,1,7),(0,7,10),(0,10,11),(1,5,9),(5,11,4),(11,10,2),(10,7,6),(7,1,8),(3,9,4),(3,4,2),(3,2,6),(3,6,8),(3,8,9),(4,9,5),(2,4,11),(6,2,10),(8,6,7),(9,8,1)])
    V=list(v); F=[]; M={}
    def o(a,b):
        k=(min(a,b),max(a,b))
        if k not in M: M[k]=len(V); V.append(nrm(V[a]+V[b]))
        return M[k]
    for a,b,c in f: x,y,z=o(a,b),o(b,c),o(c,a); F+=[(a,x,z),(b,y,x),(c,z,y),(x,y,z)]
    return J(V),J(F),v,f
IKO=ikos(); IKO0=IKO[2:]; IKO=IKO[:2] # 80 va 20 yoqli
# ---- soya burchaklari: Cycles AO, nuqtalarga
def pishir(V,F,N,masofa=2.6,namuna=48,yer=True):
    import bpy
    bpy.ops.wm.read_factory_settings(use_empty=True); sc=bpy.context.scene; sc.render.engine='CYCLES'; sc.cycles.device='CPU'; sc.cycles.samples=namuna; sc.cycles.use_denoising=False; w=bpy.data.worlds.new('w'); sc.world=w; w.light_settings.distance=masofa
    v=V[:,[0,2,1]]*[1,-1,1]; m=bpy.data.meshes.new('m'); m.from_pydata(v.tolist(),[],F.tolist()); m.update(); o=bpy.data.objects.new('m',m); sc.collection.objects.link(o); m.shade_smooth(); m.normals_split_custom_set_from_vertices((N[:,[0,2,1]]*[1,-1,1]).tolist())
    if yer: r=float(np.abs(v).max())*2+20; g=bpy.data.meshes.new('g'); g.from_pydata([(-r,-r,0),(r,-r,0),(r,r,0),(-r,r,0)],[],[(0,1,2,3)]); sc.collection.objects.link(bpy.data.objects.new('g',g))
    m.materials.append(bpy.data.materials.new('x')); a=m.color_attributes.new('ao','FLOAT_COLOR','POINT'); m.color_attributes.active_color=a; bpy.context.view_layer.objects.active=o; o.select_set(True); sc.render.bake.target='VERTEX_COLORS'; bpy.ops.object.bake(type='AO'); q=np.zeros(len(V)*4,'f4'); m.color_attributes['ao'].data.foreach_get('color',q); return q.reshape(-1,4)[:,0]
def ixcham(V,N,T,F,C,xato=.035): # MESHOPT=<libmeshoptimizer.so>: o'rta modelda 3,5 sm dan kam o'zgartiradigan uchburchaklar qo'shiladi
    f4=lambda a:np.ascontiguousarray(a,'<f4'); K=np.round(np.c_[V,N,T,C[:,:4]],4); _,i,g=np.unique(K,axis=0,return_index=True,return_inverse=True); V,N,T,C=V[i],N[i],T[i],C[i]; F=np.ascontiguousarray(g.ravel()[F],'<u4'); F=F[(F[:,0]!=F[:,1])&(F[:,1]!=F[:,2])&(F[:,0]!=F[:,2])]; F=np.ascontiguousarray(F)
    m=ctypes.CDLL(os.path.abspath(os.environ['MESHOPT'])); m.meshopt_simplifyWithAttributes.restype=ctypes.c_size_t; Z=ctypes.c_size_t; p=lambda a:a.ctypes.data_as(ctypes.c_void_p); d=np.zeros(F.size,'<u4'); a=f4(np.c_[N,T,C[:,:3]]); w=f4([.06]*3+[.05]*2+[.08]*3); q=f4(V)
    r=m.meshopt_simplifyWithAttributes(p(d),p(F),Z(F.size),p(q),Z(len(q)),Z(12),p(a),Z(32),p(w),Z(8),None,Z(F.size//10*3//3*3),ctypes.c_float(xato),ctypes.c_uint(4),None); u,F=np.unique(d[:r],return_inverse=True); return V[u],N[u],T[u],F.reshape(-1,3),C[u]
def yoz(nom,s,ao=1.,masofa=2.6,yer=True,namuna=48):
    k=0; o=[[] for _ in range(5)]
    for l in s.L:
        for i in range(5): o[i].append(l[i]+k if i==3 else l[i])
        k+=len(l[0])
    V,N,T,F,C=(np.vstack(x) for x in o); N=nrm(N); C=C.copy(); e=C[:,3]>.99
    if ao: a=pishir(V,F,N,masofa,namuna,yer); a=.30+.70*np.clip(a,0,1)**1.1; k=ao*C[:,4]; C[~e,:3]*=(1-k+k*a)[~e,None]
    C[~e,:3]=C[~e,:3]*.5 # rang 0..2 oralig'i 8 bitga sig'adi: shaderda ikkilanadi
    if nom.endswith('_orta') and os.environ.get('MESHOPT'): V,N,T,F,C=ixcham(V,N,T,F,C)
    ch=[(V,'VEC3','POSITION'),(N,'VEC3','NORMAL'),(C[:,:4].clip(0,1),'VEC4','COLOR_0'),(T,'VEC2','TEXCOORD_0')]; b=b'';vw=[];ac=[];at={}
    for d,t,k in ch:
        d=d.astype('<f4'); a={'bufferView':len(vw),'componentType':5126,'count':len(d),'type':t}
        if k=='POSITION': a.update(min=d.min(0).tolist(),max=d.max(0).tolist())
        at[k]=len(ac);ac.append(a);r=d.tobytes();vw.append({'buffer':0,'byteOffset':len(b),'byteLength':len(r)});b+=r
    r=F.astype('<u4').tobytes();ac.append({'bufferView':len(vw),'componentType':5125,'count':F.size,'type':'SCALAR'});vw.append({'buffer':0,'byteOffset':len(b),'byteLength':len(r)});b+=r
    j=json.dumps({'asset':{'version':'2.0'},'scene':0,'scenes':[{'nodes':[0]}],'nodes':[{'mesh':0,'name':nom}],'meshes':[{'name':nom,'primitives':[{'attributes':at,'indices':len(ac)-1}]}],'buffers':[{'byteLength':len(b)}],'bufferViews':vw,'accessors':ac}).encode(); j+=b' '*(-len(j)%4)
    open(f'model/{nom}.glb','wb').write(struct.pack('<4sIIII',b'glTF',2,28+len(j)+len(b),len(j),0x4E4F534A)+j+struct.pack('<II',len(b),0x004E4942)+b); print(f'{nom}: {len(F)} uchburchak, {len(V)} nuqta',V.min(0).round(2),V.max(0).round(2),flush=True)
