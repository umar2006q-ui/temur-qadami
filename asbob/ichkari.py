"""Qal'a ichi va daryo bo'yi (qala.py, shimol.py va tabiat.py dan KEYIN, bir marta): python3 asbob/ichkari.py
model/{shahar,qala,xitoy,rus}.glb dan yopiq darvoza taxtasi olinadi (tabaqasi alohida: kod/dunyo.gd), model/{fasad0..2,fasadx,fasadr,rasta,hauz,kema,chigir,chigir_g,kir}.glb,
malumot/ichkari.json (buyum, daraxt, odam yuradigan nuqtalar), malumot/tosiq.json ga ichkaridagi uylar qo'shiladi. Darvoza +z da"""
import ast,json,struct,numpy as np
from scipy.sparse.csgraph import connected_components
def ol(f,*nom):
    t=open(f).read(); return '\n'.join(ast.get_source_segment(t,n) for n in ast.parse(t).body if getattr(n,'name','') in nom)
def glb(f):
    b=open(f,'rb').read(); n=struct.unpack('<I',b[12:16])[0]; j=json.loads(b[20:20+n]); d=b[28+n:]; p=j['meshes'][0]['primitives'][0]
    def a(i): q=j['accessors'][i]; w={'VEC2':2,'VEC3':3,'VEC4':4,'SCALAR':1}[q['type']]; return np.frombuffer(d,{5126:'<f4',5125:'<u4'}[q['componentType']],q['count']*w,j['bufferViews'][q['bufferView']]['byteOffset']).reshape(-1,w)
    return {k:a(i) for k,i in p['attributes'].items()},a(p['indices']).reshape(-1,3)
rng=np.random.default_rng(21); T0=(np.zeros((3,3)),np.zeros((3,3)),np.zeros((3,2)),np.array([[0,1,2]]))
exec(ol('asbob/jangchi.py','yoz')); G=dict(np=np,r=rng,rav=T0,gum=T0,uy=[T0]*3,yoz=yoz)
exec(ol('asbob/qala.py','Q','birlash','devor','darvoza','uycha','otov','tomx','saroy','xitoy','shahar','kuza','otin','yog','soyabon','dor'),G); Q,kuza,yog=G['Q'],G['kuza'],G['yog']
# ---- ichkaridagi uylar: o'sha tasodif bilan qayta joylanadi
UY=[]; e0,e1=G['uycha'],G['saroy']
def u_(s,x,z,w,d,h,a,i,uz,y0=0.): UY.append((x,z,w,d,h,a)) if uz else 0; e0(s,x,z,w,d,h,a,i,uz,y0)
def s_(s,x,z,w,d,h,q,uz,a=0.,y=0.,i=18): UY.append((x,z,w,d,h,a)) if y==0 and w<8 and abs(z)<38 else 0; e1(s,x,z,w,d,h,q,uz,a,y,i)
G.update(uycha=u_,saroy=s_); JOY={}
for t in('shahar','qala','xitoy'): UY.clear(); s=G['shahar'](t,0); JOY[t]=(list(UY),s.K)
import re
src=open('asbob/shimol.py').read(); R=dict(np=np,r=np.random.default_rng(7),rav=T0,gum=T0,uy=[T0]*3,yoz=yoz); exec(ol('asbob/qala.py','Q','birlash','tomx','kuza','otin','yog'),R)
exec(re.search(r'^XODA,.*$',src,re.M)[0],R); exec(re.search(r'^XM=.*$',src,re.M)[0] if re.search(r'^XM=.*$',src,re.M) else 'XM=5.12',R)
nomlar=[n.name for n in ast.parse(src).body if isinstance(n,ast.FunctionDef)]; exec(ol('asbob/shimol.py',*nomlar),R); R.update(CH1=T0,CH2=T0,OM1=T0,OM2=T0); UY.clear(); i0=R['izba']
def i_(s,x,z,a,uz,w=0,d=0,h=0,som=None): UY.append((x,z,w,d,h,a)) if uz else 0; i0(s,x,z,a,uz,w,d,h,som)
R['izba']=i_; s=R['rus'](0); JOY['rus']=(list(UY),s.K); R['izba']=i0
v=R['birlash'](s.L)[0]; from scipy.spatial import cKDTree; m=(cKDTree(glb('model/rus.glb')[0]['POSITION']).query(v)[0]<.03).mean(); print('rus mosligi',m); assert m>.95
def qirq(V,F,z,w): # rus darvozasi ichidan yog'och devor o'tib ketgan: |x|<w bo'lagi kesib olinadi
    N=list(V); A=[V[k].astype(float) for k in N]; P=A[N.index('POSITION')]; T=P[F]; b=(np.abs(T[...,2]-z)<4.4).all(1)&(T[...,1]<8.7).all(1)&(T[...,0].min(1)<w)&(T[...,0].max(1)>-w); L=[]
    for f in F[b]:
        poly=[[a[i] for a in A] for i in f]
        for s in(-1,1): # tashqi bo'laklari qoladi
            o=[]
            for k in range(3):
                p,q=poly[k],poly[(k+1)%3]; dp,dq=p[N.index('POSITION')][0]*s-w,q[N.index('POSITION')][0]*s-w
                if dp>=0: o.append(p)
                if (dp>=0)!=(dq>=0): e=dp/(dp-dq); o.append([x+(y-x)*e for x,y in zip(p,q)])
            L+=[(o[0],o[k],o[k+1]) for k in range(1,len(o)-1)]
    n=len(P); A=[np.r_[a,np.array([[v[i] for v in t_] for t_ in L]).reshape(-1,a.shape[1])] if L else a for i,a in enumerate(A)]; return dict(zip(N,A)),np.r_[F[~b],np.arange(len(L)*3).reshape(-1,3)+n]
