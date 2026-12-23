"""Realistik ot va jangchi: ochiq (CC-BY) modellarni bitta atlasga yig'adi, egarga o'tqazadi, bo'g'im vaznlarini hisoblaydi.
python3 asbob/jangchi.py <vaqtinchalik papka>   (mualliflar: litsenziya.txt)
UV2.x = qism + 16*ot tanasi, UV2.y = 4-bo'g'im vazni, COLOR.rgb = 1..3-bo'g'im vaznlari"""
import sys,os,json,struct,subprocess,gzip,numpy as np,trimesh
from PIL import Image
from scipy.ndimage import gaussian_filter
from scipy.spatial.transform import Rotation as Rot
S=sys.argv[1]; os.makedirs(S+'/glb',exist_ok=True)
MANBA=dict(ot='98c3f1c4',jangchi='297c2536',yurish='b08743c2',qilich='ca2dff9c',kamon='0c583d23',dubulga='cb7f69c4',yuz='fe062abf')
BODY,FL,FR,BL,BR,NECK,TAIL,RARM,LARM,CLOAK=range(10)
def yukla(k):
    u=MANBA[k]; f=f'{S}/glb/{u}.glb'
    if not os.path.exists(f):
        B='https://huggingface.co/datasets/allenai/objaverse/resolve/main/'
        if not os.path.exists(S+'/paths.gz'): subprocess.run(['curl','-sfL','-o',S+'/paths.gz',B+'object-paths.json.gz'],check=True)
        p=next(v for q,v in json.load(gzip.open(S+'/paths.gz')).items() if q.startswith(u)); subprocess.run(['curl','-sfL','-o',f,B+p],check=True)
    s=trimesh.load(f,process=False); r=[]
    for n in s.graph.nodes_geometry:
        T,g=s.graph[n]; m=s.geometry[g]; v=trimesh.transform_points(m.vertices,T); N=np.asarray(m.vertex_normals)@np.linalg.inv(T[:3,:3]); r.append([v,N/np.linalg.norm(N,axis=1,keepdims=True).clip(1e-9),np.asarray(m.visual.uv),np.asarray(m.faces),m.visual.material])
    return r
# ---------- atlas ----------
AW,AH=3072,3072; A=np.zeros((AH,AW,3)); A[:]=.2; Nm=np.zeros((AH,AW,3)); Nm[:]=(.5,.5,1); O=np.zeros((AH,AW,3)); O[:]=(0,.8,0)
def rasm(im,n): return np.asarray(im.convert('RGB').resize((n,n),Image.LANCZOS),float)/255
def katak(x,y,n,mat=None,niqob=None,rang=None,orm=(0,.8,0),nor=None):
    """materialni atlasga qo'yadi; niqob = jamoa rangi tushadigan joy (ORM.r)"""
    if mat is not None:
        c=rasm(mat.baseColorTexture,n)*np.array((mat.baseColorFactor if mat.baseColorFactor is not None else [255]*4)[:3])/255
        if mat.normalTexture: Nm[y:y+n,x:x+n]=rasm(mat.normalTexture,n)
        o=np.zeros((n,n,3)); q=rasm(mat.metallicRoughnessTexture,n); o[...,1]=q[...,1]; o[...,2]=q[...,2]
        if getattr(mat,'occlusionTexture',None): c=c*(.35+.65*rasm(mat.occlusionTexture,n)[...,:1])
    else: c=rang; o=np.zeros((n,n,3)); o[:]=orm
    if nor is not None: Nm[y:y+n,x:x+n]=nor
    if niqob is not None:
        m=niqob(c); o[...,0]=m; l=c.mean(-1,keepdims=True); c=np.where(m[...,None]>.02,l/max(1e-6,np.median(l[m>.02]))*.5,c)
    A[y:y+n,x:x+n]=np.clip(c,0,1); O[y:y+n,x:x+n]=o
    return lambda uv:np.c_[(x+np.clip(uv[:,0],.002,.998)*n)/AW,(y+(1-np.clip(uv[:,1],.002,.998))*n)/AH]
