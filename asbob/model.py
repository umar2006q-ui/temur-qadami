"""Modellarni SDF (silliq qo'shilgan kapsulalar) dan yasaydi -> model/*.glb
UV.x = tana qismi, UV.y = jamoa rangi, UV2.x = material (0 mato, 1 sovut, 2 metall, 3 teri/yung)"""
import json, struct, sys, numpy as np, fast_simplification as fs
from skimage.measure import marching_cubes
from concurrent.futures import ProcessPoolExecutor
BODY,FL,FR,BL,BR,NECK,TAIL,RARM,LARM,CLOAK,LL,RL=range(12)

def seg(p,a,b,ra,rb,sq=(1,1,1)):
    s=1/np.array(sq,float); p=p*s; a=np.array(a,float)*s; b=np.array(b,float)*s
    ab=b-a; t=np.clip(((p-a)@ab)/max(ab@ab,1e-9),0,1)
    return (np.linalg.norm(p-a-t[...,None]*ab,axis=-1)-(ra+(rb-ra)*t))*min(sq)

class G:
    def __init__(s,k): s.k=k; s.L=[]
    def a(s,a,b,ra,rb,col,part=BODY,team=0,mat=0,sq=(1,1,1)): s.L.append((a,b,ra,rb,sq,col,part,team,mat)); return s
    def d(s,p):
        r=None
        for a,b,ra,rb,sq,*_ in s.L:
            d=seg(p,a,b,ra,rb,sq)
            if r is None: r=d
            else:
                h=np.maximum(s.k-np.abs(r-d),0)/s.k; r=np.minimum(r,d)-h*h*s.k*.25
        return r
    def mesh(s,vox,tris):
        P=np.array([q for l in s.L for q in (l[0],l[1])]); R=max(max(l[2],l[3])*max(l[4]) for l in s.L)+.06
        lo,hi=P.min(0)-R,P.max(0)+R; ax=[np.arange(lo[i],hi[i]+vox,vox) for i in range(3)]
        g=np.stack(np.meshgrid(*ax,indexing='ij'),-1); V=s.d(g.astype(np.float32))
        v,f,_,_=marching_cubes(V,0,spacing=(vox,)*3); v=v+lo; f=f[:,::-1]
        if len(f)>tris: v,f=fs.simplify(v.astype(np.float32),f.astype(np.int32),target_count=tris)
        e=.004; n=np.stack([s.d(v+np.eye(3)[i]*e)-s.d(v-np.eye(3)[i]*e) for i in range(3)],-1); n/=np.linalg.norm(n,axis=1,keepdims=True)+1e-9
        # uchburchak yo'nalishi normalga mos bo'lsin
        fn=np.cross(v[f[:,1]]-v[f[:,0]],v[f[:,2]]-v[f[:,0]]); w=(fn*n[f].mean(1)).sum(1)<0; f=f.copy(); f[w]=f[w][:,::-1]
        i=np.argmin(np.stack([seg(v,*l[:5]) for l in s.L],-1),-1)
        A=np.array([(*l[5],l[6],l[7],l[8]) for l in s.L],float)[i]
        return v,n,f,A

def sweep(pts,rad,col,part=BODY,team=0,mat=0,n=6,flat=1.0):
    pts=np.array(pts,float); V=[];N=[];F=[]
    for i,p in enumerate(pts):
        t=pts[min(i+1,len(pts)-1)]-pts[max(i-1,0)]; t/=np.linalg.norm(t)
        u=np.cross(t,[1,0,0]) if abs(t[0])<.9 else np.cross(t,[0,1,0]); u/=np.linalg.norm(u); w=np.cross(t,u)
        for j in range(n):
            a=2*np.pi*j/n; q=u*np.cos(a)+w*np.sin(a)*flat; V.append(p+q*rad[i]); m=u*np.cos(a)*flat+w*np.sin(a); N.append(m/np.linalg.norm(m))
    for i in range(len(pts)-1):
        for j in range(n):
            a,b=i*n+j,i*n+(j+1)%n; F+=[(a,b,a+n),(b,b+n,a+n)]
    V,N,F=np.array(V),np.array(N),np.array(F)
    fn=np.cross(V[F[:,1]]-V[F[:,0]],V[F[:,2]]-V[F[:,0]]); w=(fn*N[F].mean(1)).sum(1)<0; F[w]=F[w][:,::-1]
    return V,N,F,np.tile(np.array([*col,part,team,mat],float),(len(V),1))