# ---- darvoza taxtasi va tor ravoq olinadi, to'siqlar to'ldiriladi
D=dict(shahar=(47.44,3.95,9.4),qala=(30.35,3.24,7.71),xitoy=(41.23,4.4,6.6),rus=(45.58,2.6,5.8)) # taxta z, yarim eni, balandligi
TOS=json.load(open('malumot/tosiq.json'))
for t,(z,w,h) in D.items():
    V,F=glb(f'model/{t}.glb'); P=V['POSITION'][F]; C=V['TEXCOORD_0'][F].mean(1); k=(np.abs(P[...,0])<w+.08).all(1)&(np.abs(P[...,2]-z)<.26).all(1)&(P[...,1]<h+.1).all(1)
    if t in('shahar','qala'): i=(C[:,0]*4).astype(int)+(C[:,1]*4).astype(int)*4; k|=np.isin(i,(11,12))&(np.abs(P[...,0])<6).all(1)&(P[...,2]>z-2).all(1)&(P[...,2]<z+7).all(1)
    print(t,'olindi',k.sum(),'uy',len(JOY[t][0])); 
    if k.any():
        F=F[~k]
        if t=='rus': V,F=qirq(V,F,46.98,2.49)
        q,f=np.unique(F,return_inverse=True); c=V['COLOR_0'][q]; p=V['TEXCOORD_1'][q]; yoz(t,(V['POSITION'][q],V['NORMAL'][q],V['TEXCOORD_0'][q],f.reshape(-1,3),p[:,0],np.c_[c[:,:3],p[:,1]]))
    if t=='rus': JOY[t]=(JOY[t][0],[o for k in JOY[t][1] for o in ([k] if not(abs(k[1]-46.98)<.1 and abs(k[0])-k[2]<2.4) else [] if k[2]<1 else [[np.sign(k[0])*(abs(k[0])+k[2]+2.5)/2,k[1],(abs(k[0])+k[2]-2.5)/2,*k[3:]]])])
    TOS[t]=[o for o in JOY[t][1] if not(abs(o[0])<.1 and abs(o[1]-z)<.1)]; TOS[t+'_eshik']=[[0.,z,w,1.2,0.,h]] # qalin: yeldirgan ot bir kadrda 0.9 m o'tadi