def joylangan(P,f): return [[v,N,f(uv),F] for v,N,uv,F,_ in P]
ot=yukla('ot'); jn=yukla('jangchi'); ql=yukla('qilich'); km=yukla('kamon'); db=yukla('dubulga'); yz=yukla('yuz')
qizil=lambda c:((c[...,0]>.22)&(c[...,1]<c[...,0]*.32)).astype(float)
def torso(c):
    n=len(c); m=np.where(c[...,0]>c[...,2]*1.22,.55,0.); m[:int(.34*n),int(.08*n):int(.62*n)]=1; return m
M={'02___Default':katak(0,0,1024,ot[0][4],qizil),'07___Default':None}
for v,N,uv,F,m in ot:
    if m.name=='07___Default' and not M['07___Default']: M[m.name]=katak(1024,0,1024,m)
    if m.name=='08___Default': M[m.name]=katak(2048,1024,512,m)
    if m.name=='09___Default': M[m.name]=katak(2560,1024,512,m)
for v,N,uv,F,m in jn: M[m.name]={'Torso':lambda:katak(2048,0,1024,m,torso),'material':lambda:katak(0,1024,1024,m),'Helmet':lambda:katak(2048,1536,512,m)}[m.name]()
M['q']=katak(2560,1536,512,ql[0][4]); M['d']=katak(1024,1024,512,db[0][4])
r=np.random.default_rng(3); yy,xx=np.mgrid[0:512,0:512]/511.; R=np.hypot(xx-.5,yy-.5)*2; T=np.arctan2(yy-.5,xx-.5)
sh=r.random((512,512))*.12-.06
def bal(h,k=3.): gy,gx=np.gradient(h); n=np.dstack([-gx*k,gy*k,np.ones_like(h)]); return n/np.linalg.norm(n,axis=2,keepdims=True)*.5+.5
# qalqon: teri, temir gardish, mixlar
mix=((np.abs(R-.8)<.03)&(np.abs((T*12/np.pi)%1-.5)<.2))|(R<.2)|(R>.93)|(np.abs(R-.5)<.015); c=np.where(mix[...,None],[.5,.47,.42],[.45,.2,.14])+sh[...,None]*.8
q=katak(1536,1024,512,rang=c,orm=(0,.55,.1),nor=bal(mix*.9+sh,2.)); O[1024:1536,1536:2048,0]=np.where(mix,0,1); O[1024:1536,1536:2048,2]=np.where(mix,.8,0); M['s']=q
# plash: to'q ko'k baxmal, zar hoshiya
z=(yy>.93)|(xx<.035)|(xx>.965); to=.5+.5*np.sin(xx*256*np.pi/2)*np.sin(yy*256*np.pi/2); c=np.where(z[...,None],[.62,.44,.15],[.03,.075,.24])*(.75+.5*to[...,None])+sh[...,None]*.1
M['p']=katak(1024,1536,512,rang=c,orm=(0,.75,0),nor=bal(to*.5+z*.6,2.))
# yuz: teri, ko'z, soqol
c=np.zeros((512,512,3)); c[:]=(.5,.31,.2); c+=sh[...,None]*.25; b=(yy>.56)|((np.abs(yy-.36)<.018)&(np.abs(np.abs(xx-.5)-.09)<.055)); c[b]=np.array([.045,.03,.022])+sh[b][:,None]*.15
for s in(-1,1): e=np.hypot((xx-.5-s*.09)/.035,(yy-.42)/.016)<1; c[e]=.55; c[np.hypot(xx-.5-s*.09,yy-.42)<.014]=.02
c[:100,:100]=np.array([.05,.032,.022])+sh[:100,:100,None]*.2; M['y']=katak(1536,1536,512,rang=c,orm=(0,.65,0))
# teri: bosh modelining o'z surati, mayda g'adir-budirligi shu suratdan
c=rasm(yz[0][4].baseColorTexture,1024); l=c.mean(-1); M['teri']=katak(0,2048,1024,rang=c*[1.0,.93,.86],orm=(0,.58,0),nor=bal(gaussian_filter(l,.8)*2.2,2.5))
# ---------- ot ----------
cl=lambda x:np.clip(x,0,1)
def ss(a,b,x): t=cl((x-a)/(b-a)); return t*t*(3-2*t)
OT=[]
for v,N,uv,F,m in ot:
    v=np.c_[-v[:,0],v[:,1]+1.01,-v[:,2]]; N=N*[-1,1,-1]; x,y,z=v.T; tana=m.name=='02___Default' and len(v)>5000
    part=np.zeros(len(v)); w=np.zeros((len(v),4))
    if tana:
        old=(z<.12)&(y<1.2); orq=(z>.45)&(y<1.32); chap=x<0
        # oldingi: tirsak, tizza, to'piq; orqa: son, tizza, tovon, to'piq
        a=np.c_[(1-ss(.84,1.12,y))*(1-ss(-.06,.08,z)),1-ss(.46,.58,y),1-ss(.15,.23,y),0*y]
        b=np.c_[(1-ss(.98,1.3,y))*ss(.46,.68,z),(1-ss(.76,.96,y))*ss(.52,.7,z),1-ss(.5,.64,y),1-ss(.15,.23,y)]
        part[old]=np.where(chap,FL,FR)[old]; w[old]=a[old]; part[orq]=np.where(chap,BL,BR)[orq]; w[orq]=b[orq]
    bo=((z<-.3)&(y>1.12)&(part==0)); part[bo]=NECK
    t=(-(z+.3)*.62+(y-1.2)*.78); w[bo,0]=ss(.0,.55,t)[bo]
    if m.name=='07___Default': e=z<-.45; part[e]=NECK; w[e,0]=np.maximum(ss(0,.55,t),.15)[e]
    OT.append([v,N,M[m.name](uv),F,part+(16 if tana else 0),w])