def disc(c,r,col,part,team=0,mat=2,n=14):
    """qalqon: tashqariga (-x) qavariq"""
    rings=[(0,.09),(.35,.075),(.7,.045),(1,0)]; V=[[c[0]-.09,c[1],c[2]]]; F=[]
    for k,(q,h) in enumerate(rings[1:]):
        for j in range(n): a=2*np.pi*j/n; V.append([c[0]-h,c[1]+np.sin(a)*r*q,c[2]+np.cos(a)*r*q])
        for j in range(n):
            a,b=1+k*n+j,1+k*n+(j+1)%n
            F+= [(0,a,b)] if k==0 else [(a-n,a,b),(a-n,b,b-n)]
    V=np.array(V); N=V-np.array([c[0]+r*1.2,c[1],c[2]]); N/=np.linalg.norm(N,axis=1,keepdims=True); F=np.array(F)
    fn=np.cross(V[F[:,1]]-V[F[:,0]],V[F[:,2]]-V[F[:,0]]); w=(fn*N[F].mean(1)).sum(1)<0; F[w]=F[w][:,::-1]
    A=np.tile(np.array([*col,part,team,mat],float),(len(V),1)); A[-n:,:3]=(.55,.42,.16); A[0,:3]=(.75,.6,.25)
    return V,N,np.vstack([F,F[:,::-1]]),A
def cloak(nx,ny):
    V=[];F=[]
    for i in range(ny+1):
        t=i/ny
        for j in range(nx+1):
            s=j/nx*2-1; V.append([s*(.2+.36*t),2.2-1.0*t,.17+.42*t**1.3-.12*s*s*(1-t*.3)+.03*np.sin(s*7)*t])
    for i in range(ny):
        for j in range(nx): a=i*(nx+1)+j; F+=[(a,a+1,a+nx+1),(a+1,a+nx+2,a+nx+1)]
    V,F=np.array(V),np.array(F); fn=np.cross(V[F[:,1]]-V[F[:,0]],V[F[:,2]]-V[F[:,0]]); N=np.zeros_like(V)
    for k in range(3): np.add.at(N,F[:,k],fn)
    N/=np.linalg.norm(N,axis=1,keepdims=True)
    if N[:,2].mean()<0: N=-N; F=F[:,::-1]
    A=np.tile(np.array([.035,.09,.26,CLOAK,0,0],float),(len(V),1)); A[-(nx+1):,:3]=(.62,.46,.14)
    return V,N,F,A

HB=(.27,.13,.055); HD=(.07,.04,.025); HO=(.05,.04,.035); SKIN=(.55,.34,.22); STEEL=(.42,.44,.47); LEA=(.2,.105,.05); W=(1,1,1)
def horse(armor=False):
    g=G(.13)
    g.a((0,1.2,.5),(0,1.19,-.45),.315,.3,HB,mat=3).a((0,1.27,.68),(0,1.25,.55),.3,.3,HB,mat=3).a((0,1.17,-.62),(0,1.3,-.5),.25,.25,HB,mat=3)
    g.a((0,1.3,-.66),(0,1.9,-1.08),.225,.12,HB,NECK,mat=3).a((0,1.93,-1.12),(0,1.62,-1.5),.125,.068,HB,NECK,mat=3).a((0,1.8,-1.18),(0,1.72,-1.3),.105,.08,HB,NECK,mat=3)
    for x,p in((-.17,FL),(.17,FR)): g.a((x,1.1,-.58),(x,.6,-.62),.15,.066,HB,p,mat=3).a((x,.6,-.62),(x,.17,-.6),.062,.042,HD,p,mat=3)
    for x,p in((-.18,BL),(.18,BR)): g.a((x,1.18,.66),(x,.82,.6),.23,.13,HB,p,mat=3).a((x,.82,.6),(x,.58,.85),.12,.062,HB,p,mat=3).a((x,.58,.85),(x,.17,.79),.06,.042,HD,p,mat=3)
    h=G(.02)
    for x,z,p in((-.17,-.62,FL),(.17,-.62,FR),(-.18,.77,BL),(.18,.77,BR)): h.a((x,.13,z),(x,.045,z-.02),.05,.075,HO,p)
    m=G(.05)
    m.a((0,2.02,-1.05),(0,1.5,-.6),.05,.075,HD,NECK,mat=3,sq=(.55,1.5,1)).a((0,1.98,-1.17),(0,1.84,-1.33),.05,.03,HD,NECK,mat=3)
    m.a((0,1.42,.93),(0,1.15,1.1),.055,.085,HD,TAIL,mat=3).a((0,1.15,1.1),(0,.55,1.14),.085,.03,HD,TAIL,mat=3)
    for x in(-.06,.06): m.a((x,2.02,-1.1),(x*1.25,2.15,-1.1),.034,.01,HB,NECK,mat=3)
    c=G(.05) # yopinchiq va egar
    c.a((0,1.235,.32),(0,1.235,-.24),.335,.325,W,team=1,mat=1 if armor else 0).a((0,1.54,.3),(0,1.52,-.2),.13,.12,LEA).a((0,1.6,-.27),(0,1.7,-.3),.06,.05,LEA).a((0,1.6,.36),(0,1.68,.4),.1,.07,LEA)
    if armor: c.a((0,1.17,-.66),(0,1.3,-.6),.27,.27,STEEL,mat=1).a((0,1.27,.72),(0,1.25,.5),.325,.32,STEEL,mat=1)
    b=sweep([(-.13,1.86,-1.18),(0,1.78,-1.37),(.13,1.86,-1.18)],[.014]*3,LEA,NECK),sweep([(-.1,1.78,-1.3),(-.24,1.72,-.7),(-.1,1.74,-.36),(.24,1.72,-.7),(.1,1.78,-1.3)],[.011]*5,LEA,NECK)
    return [(g,.05,6),(h,.03,1),(m,.032,2),(c,.036,2)],list(b)