# ---- buyumlar
def sf(): return Q()
B={}
def eshik(s,x,en=1.25,b=2.15): s.quti(x,.05,en,.1,b,0,0,5,None,2.4); s.quti(x,.1,en+.42,.24,.2,b,0,5,5,3.); [s.quti(x+q*(en/2+.09),.1,.18,.22,b,0,0,5,5,3.) for q in(-1,1)]; s.quti(x,.35,en+.5,.6,.16,-.06,0,1,1,2.)
def deraza(s,x,y=1.25,w=.85,h=1.05): s.quti(x,.03,w,.08,h,y,0,5,5,2.); s.quti(x,.09,w+.24,.2,.1,y-.1,0,5,5,3.); s.quti(x,.09,w+.24,.2,.12,y+h,0,5,5,3.); [s.quti(x+q*w/6,.09,.05,.05,h,y,0,5,None,2.) for q in(-2,-1,0,1,2)]
def tosin(s,y=2.72): [s.quti(u,.22,.15,.44,.15,y,0,5,5,3.) for u in np.arange(-2.1,2.2,.7)]
s=sf(); eshik(s,0); deraza(s,-1.65); deraza(s,1.65); tosin(s); B['fasad0']=s
s=sf(); eshik(s,-.7); deraza(s,1.3); [s.quti(e*2.05,1.75,.17,.17,2.6,-.15,0,5,None,3.) for e in(-1,1)]; s.quti(0,1.75,4.5,.18,.18,2.4,0,5,5,3.); s.p([[[-2.35,2.55,2.05],[2.35,2.55,2.05],[2.35,2.85,0],[-2.35,2.85,0]],[[2.35,2.48,2.05],[-2.35,2.48,2.05],[-2.35,2.78,0],[2.35,2.78,0]]],20,3.); s.quti(1.2,.95,1.7,1.5,.42,-.1,0,0,22,3.); kuza(s,-1.7,.35,.9); B['fasad1']=s
s=sf(); eshik(s,.8,1.5,2.35); deraza(s,-1.2,1.1,1.5,1.3); tosin(s,2.75); s.quti(-1.2,.45,1.9,.6,.45,-.1,0,0,3,3.); kuza(s,-1.85,.95,.8); kuza(s,-1.4,1.05,.6); B['fasad2']=s
s=sf(); [deraza(s,e*1.45,1.45,.8,.95) for e in(-1,1)]; tosin(s); s.quti(0,.05,4.3,.12,.1,2.6,0,5,5,3.); B['fasadd']=s
s=sf(); s.quti(0,.06,1.7,.12,2.2,.1,0,18,18,2.4); s.quti(0,.5,2.4,1.,.18,-.08,0,17,17,2.); [s.quti(e*1.55,.07,1.,.1,1.05,1.05,0,18,18,1.6) for e in(-1,1)]; [s.quti(e*1.0,.16,.2,.24,2.5,0,0,19,19,3.) for e in(-1,1)]; s.quti(0,.18,2.6,.26,.24,2.3,0,18,18,3.); [s.dum(e*1.0,.55,[(.05,1.62),(.2,1.72),(.24,1.9),(.2,2.08),(.05,2.16)],19,8,2.) for e in(-1,1)]; B['fasadx']=s
def rasta(s): # yarim ochiq do'kon: peshtaxta, mollar, soyabon
    s.quti(0,-.1,3.4,1.1,.78,0,0,5,5,2.4); [s.quti(e*1.75,q,.13,.13,2.5+.25*(q<0),-.1,0,5,None,3.) for e in(-1,1) for q in(-1.2,1.1)]
    s.p([[[-2.0,2.32,1.5],[2.0,2.32,1.5],[2.0,2.75,-1.4],[-2.0,2.75,-1.4]],[[2.0,2.28,1.5],[-2.0,2.28,1.5],[-2.0,2.71,-1.4],[2.0,2.71,-1.4]]],22,2.6); s.p([[[-2.,1.98,1.52],[2.,1.98,1.52],[2.,2.32,1.5],[-2.,2.32,1.5]]],22,2.6)
    for j in range(5): x=-1.35+.68*j; s.dum(x,.0,[(.22,.78),(.3,1.02),(.31,1.05),(.02,1.12)],(20,21,20,23,21)[j],9,1.2)
    s.quti(0,-1.3,3.4,.1,1.5,.5,0,22,22,2.2); s.quti(1.1,.85,.7,.5,.5,-.05,.1,20,20,1.5); kuza(s,-1.2,.85,1.1); kuza(s,-.75,.95,.8)