def tola(P,r,n=5): # qil tutami
    P=np.array(P,float); V=[];N=[];F=[]
    for i,p in enumerate(P):
        for k in range(n): a=2*np.pi*k/n; q=np.array([np.cos(a),0,np.sin(a)]); V.append(p+q*r[i]); N.append(q)
    for i in range(len(P)-1):
        for k in range(n): a,b=i*n+k,i*n+(k+1)%n; F+=[(a,b,a+n),(b,b+n,a+n)]
    return np.array(V),np.array(N),np.array(F)
for i in range(11): # dum
    a=i*2.4; x,z=.035*np.cos(a)*(i%3)*.8,.03*np.sin(a)*(i%3); L=.62+.05*(i%5)
    v,N,F=tola([(x*.4,1.4,1.05),(x*.8,1.36,1.15+z*.4),(x*1.3,1.2,1.2+z),(x*2,1.2-L*.45,1.2+z*1.6),(x*1.7,1.2-L*.85,1.19+z*1.5),(x,1.2-L,1.18+z)],[.028,.036,.036,.036,.026,.004])
    w=np.zeros((len(v),4)); w[:,0]=np.clip((1.42-v[:,1])/.5,0,1); OT.append([v,N,M['y'](np.tile([.05,.95],(len(v),1))),F,np.full(len(v),float(TAIL)),w])
# ---------- jangchi: skeletga bog'lab, egarga o'tqazish ----------
def oz(a,b):
    a=np.array(a,float);b=np.array(b,float);a/=np.linalg.norm(a);b/=np.linalg.norm(b); c=np.cross(a,b); s=np.linalg.norm(c)
    return Rot.from_rotvec(c/max(s,1e-9)*np.arctan2(s,a@b)).as_matrix()
