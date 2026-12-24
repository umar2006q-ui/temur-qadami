"""Yaqin o't tupi: 26 ta ingichka, uchi egilgan barg (oldin 9 ta yo'g'on edi). Gul qismi eski modeldan olinadi (asbob/ot.py).
python3 asbob/ot_zich.py -> model/ot.glb, model/ot_uzoq.glb (uv: tus, balandlik; rang: barg rangi)"""
import json,struct,numpy as np
M='model/'
def oqi(f):
    b=open(f,'rb').read(); n=struct.unpack('<I',b[12:16])[0]; j=json.loads(b[20:20+n]); d=b[28+n:]; p=j['meshes'][0]['primitives'][0]
    def a(i): x=j['accessors'][i]; v=j['bufferViews'][x['bufferView']]; t={5126:'<f4',5125:'<u4',5123:'<u2',5121:'u1'}[x['componentType']]; k={'VEC3':3,'VEC4':4,'VEC2':2,'SCALAR':1}[x['type']]; assert 'byteStride' not in v; return np.frombuffer(d,t,x['count']*k,v.get('byteOffset',0)+x.get('byteOffset',0)).reshape(-1,k)
    return j,{k:a(v).astype(float)/(255 if a(v).dtype==np.uint8 else 65535 if a(v).dtype==np.uint16 else 1) for k,v in p['attributes'].items()},a(p['indices']).ravel().astype(int).reshape(-1,3)
def yoz(f,A,F):
    bs=b'';V=[];C=[]
    for k,x in A.items(): y=x.astype('<f4').tobytes(); C.append(dict(bufferView=len(V),componentType=5126,count=len(x),type='VEC%d'%x.shape[1],**(dict(min=x.min(0).tolist(),max=x.max(0).tolist()) if k=='POSITION' else {}))); V.append(dict(buffer=0,byteOffset=len(bs),byteLength=len(y),target=34962)); bs+=y
    y=F.astype('<u2').tobytes(); y+=b'\0'*(-len(y)%4); C.append(dict(bufferView=len(V),componentType=5123,count=F.size,type='SCALAR')); V.append(dict(buffer=0,byteOffset=len(bs),byteLength=F.size*2,target=34963)); bs+=y
    j=json.dumps(dict(asset=dict(version='2.0'),scene=0,scenes=[dict(nodes=[0])],nodes=[dict(mesh=0,name='ot')],meshes=[dict(name='ot',primitives=[dict(attributes={k:i for i,k in enumerate(A)},indices=len(A))])],accessors=C,bufferViews=V,buffers=[dict(byteLength=len(bs))])).encode(); j+=b' '*(-len(j)%4)
    open(f,'wb').write(struct.pack('<4sIIII',b'glTF',2,28+len(j)+len(bs),len(j),0x4E4F534A)+j+struct.pack('<II',len(bs),0x004E4942)+bs)
def barg(r,n,en,tol):
    W=[];N=[];U=[];C=[];F=[]
    for i in range(n):
        a,b,g=r.random(3)*6.283; u=np.sqrt(r.random())*.40; o=np.array([np.cos(a)*u,0,np.sin(a)*u]); h=r.uniform(.24,.60)*(1-.35*u/.40); e=r.uniform(.08,.34)*h/.4; y=np.array([np.cos(b),0,np.sin(b)]); d=np.cross(y,[0,1,0]); d=d*np.cos(.5*g)+y*np.sin(.5*g)*.5; q=len(W); x=r.random(); c=r.uniform(.42,1.,1)*np.array([1,1,.92]); m=np.cross(d,[0,1,0])
        for s in(0,.55,1.):
            p=o+y*e*s**2.1+np.array([0,h*(s-.16*e/h*s**3),0])
            for z in((-1,1) if s<1 else (0,)): W.append(p+d*z*en*(1 if s==0 else .72)); N.append(m); U.append([x,s]); C.append([*c,0])
        F+=[[q,q+1,q+3],[q,q+3,q+2],[q+2,q+3,q+4]] if i<tol else [[q,q+1,q+4]]
    return [np.array(x) for x in(W,N,U,C,F)]
r=np.random.default_rng(7)
for f,n,en,tol in(('ot',26,.0100,14),('ot_uzoq',20,.0190,0)):
    j,A,F=oqi(M+f+'.glb'); gul=A['TEXCOORD_0'][:,0]>=1.5; gi=np.flatnonzero(gul); yn=np.full(len(gul),-1); yn[gi]=np.arange(len(gi)); GF=yn[F[gul[F].all(1)]]
    W,N,U,C,T=barg(r,n,en,tol); k=len(W)
    B=dict(POSITION=np.r_[W,A['POSITION'][gi]],NORMAL=np.r_[N,A['NORMAL'][gi]],COLOR_0=np.r_[C,A['COLOR_0'][gi]],TEXCOORD_0=np.r_[U,A['TEXCOORD_0'][gi]],TEXCOORD_1=np.r_[np.zeros((k,2)),A['TEXCOORD_1'][gi]])
    T=np.r_[T,GF+k]; yoz(M+f+'.glb',B,T); print(f,len(B['POSITION']),'nuqta',len(T),'uchburchak, eski barg rangi',A['COLOR_0'][~gul].mean(0).round(2))