def person(y,ride,hero=False,bow=False,hat=False):
    """y = tos balandligi"""
    O=lambda x,h,z:(x,y+h,z); body=(.16,.17,.2) if hero else W; tm=0 if hero else 1
    g=G(.05)
    g.a(O(0,0,.04),O(0,.24,.02),.18,.165,body,team=tm,mat=1).a(O(0,.24,.02),O(0,.47,0),.17,.19,body,team=tm,mat=1,sq=(1.12,1,.92)).a(O(0,.05,.03),O(0,.09,.03),.195,.195,LEA)
    for x,p in((-1,LARM),(1,RARM)):
        g.a(O(x*.21,.5,0),O(x*.27,.44,0),.105,.1,STEEL if hero else W,p,team=tm,mat=1)
        g.a(O(x*.27,.44,0),O(x*.37,.2,-.08),.072,.06,LEA if hero else W,p,team=tm).a(O(x*.37,.2,-.08),O(x*.3,.14,-.34),.056,.045,LEA,p).a(O(x*.3,.14,-.36),O(x*.3,.14,-.4),.048,.045,SKIN,p)
    if ride:
        for x in(-1,1): g.a(O(x*.12,0,0),O(x*.35,-.24,-.26),.12,.09,body,team=tm,mat=1).a(O(x*.35,-.24,-.26),O(x*.38,-.62,-.1),.08,.062,LEA).a(O(x*.38,-.66,-.1),O(x*.38,-.7,-.27),.062,.05,HD)
    else:
        for x,p in((-1,LL),(1,RL)): g.a(O(x*.1,-.02,.02),O(x*.12,-.42,0),.13,.08,body,p,team=tm).a(O(x*.12,-.42,0),O(x*.12,-.84,.03),.08,.06,LEA,p).a(O(x*.12,-.86,.02),O(x*.12,-.88,-.13),.06,.05,HD,p)
    f=G(.03)
    f.a(O(0,.58,0),O(0,.66,-.01),.06,.06,SKIN).a(O(0,.76,-.01),O(0,.72,-.03),.108,.095,SKIN).a(O(0,.67,-.085),O(0,.62,-.1),.05,.025,HD).a(O(0,.74,-.12),O(0,.72,-.135),.018,.02,SKIN)
    if hat: f.a(O(0,.83,0),O(0,.85,0),.135,.13,HD,mat=3,sq=(1,.6,1)).a(O(0,.88,0),O(0,1.0,0),.1,.03,LEA)
    else: f.a(O(0,.8,0),O(0,.86,0),.133,.105,STEEL,mat=2).a(O(0,.9,0),O(0,1.04,0),.075,.012,STEEL,mat=2).a(O(0,.76,.06),O(0,.62,.07),.12,.13,STEEL,mat=1)
    s=[]
    hx,hy,hz=O(.3,.14,-.4)
    if bow:
        lx,ly,lz=O(-.3,.14,-.42); s+=[sweep([(lx,ly-.5,lz+.12),(lx,ly-.36,lz-.06),(lx,ly,lz),(lx,ly+.36,lz-.06),(lx,ly+.5,lz+.12)],[.01,.018,.022,.018,.01],LEA,LARM),sweep([(lx,ly-.5,lz+.12),(lx,ly+.5,lz+.12)],[.005]*2,(.7,.65,.5),LARM,n=3),
            sweep([O(.2,-.2,.2),O(.22,.2,.24)],[.07,.085],LEA)]
    else:
        s+=[sweep([(hx,hy-.06,hz+.02),(hx,hy+.12,hz-.03)],[.022]*2,LEA,RARM),sweep([(hx,hy+.12,hz-.09),(hx,hy+.12,hz+.04)],[.02]*2,(.6,.45,.15),RARM,mat=2),
            sweep([(hx,hy+.12,hz-.03),(hx,hy+.4,hz-.1),(hx,hy+.68,hz-.09),(hx,hy+.92,hz+.02)],[.034,.032,.026,.004],(.75,.77,.8),RARM,mat=2,flat=.22)]
        if not hero: s.append(disc(O(-.42,.18,-.2),.32,W,LARM,team=1))
    if hero: s+=[cloak(12,14),sweep([O(0,1.0,0),O(0,1.14,.02),O(0,1.18,.1),O(0,1.08,.2)],[.012,.03,.035,.008],(.55,.06,.05)),disc(O(-.44,.18,-.18),.33,(.05,.12,.33),LARM)]
    return [(g,.032,5),(f,.022,3)],s