def J(s): return {k:np.array([s*a,b,c]) for k,(a,b,c) in dict(son=(.1,.93,.02),tiz=(.135,.52,.02),top=(.16,.1,.05),yel=(.2,1.5,.03),tir=(.33,1.2,.03),bil=(.42,.97,-.02),pan=(.44,.86,-.05)).items()}
def kaps(p,a,b): d=b-a; t=cl(((p-a)@d)/(d@d)); return np.linalg.norm(p-a-t[:,None]*d,axis=1)
def otqaz(P,piyoda):
    V=[];suyak=[('tana',None,None,np.eye(3),np.zeros(3))]
    def zanjir(s):
        j=J(s); r=[]
        yo=np.eye(3) if piyoda else oz(j['tiz']-j['son'],[s*.40,-.52,-.72]); bo=np.eye(3) if piyoda else oz(j['top']-j['tiz'],[s*.10,-.97,.10]); k=j['son']+yo@(j['tiz']-j['son'])
        r+=[('son',s,(j['son'],j['tiz'],.1),yo,j['son']-yo@j['son']),('boldir',s,(j['tiz'],j['top']+[0,-.05,0],.075),bo,k-bo@j['tiz'])]
        o=np.array([.34,-.86,-.2]) if s>0 else np.array([-.24,-.86,-.36]); i=np.array([-.02,.12,-1.]) if s>0 else np.array([.42,-.12,-.86])
        u=oz(j['tir']-j['yel'],o); f=oz(j['bil']-j['tir'],i); e=j['yel']+u@(j['tir']-j['yel'])
        return r+[('yelka',s,(j['yel'],j['tir'],.075),u,j['yel']-u@j['yel']),('bilak',s,(j['tir'],j['pan'],.06),f,e-f@j['tir'])]
    Z=zanjir(1)+zanjir(-1); out=[]
    for v,N,uv,F,*_ in P:
        D=[np.minimum(kaps(v,np.array([0,1.0,.03]),np.array([0,1.45,.03]))-.17,kaps(v,np.array([0,1.6,0]),np.array([0,1.9,0]))-.12)]
        for n,s,(a,b,rr),_,_ in Z:
            d=kaps(v,a,b)-rr; d=np.where(v[:,0]*s<-.02,9,d)
            if n in('son','boldir'): d=np.where(v[:,1]>1.0,9,d)
            else: d=np.where((v[:,1]>1.62)|(np.abs(v[:,0])<.1),9,d)
            D.append(d)
        D=np.array(D); W=np.exp(-(D-D.min(0))/.022); W/=W.sum(0); nv=W[0][:,None]*v; nn=W[0][:,None]*N
        for w,(n,s,_,Rm,t) in zip(W[1:],Z): nv=nv+w[:,None]*(v@Rm.T+t); nn=nn+w[:,None]*(N@Rm.T)
        nn/=np.linalg.norm(nn,axis=1,keepdims=True).clip(1e-9)
        part=np.zeros(len(v)); w=np.zeros((len(v),4))
        for s,q,i in((1,RARM,3),(-1,LARM,7)): a=W[i]+W[i+1]; k=a>.03; part[k]=q; w[k,0]=a[k]; w[k,1]=W[i+1][k]
        for s,q,i in ((1,FR,1),(-1,FL,5)) if piyoda else (): a=W[i]+W[i+1]; k=(a>.03)&(part==0); part[k]=q; w[k,0]=a[k]; w[k,1]=W[i+1][k]
        out.append([nv,nn,uv,F,part,w])
    H=np.vstack([v for v,*_ in P]); kaft=lambda s:(lambda h:(h.min(0)+h.max(0))/2)(H[(H[:,0]*s>.36)&(H[:,1]<.93)&(H[:,1]>.7)]) # qo'lqopning o'rtasi
    pan={s:next(Rm@kaft(s)+t for n,q,_,Rm,t in Z if n=='bilak' and q==s) for s in(1,-1)}; print('kaft',pan)
    return out,pan
def disk(n=20):
    V=[[0,0,0]];F=[]
    for k,(q,h) in enumerate([(.35,.012),(.7,.05),(1,.11)]):
        for j in range(n): a=2*np.pi*j/n; V.append([h,np.sin(a)*q*.3,np.cos(a)*q*.3])
        for j in range(n): a,b=1+k*n+j,1+k*n+(j+1)%n; F+=[(0,a,b)] if k==0 else [(a-n,a,b),(a-n,b,b-n)]
    V=np.array(V); N=V*[0,1.6,1.6]+[-1,0,0]; N/=np.linalg.norm(N,axis=1,keepdims=True); return V,N,np.c_[V[:,2]/.6+.5,V[:,1]/.6+.5],np.array(F)