s=sf(); rasta(s); B['rasta']=s
def suv(s,P): s.suv=getattr(s,'suv',[])+[len(s.L)]; s.p(P,4,3.)
s=sf(); H=2.7 # hovuz: g'isht qirg'oq, zinapoya, suv
for a in range(4): q=a*np.pi/2; s.quti(np.sin(q)*(H+.35),np.cos(q)*(H+.35),2*H+1.4,.7,1.,-.6,q,1,1,3.); s.quti(np.sin(q)*(H+1.),np.cos(q)*(H+1.),2*H+2.7,.6,.7,-.55,q,1,1,3.)
suv(s,[[[-H,.22,H],[H,.22,H],[H,.22,-H],[-H,.22,-H]]]); kuza(s,H+.6,1.4,.9); s.K=[[0.,0.,H+.7,H+.7,0.,.55]]; B['hauz']=s
s=sf(); t=np.linspace(-1,1,9); kes=lambda u,i:np.array([[-1,.62+.28*u**4,0],[-.72,.16+.22*u**4,0],[0,.02+.3*u**4,0],[.72,.16+.22*u**4,0],[1,.62+.28*u**4,0]][i])*[.78*(1-abs(u)**2.6)+.03,1,1]+[0,0,2.5*u] # qayiq
P=[[kes(t[j],i),kes(t[j],i+1),kes(t[j+1],i+1),kes(t[j+1],i)] for j in range(8) for i in range(4)]; s.p([q[::-1] for q in P],5,2.); s.p([[v+[0,.05,0] for v in q] for q in P],5,2.); [s.quti(0,z,1.25,.26,.05,.46,0,5,5,2.) for z in(-1.1,.3,1.4)]; yog(s,(-.55,.72,-1.8),(.75,.66,1.5),.06); s.K=[[0.,0.,.8,2.3,0.,.7]]; B['kema']=s
s=sf(); n=12; RR=2.1 # chigir g'ildiragi: o'qi z bo'ylab, markazi 0 da
for k in range(n):
    a,b=k/n*2*np.pi,(k+1)/n*2*np.pi; p=lambda q,rr,z:(np.sin(q)*rr,np.cos(q)*rr,z)
    for z in(-.35,.35): yog(s,p(a,RR,z),p(b,RR,z),.1); yog(s,p(a,.1,z),p(a,RR+.12,z),.08)
    yog(s,p(a,RR,-.42),p(a,RR,.42),.07); L=len(s.L); kuza(s,0,0,.62); v,N,u,f=s.L[L]; c_,s__=np.cos(-a-1.2),np.sin(-a-1.2); M=np.array([[c_,s__,0],[-s__,c_,0],[0,0,1]]); s.L[L]=(v@M+np.array(p(a,RR,.0)),N@M,u,f)