def build(job):
    name,sdf,extra,tris=job; tot=sum(w for *_,w in sdf); parts=[g.mesh(v*(1 if tris>5000 else 1.15),int(tris*w/tot)) for g,v,w in sdf]
    if tris<900: extra=[e for e in extra if len(e[0])>15]
    parts+=extra; V,N,F,A=[],[],[],[]; o=0
    for v,n,f,a in parts: V.append(v);N.append(n);F.append(f+o);A.append(a);o+=len(v)
    V,N,F,A=map(np.vstack,(V,N,F,A)); F=F[:,::-1]  if False else F
    chunks=[(V.astype('<f4'),'VEC3','POSITION'),(N.astype('<f4'),'VEC3','NORMAL'),(np.c_[A[:,:3],np.ones(len(V))].astype('<f4'),'VEC4','COLOR_0'),(A[:,3:5].astype('<f4'),'VEC2','TEXCOORD_0'),(np.c_[A[:,5],np.zeros(len(V))].astype('<f4'),'VEC2','TEXCOORD_1')]
    b=b'';views=[];acc=[];att={}
    for d,t,k in chunks:
        a={'bufferView':len(views),'componentType':5126,'count':len(d),'type':t}
        if k=='POSITION': a['min']=d.min(0).tolist();a['max']=d.max(0).tolist()
        att[k]=len(acc);acc.append(a);r=d.tobytes();views.append({'buffer':0,'byteOffset':len(b),'byteLength':len(r)});b+=r
    r=F.astype('<u4').tobytes();acc.append({'bufferView':len(views),'componentType':5125,'count':F.size,'type':'SCALAR'});views.append({'buffer':0,'byteOffset':len(b),'byteLength':len(r)});b+=r
    j=json.dumps({'asset':{'version':'2.0'},'scene':0,'scenes':[{'nodes':[0]}],'nodes':[{'mesh':0,'name':name}],'meshes':[{'name':name,'primitives':[{'attributes':att,'indices':len(acc)-1}]}],'buffers':[{'byteLength':len(b)}],'bufferViews':views,'accessors':acc}).encode(); j+=b' '*(-len(j)%4)
    open(f'model/{name}.glb','wb').write(struct.pack('<4sIIII',b'glTF',2,28+len(j)+len(b),len(j),0x4E4F534A)+j+struct.pack('<II',len(b),0x004E4942)+b)
    return f'{name}: {len(F)} uchburchak'
def plus(a,b): return a[0]+b[0],a[1]+b[1]
if __name__=='__main__':
    H,HA=horse(),horse(True); J=[]
    def add(n,p,near,far): J.append((n,*p,near)); far and J.append((n+'_uzoq',*p,far))
    add('temur',plus(HA,person(1.62,True,hero=True)),16000,0)
    add('otliq',plus(H,person(1.62,True)),3200,650)
    add('kamonchi',plus(H,person(1.62,True,bow=True,hat=True)),3000,650)
    with ProcessPoolExecutor(4) as e:
        for r in e.map(build,J): print(r)