def plash(nx=16,ny=18):
    V=[];U=[];F=[]
    for i in range(ny+1):
        t=i/ny
        for j in range(nx+1): s=j/nx*2-1; V.append([s*(.23+.3*t**.8),1.53-1.0*t,.16+.36*t**1.2-.16*s*s*(1-t*.2)+.035*np.sin(s*8+1)*t]); U.append([j/nx,1-t])
    for i in range(ny):
        for j in range(nx): a=i*(nx+1)+j; F+=[(a,a+1,a+nx+1),(a+1,a+nx+2,a+nx+1)]
    m=trimesh.Trimesh(V,F,process=False); N=m.vertex_normals; N=N if N[:,2].mean()>0 else -N; return np.array(V),np.array(N),np.array(U),np.array(F)
def quvur(a,b,r,uv,n=8):
    a,b=np.array(a,float),np.array(b,float); m=trimesh.creation.capsule(np.linalg.norm(b-a),r,count=[n,n]); Q=oz([0,0,1],b-a); return m.vertices@Q.T+a,m.vertex_normals@Q.T,np.tile(uv,(len(m.vertices),1)),np.asarray(m.faces)
EGAR=np.array([0,1.60-.93*.95,.22])
def odam(tur,b=EGAR): # b: egar ustidagi joyi, piyodada nol
    P=joylangan([p for p in jn if p[4].name=='Torso'],M['Torso'])+joylangan([p for p in jn if p[4].name=='material'],M['material'])
    if tur!='temur': P+=joylangan([p for p in jn if p[4].name=='Helmet'],M['Helmet'])
    P=[[v+[0,1,0],N,uv,F] for v,N,uv,F in P]; o,pan=otqaz(P,not b.any())
    def q(v,N,uv,F,p=0,w=0,w2=0): W=np.zeros((len(v),4)); W[:,0]=w; W[:,1]=w2; o.append([v,N,uv,F,np.full(len(v),float(p)),W])
    if tur=='temur':
        lo=np.min([d[0].min(0) for d in db],0); hi=np.max([d[0].max(0) for d in db],0); k=.47/(hi-lo)[1]; mk=(lo+hi)/2
        for v,N,uv,F,m in db: q((v-[mk[0],lo[1],mk[2]])*k*[-1,1,-1]+[0,1.60,.0],N*[-1,1,-1],M['d'](uv),F)
        q(*[f(x) if i==2 else x for i,(f,x) in enumerate(zip([None,None,M['p'],None],plash()))],CLOAK)
    if tur=='kamonchi':
        for v,N,uv,F,m in km:
            k=1.25/24.2; v=np.c_[-v[:,2]+.57,v[:,1]+1.,v[:,0]]*k; N=np.c_[-N[:,2],N[:,1],N[:,0]]; q(v*[1,1,-1]+pan[-1]+[0,0,-.02],N*[1,1,-1],M['y'](np.tile([.1,.9],(len(v),1))),F,LARM,1,1)
        q(*[M['y'](x) if i==2 else x for i,x in enumerate(quvur([.24,.82,.16],[.27,1.2,.24],.07,[.1,.9]))])
    else:
        v,N,uv,F,_=ql[0]; v=np.c_[v[:,2],v[:,1]-13,-v[:,0]]*.0088; N=np.c_[N[:,2],N[:,1],-N[:,0]]; Q=oz([0,1,0],[.12,.93,-.2]); q(v@Q.T+pan[1],N@Q.T,M['q'](uv),F,RARM,1,1)
        v,N,uv,F=disk(); q(v+pan[-1]+[-.17,.02,.14],N,M['s'](uv),F,LARM,1,1)
    return [[v*.95+b,*x] for v,*x in o]
