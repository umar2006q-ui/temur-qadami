"""Temur dubulg'asining orqasiga zirh to'r (aventail) qo'shadi: soddalashtirishda yirtilgan bo'yin to'sig'i o'rniga. model/temur.glb va temurp.glb ni joyida yangilaydi; ikki marta ishlatilsa qayta qo'shmaydi"""
import json,struct,numpy as np
def tur(nom,sy,sz):
    b=open(f'model/{nom}.glb','rb').read(); n=struct.unpack('<I',b[12:16])[0]; j=json.loads(b[20:20+n]); B=bytearray(b[28+n:]); p=j['meshes'][0]['primitives'][0]
    if j['asset'].get('extras')=='tur': return print(nom,'tayyor')
    def ol(i):
        a=j['accessors'][i]; v=j['bufferViews'][a['bufferView']]; k={'SCALAR':1,'VEC2':2,'VEC3':3,'VEC4':4}[a['type']]; return np.frombuffer(bytes(B),'<f4' if a['componentType']==5126 else '<u4',a['count']*k,v.get('byteOffset',0)).reshape(-1,k)
    D={k:ol(i) for k,i in p['attributes'].items()}; F=ol(p['indices']).reshape(-1); N0=len(D['POSITION'])
    m,q=21,6; T=np.linspace(-1.42,1.42,m); V=[];N=[];U=[];G=[]
    for i in range(q):
        t=i/(q-1); y=1.692-.185*t-.012*np.sin(np.abs(T)*1.1)*t; R=np.array([.121+.055*t**1.4,.128+.060*t**1.4]); bur=1+.022*t*np.cos(T*13) # burmalari
        V+=[(np.sin(a)*R[0]*w+0.,yy+sy,np.cos(a)*R[1]*w-.012+sz) for a,yy,w in zip(T,y,bur)]; N+=[(np.sin(a)*.95,.3,np.cos(a)*.95) for a in T]
        U+=[((4+.03+.94*k/(m-1))/6,(4+.05+.55*t)/6) for k in range(m)]
    for i in range(q-1):
        for k in range(m-1): a=N0+i*m+k; G+=[a,a+m,a+1,a+1,a+m,a+m+1]
    c=len(V); N=np.array(N); N/=np.linalg.norm(N,axis=1,keepdims=True); yangi=dict(POSITION=V,NORMAL=N,TEXCOORD_0=U,TEXCOORD_1=np.zeros((c,2)),COLOR_0=np.tile([0,0,0,1.],(c,1)))
    b=b'';vw=[];ac=[];at={}
    for k,d in D.items():
        d=np.r_[d,np.array(yangi[k],'<f4')].astype('<f4'); a={'bufferView':len(vw),'componentType':5126,'count':len(d),'type':j['accessors'][p['attributes'][k]]['type']}
        if k=='POSITION': a.update(min=d.min(0).tolist(),max=d.max(0).tolist())
        at[k]=len(ac); ac.append(a); r=d.tobytes(); vw.append(dict(buffer=0,byteOffset=len(b),byteLength=len(r))); b+=r
    r=np.r_[F,np.array(G,'<u4')].astype('<u4').tobytes(); ac.append(dict(bufferView=len(vw),componentType=5125,count=len(r)//4,type='SCALAR')); vw.append(dict(buffer=0,byteOffset=len(b),byteLength=len(r))); b+=r
    p.update(attributes=at,indices=len(ac)-1); j.update(accessors=ac,bufferViews=vw,buffers=[dict(byteLength=len(b))]); j['asset']['extras']='tur'
    js=json.dumps(j,separators=(',',':')).encode(); js+=b' '*(-len(js)%4)
    open(f'model/{nom}.glb','wb').write(struct.pack('<4sIIII',b'glTF',2,28+len(js)+len(b),len(js),0x4E4F534A)+js+struct.pack('<II',len(b),0x004E4942)+b); print(nom,c,'nuqta')
tur('temurp',0,0); tur('temur',.7165,.22)