yog(s,(0,0,-.8),(0,0,.8),.2); s.K=[]; B['chigir']=s
s=sf() # chigir romi, novi; g'ildirak markazi y=1.75
for z in(-.72,.72): yog(s,(-1.3,-.8,z),(0,1.85,z),.18); yog(s,(1.3,-.8,z),(0,1.85,z),.18); yog(s,(-.9,.1,z),(.9,.1,z),.12)
yog(s,(.5,3.25,-.95),(6.2,2.6,-.95),.26); [yog(s,(x,-.6,-.95),(x,2.75,-.95),.14) for x in(2.4,5.8)]; s.K=[[0.,0.,1.5,.85,0.,2.5]]; B['chigir_g']=s
s=sf(); s.quti(0,0,1.5,.8,.35,-.12,.1,1,1,2.); s.quti(.05,0,.8,.45,.1,.22,.3,22,22,1.6); G['dor'](s,-.2,-1.6,3.2); kuza(s,1.1,.2,1.); s.dum(-1.15,.1,[(.26,0),(.36,.34),(.33,.33),(.01,.2)],20,10,1.2); s.K=[]; B['kir']=s
def yozb(nom,s):
    b=getattr(s,'suv',[]); v,N,u,f=G['birlash'](s.L); w=np.clip(.62+v[:,1]*.12,0,1); c=np.c_[w,w,w]; o=np.cumsum([0]+[len(l[0]) for l in s.L])
    for i in b: c[o[i]:o[i+1]]=(0,0,1.) # suv belgisi (bino.gdshader)
    yoz(nom,(v,N,u,f,np.zeros(len(v)),np.c_[c,np.zeros(len(v))])); TOS[nom]=s.K
for k,s in B.items(): yozb(k,s)
s=R['Q'](); E,DZ,YG,XO=R['ESHIK'],R['DERAZA'],R['YOG'],R['XODA'] # rus uyi: shimol atlasida
s.quti(0,.08,1.2,.16,2.,.2,0,E,YG,2.); [s.quti(e*1.6,.05,.95,.14,.95,1.3,0,DZ,YG,.95) for e in(-1,1)]; s.quti(0,.75,2.,1.5,.3,-.05,0,YG,E,3.); s.quti(0,1.75,1.3,.6,.16,-.05,0,YG,E,3.); [s.quti(e*.9,1.35,.16,.16,2.3,.2,0,YG,None,3.) for e in(-1,1)]; s.p([[[-1.25,2.45,1.7],[1.25,2.45,1.7],[1.25,2.95,0],[-1.25,2.95,0]],[[1.25,2.4,1.7],[-1.25,2.4,1.7],[-1.25,2.9,0],[1.25,2.9,0]]],R['TAXTA'],3.); s.K=[]; yozb('fasadr',s)
# ---- qamish to'dasi: balandligi 1; rangi daraxt.png dagi bitta barg va bitta po'stloq nuqtasidan
def qamish(nom,n,en,barg):
    r=np.random.default_rng(3); V=[];N=[];U=[];F=[];S=[]
    def tasma(a,b,w0,w1,uv,s0,s1): # yassi tasma
        d=b-a; y=np.cross(d,[np.sin(q0),0,np.cos(q0)]); y/=np.linalg.norm(y); m=np.cross(y,d); m=m/np.linalg.norm(m)+[0,.6,0]; i=len(V)
        for p,w,s in((a,w0,s0),(b,w1,s1)): V.extend([p-y*w,p+y*w]); N.extend([m]*2); U.extend([uv]*2); S.extend([s]*2)
        F.extend([[i,i+1,i+3],[i,i+3,i+2]])
    ya,ti=(.0391,.6406),(.371,.242)
    for k in range(n):
        q0=r.uniform(0,6.28); a=k*2.4; R=.42*np.sqrt((k+.5)/n); o=np.array([np.sin(a)*R,-.06,np.cos(a)*R]); e=np.array([np.sin(a),0,np.cos(a)])*r.uniform(.02,.16); h=r.uniform(.62,.9); m=o+[0,h*.55,0]+e*.35; u=o+[0,h,0]+e
        tasma(o,m,en,en*.8,ya,.35,.75); tasma(m,u,en*.8,en*.4,ya,.75,1.)
        if k%2==0: tasma(u,u+e*.4+[0,.13,0],en*1.7,en*.3,ti,1.5,1.7)
        for j in range(barg): y0=r.uniform(.2,.6)*h; b=r.uniform(0,6.28); q=o+[0,y0,0]+e*.3; q0=b+1.57; w=np.array([np.sin(b),0,np.cos(b)]); t=q+w*.12+[0,.17,0]; tasma(q,t,en*.9,en*.8,ya,.6,.85); tasma(t,t+w*.15+[0,.03,0],en*.8,.0005,ya,.85,1.)
    N=np.array(N); N/=np.linalg.norm(N,axis=1,keepdims=True); S=np.array(S); yoz(nom,(np.array(V),N,np.array(U),np.array(F),np.zeros(len(V)),np.c_[S,S,S,S*0]))