BOSH=10 # shader shu qismga har askar uchun boshqa teri tusi beradi
def bosh(tur,n,b=EGAR):
    v,N,uv,F,_=yz[0]; r=np.random.default_rng(5); joy=lambda p:(np.asarray(p)*[-1,1,-1]*1.04+[0,1.73,-.005])*.95+b
    D=yigish([[v,N,M['teri'](uv),F,np.zeros(len(v)),np.zeros((len(v),4))]]); D=soddala((D[0]*5,)+D[1:],n) # yuz mayda: aniqlik uchun kattalashtirib soddalashtiriladi
    o=[[joy(D[0]/5),D[1]*[-1,1,-1],D[2],D[3],np.full(len(D[0]),float(BOSH)),D[5]]]
    if n<1000: return o
    x,y,z=v.T; soq=np.where((y>-.118)&(y<-.066)&(z>.02)&(N[:,2]>-.2)&(N[:,1]>-.95))[0]; moy=np.where((y>-.040)&(y<-.026)&(abs(x)<.034)&(z>.075))[0]
    k=1 if tur=='temur' else .42
    for J,m,L,e in((soq,int(150*k)+20,.075*k+.014,.0035),(moy,int(50*k)+14,.020,.0022)):
        for i in r.choice(J,m):
            p=v[i]-N[i]*.002; s=np.sign(x[i])*min(1,abs(x[i])/.015); d=np.array([s*.8,-.75,.15]) if J is moy else np.array([-x[i]*2.2,-1.,.28+r.normal()*.08]); d=d+r.normal(size=3)*.12; l=L*r.uniform(.7,1.15)
            V_,N_,F_=tola([p,p+(N[i]*.45+d*.5)*l*.45,p+(N[i]*.3+d)*l],[e*1.25,e,.0004],3); N_=N_*.5+N[i]
            o.append([joy(V_),N_*[-1,1,-1]/np.linalg.norm(N_,axis=1,keepdims=True),M['y'](np.tile([.03+r.random()*.1,.86+r.random()*.1],(len(V_),1))),F_,np.zeros(len(V_)),np.zeros((len(V_),4))])
    return o
def yigish(P):
    V,N,U,F,p,W=[],[],[],[],[],[];o=0
    for v,n,u,f,q,w in P: V.append(v);N.append(n);U.append(u);F.append(np.asarray(f)+o);p.append(q);W.append(w);o+=len(v)
    V,N,U,F,p,W=np.vstack(V),np.vstack(N),np.vstack(U),np.vstack(F),np.hstack(p),np.vstack(W)
    fn=np.cross(V[F[:,1]]-V[F[:,0]],V[F[:,2]]-V[F[:,0]]); q=(fn*N[F].mean(1)).sum(1)<0; F[q]=F[q][:,::-1]; return V,N,U,F,p,W
def soddala(D,n):
    V,N,U,F,p,W=D
    if len(F)<=n: return D
    X=np.c_[V,N*.35,U*2.5,W*.5,p*.5].astype('<f4'); open(S+'/x.v','wb').write(X.tobytes()); open(S+'/x.i','wb').write(F.astype('<u4').tobytes())
    js="""const fs=require('fs');const {MeshoptSimplifier:M}=require(process.argv[1]);(async()=>{await M.ready;const S=process.argv[2],n=+process.argv[3];const b=fs.readFileSync(S+'/x.v'),i=fs.readFileSync(S+'/x.i');const X=new Float32Array(b.buffer.slice(b.byteOffset,b.byteOffset+b.length)),I=new Uint32Array(i.buffer.slice(i.byteOffset,i.byteOffset+i.length));const q=X.length/13;const P=new Float32Array(q*3),A=new Float32Array(q*10);for(let k=0;k<q;k++){P.set(X.subarray(k*13,k*13+3),k*3);A.set(X.subarray(k*13+3,k*13+13),k*10)}
    let [r,e]=M.simplifyWithAttributes(I,P,3,A,10,Array(10).fill(1),null,n*3,1);if(r.length>n*3*1.15)[r,e]=M.simplifySloppy(I,P,3,null,n*3,1);fs.writeFileSync(S+'/x.o',Buffer.from(r.buffer,r.byteOffset,r.byteLength))})()"""
    subprocess.run(['node','-e',js,S+'/view/node_modules/meshoptimizer',S,str(n)],check=True)
    F=np.fromfile(S+'/x.o','<u4').reshape(-1,3); k,i=np.unique(F,return_inverse=True); return V[k],N[k],U[k],i.reshape(-1,3),p[k],W[k]
def yoz(nom,D):
    V,N,U,F,p,W=D
    ch=[(V,'VEC3','POSITION'),(N,'VEC3','NORMAL'),(np.c_[W[:,:3],np.ones(len(V))],'VEC4','COLOR_0'),(U,'VEC2','TEXCOORD_0'),(np.c_[p,W[:,3]],'VEC2','TEXCOORD_1')]
    b=b'';vw=[];ac=[];at={}
    for d,t,k in ch:
        d=d.astype('<f4'); a={'bufferView':len(vw),'componentType':5126,'count':len(d),'type':t}
        if k=='POSITION': a.update(min=d.min(0).tolist(),max=d.max(0).tolist())
        at[k]=len(ac);ac.append(a);r=d.tobytes();vw.append({'buffer':0,'byteOffset':len(b),'byteLength':len(r)});b+=r
    F=F[:,::1]; r=F.astype('<u4').tobytes();ac.append({'bufferView':len(vw),'componentType':5125,'count':F.size,'type':'SCALAR'});vw.append({'buffer':0,'byteOffset':len(b),'byteLength':len(r)});b+=r
    j=json.dumps({'asset':{'version':'2.0'},'scene':0,'scenes':[{'nodes':[0]}],'nodes':[{'mesh':0,'name':nom}],'meshes':[{'name':nom,'primitives':[{'attributes':at,'indices':len(ac)-1}]}],'buffers':[{'byteLength':len(b)}],'bufferViews':vw,'accessors':ac}).encode(); j+=b' '*(-len(j)%4)
    open(f'model/{nom}.glb','wb').write(struct.pack('<4sIIII',b'glTF',2,28+len(j)+len(b),len(j),0x4E4F534A)+j+struct.pack('<II',len(b),0x004E4942)+b); print(nom,len(F),'uchburchak',len(V),'nuqta',V.min(0).round(2),V.max(0).round(2))
# ---------- chopish: bo'g'im burchaklari -> Furye koeffitsiyentlari ----------
def yurish():
    f=f"{S}/glb/{MANBA['yurish']}.glb"; yukla('yurish'); b=open(f,'rb').read(); n=struct.unpack('<I',b[12:16])[0]; j=json.loads(b[20:20+n]); B=b[28+n:]
    def acc(i): a=j['accessors'][i]; v=j['bufferViews'][a['bufferView']]; k={'SCALAR':1,'VEC3':3,'VEC4':4,'MAT4':16}[a['type']]; return np.frombuffer(B,'<f4',a['count']*k,v.get('byteOffset',0)+a.get('byteOffset',0)).reshape(-1,k)
    Nd=j['nodes']; ota={c:i for i,x in enumerate(Nd) for c in x.get('children',[])}; an=j['animations'][0]
    ch={(c['target']['node'],c['target']['path']):(acc(an['samplers'][c['sampler']]['input'])[:,0],acc(an['samplers'][c['sampler']]['output'])) for c in an['channels']}
    def gl(i,t):
        x=Nd[i]
        if 'matrix' in x: L=np.array(x['matrix']).reshape(4,4).T
        else:
            g=lambda p,d:np.array([np.interp(t,ch[i,p][0],o) for o in ch[i,p][1].T]) if (i,p) in ch else np.array(x.get(p,d),float)
            L=np.eye(4); L[:3,:3]=Rot.from_quat(g('rotation',[0,0,0,1])).as_matrix()*g('scale',[1]*3); L[:3,3]=g('translation',[0]*3)
        return (gl(ota[i],t) if i in ota else np.eye(4))@L
    ix={x.get('name','').rsplit('_',1)[0]:i for i,x in enumerate(Nd)}; T=np.linspace(0,1.0416667,27)[:-1]; n0=np.eye(4)
    sk=j['skins'][0]; ib=acc(sk['inverseBindMatrices']).reshape(-1,4,4).transpose(0,2,1); bd={i:np.linalg.inv(m) for i,m in zip(sk['joints'],ib)}
    out=[]
    def burchak(a,b): return lambda P:np.unwrap(np.arctan2(P[b][:,0]-P[a][:,0],P[b][:,1]-P[a][:,1]))
    for Z in (['upper_arm','forearm','hand','f_toe'],['thigh','shin','foot','r_toe']):
        for s in('.L','.R'):
            G=[[gl(ix[k+s],t) for t in T] for k in Z]; P=[np.array([m[:3,3] for m in g]) for g in G]
            # tinch holat: oyoq tik; burchaklar shu harakatning o'rtachasiga emas, bind holatiga nisbatan
            b0=[bd[ix[k+s]][:3,3] for k in Z]; al=[]
            for q in range(3): al.append(np.unwrap(np.arctan2(P[q+1][:,0]-P[q][:,0],P[q+1][:,1]-P[q][:,1]))-np.arctan2(b0[q+1][0]-b0[q][0],b0[q+1][1]-b0[q][1]))
            al=[(a-2*np.pi*np.round(a.mean()/2/np.pi)) for a in al]; out.append(np.array([al[0],al[1]-al[0],al[2]-al[1]]))
    return out