qamish('qamish',26,.0065,2); qamish('qamish_uzoq',9,.016,0)
# ---- joylash
def oq(K): K=np.array(K,float); return K
def uzoq(P,K): # nuqtalardan eng yaqin to'siqqacha
    P=np.atleast_2d(P); d=np.full(len(P),1e9)
    for x,z,w,dd,a,_ in K:
        f=P-[x,z]; q=np.c_[np.cos(a)*f[:,0]-np.sin(a)*f[:,1],np.sin(a)*f[:,0]+np.cos(a)*f[:,1]]
        d=np.minimum(d,np.hypot(*f.T)-w if dd<=0 else np.hypot(*(np.maximum(np.abs(q)-[w,dd],0)).T))
    return d
def ayl(x,z,a,l): return np.array([x+np.cos(a)*l[0]+np.sin(a)*l[1],z-np.sin(a)*l[0]+np.cos(a)*l[1]]) # Q.quti dagidek
ICH={}
for t,(zd,wd,hd) in D.items():
    K=[k for k in TOS[t]]; by=[]; esh=[]; dar=[]; od=[]; Rr=zd-(9 if t!='qala' else 6)
    # hovuz (Rossiyada quduq): eng keng joyda, darvoza yo'lidan chetda
    g=np.array([(x,z) for x in np.arange(-26,27,1.) for z in np.arange(-26,27,1.)]); g=g[(np.hypot(*g.T)<Rr*.75)]; c=uzoq(g,K); c=np.minimum(c,7.2); c=np.where((np.abs(g[:,0])<9)&(g[:,1]>6),-1,c)-np.hypot(*g.T)*.03; h=g[c.argmax()]; print(t,'hovuz',h,round(c.max(),1))
    kg=c.max()>6.6 and t!='rus'; by.append(['hauz' if kg else 'buyum5',*map(float,h),0.]); K.append([*h,*([3.4,3.4] if kg else [1.6,0.]),0.,1.])
    if t!='rus' and kg: dar=[[0 if t!='xitoy' else 1,float(h[0]+a*4.),float(h[1]+b*4.),float(rng.uniform(5.5,7.5))] for a in(-1,1) for b in(-1,1) if uzoq([[h[0]+a*4.,h[1]+b*4.]],K)[0]>.3]
    K+=[[d[1],d[2],.35,0,0,5.] for d in dar]
    for q in np.arange(zd-9,5,-4.6): # ko'cha bo'yidagi rastalar: yuzi (+z) ko'chaga
        for e in(-1,1):
            x=e*6.4; p=np.array([[x,q],[x,q-1.6],[x,q+1.6],[x+e*1.2,q]])
            if uzoq(p,K).min()<.55 or rng.random()<.15: continue
            a=-e*np.pi/2; by.append(['rasta',x,float(q),a]); K.append([x,float(q),2.,1.35,a,2.7]); od.append([x+e*1.0,float(q),a+np.pi])
    n=0
    for x,z,w,d,hh,a in JOY[t][0]: # har uyga eshik-deraza: eng ochiq tomoniga
        T=[]
        for k in range(4):
            b=a+k*np.pi/2; o=(d if k%2==0 else w)/2; en=(w if k%2==0 else d)
            if en<4.6: continue
            c=uzoq([ayl(x,z,b,(u,o+2.3)) for u in(-1,0,1)],K).min(); T.append((c,-np.hypot(*ayl(x,z,b,(0,o+3))),b,o,en))
        T.sort(reverse=True); c,_,b,o,en=T[0]
        if c<.5: continue
        nm={'xitoy':'fasadx','rus':'fasadr'}.get(t) or ('fasad1' if c>2.2 and n%3==1 else ['fasad0','fasad2'][n%2]); n+=1; p=ayl(x,z,b,(0,o)); by.append([nm,*map(float,p),b]); esh.append([*map(float,ayl(x,z,b,(0,o+.9))),b])
        if nm=='fasad1': K.append([*ayl(x,z,b,(0,o+.95)),2.2,1.,b,2.])
        if n%3==0 and t!='rus': by.append(['chiroq',*map(float,ayl(x,z,b,(-1. if nm!='fasad2' else -.35,o))),b])
        for q in T[1:]: # qolgan tomonlariga deraza; rus va xitoy uylarining o'z naqshi bor
            if t in('shahar','qala') and q[0]>-.01 and uzoq([ayl(x,z,q[2],(u,q[3]+.4)) for u in(-1.6,0,1.6)],K).min()>.12: by.append(['fasadd',*map(float,ayl(x,z,q[2],(0,q[3]))),q[2]])
        if hh>5 and t in('shahar','qala'): by+=[['fasadd',*map(float,ayl(x,z,a+k*np.pi/2,(0,(d if k%2==0 else w)/2))),a+k*np.pi/2,3.] for k in range(4)] # ikkinchi qavat
        T=[q for q in T[1:] if q[0]>1.9]
        if T and rng.random()<.65: _,_,b,o,en=T[0]; p=ayl(x,z,b,(0,o+.62)); by.append([f'buyum{rng.integers(0,4)}',*map(float,p),b]); K.append([*p,1.7,.55,b,1.1])
    g=np.array([(x,z) for x in np.arange(-48,49,2.) for z in np.arange(-48,zd+7,2.)]); g=np.r_[g,[(0,zd-4),(0,zd-1),(0,zd+3),(0,zd+6)]]
    ichi=(np.hypot(*g.T)<Rr+3) if t!='xitoy' else np.abs(g).max(1)<Rr+3
    g=g[(ichi|((np.abs(g[:,0])<1.6)&(g[:,1]>0)))&(uzoq(g,K)>.8)]; i,j=np.where(np.triu(np.hypot(*(g[:,None]-g[None]).transpose(2,0,1))<3.,1)); s=np.linspace(0,1,7)[1:-1]
    ok=np.array([uzoq(g[p]+(g[q]-g[p])*s[:,None],K).min()>.62 for p,q in zip(i,j)]); i,j=i[ok],j[ok]; m=np.zeros((len(g),)*2); m[i,j]=1; _,l=connected_components(m,directed=False); b=l==l[np.abs(g-[0,20]).sum(1).argmin()]; id_=np.cumsum(b)-1
    if '-x' in __import__('sys').argv: M=[['.' if v>1.05 else '#' for v in uzoq([(x,z) for x in np.arange(-50,51,1.5)],K)] for z in np.arange(-50,60,2.5)]; [M[int((q[1]+50)/2.5)].__setitem__(int((q[0]+50)/1.5),'o') for q in g[b]]; print('\n'.join(map(''.join,M)))
    print('  buyum',len(by),'eshik',len(esh),'nuqta',b.sum(),'/',len(g),'rasta',len(od)); assert b.sum()>60 and np.abs(g[b][:,1]-zd-6).min()<1.5,'darvozadan yo\'l yo\'q'
    r2=lambda L:[[round(v,2) if isinstance(v,float) else v for v in q] for q in L]
    ICH[t]=dict(by=r2(by),dar=r2(dar),eshik=r2(esh),sot=r2(od),nuqta=g[b].round(1).tolist(),yol=[[int(id_[p]),int(id_[q])] for p,q in zip(i,j) if b[p] and b[q]])
json.dump(ICH,open('malumot/ichkari.json','w'),separators=(',',':')); json.dump(TOS,open('malumot/tosiq.json','w'),separators=(',',':'))