if __name__=='__main__':
    Image.fromarray((A*255).astype('uint8')).save('rasm/jangchi.png'); Image.fromarray((np.clip(Nm,0,1)*255).astype('uint8')).save('rasm/jangchi_n.png'); Image.fromarray((np.clip(O,0,1)*255).astype('uint8')).save('rasm/jangchi_o.png')
    Y=yurish(); f0=np.arange(26)/26*2*np.pi
    def fur(a): return [a.mean()]+[x for k in(1,2,3) for x in(2*(a*np.cos(k*f0)).mean(),2*(a*np.sin(k*f0)).mean())]
    faza=[float(np.arctan2(fur(y[0])[2],fur(y[0])[1])) for y in Y]; print('faza OL OR HL HR',np.round(np.array(faza)/2/np.pi,3)); K=[]
    for a,b in((0,1),(2,3)):
        for q in range(3):
            g=[]
            for i in(a,b): u=np.interp((f0+faza[i])%(2*np.pi),np.r_[f0,2*np.pi],np.r_[Y[i][q],Y[i][q][0]]); g.append(u)
            K.append(fur(np.mean(g,0))); print(['tirsak','tizza','topiq','son','tizza','tovon'][len(K)-1],'gradus',np.degrees(np.mean(g,0)).round(0).astype(int)[::3])
    with open('shader/yurish.gdshaderinc','w') as h:
        h.write("// asbob/jangchi.py yozadi: haqiqiy ot chopishidan olingan bo'g'im burchaklari (Furye)\n")
        for n,k in zip(['O1','O2','O3','R1','R2','R3'],K): h.write(f"const vec4 {n}a = vec4({k[0]:.4f}, {k[1]:.4f}, {k[2]:.4f}, {k[3]:.4f});\nconst vec3 {n}b = vec3({k[4]:.4f}, {k[5]:.4f}, {k[6]:.4f});\n")
        h.write("const vec4 FAZA = vec4(%s);\n"%', '.join('%.4f'%(f) for f in faza))
    for n,t in((('temur','temur'),((36000,7000),)),(('otliq','otliq'),((11000,1500),(3300,220),(880,40))),(('kamonchi','kamonchi'),((11000,1500),(3300,220),(880,40)))):
        D=yigish(OT+odam(n[1]))
        for s,q in zip(('','_orta','_uzoq'),t):
            d=soddala(D,q[0]); yoz(n[0]+s,yigish([[*d[:6]]]+bosh(n[1],q[1])))
    for n,t in(('piyoda','otliq'),('piyodak','kamonchi')): # qamalda devordagi va otdan tushgan jangchilar
        D=yigish(odam(t,np.zeros(3)))
        for s,q in zip(('','_orta','_uzoq'),((6500,1500),(1800,220),(460,40))):
            d=soddala(D,q[0]); yoz(n+s,yigish([[*d[:6]]]+bosh(t,q[1],np.zeros(3))))
