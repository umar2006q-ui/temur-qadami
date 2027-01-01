import json,struct,numpy as np
NOM=dict(POSITION='VEC3',NORMAL='VEC3',COLOR_0='VEC4',TEXCOORD_0='VEC2',TEXCOORD_1='VEC2')
def oqi(f):
    b=open(f,'rb').read(); n=struct.unpack('<I',b[12:16])[0]; j=json.loads(b[20:20+n]); d=b[28+n:]; p=j['meshes'][0]['primitives'][0]
    def a(i):
        x=j['accessors'][i]; v=j['bufferViews'][x['bufferView']]; t={5126:'<f4',5125:'<u4',5123:'<u2',5121:'u1'}[x['componentType']]; k={'VEC3':3,'VEC4':4,'VEC2':2,'SCALAR':1}[x['type']]; r=np.frombuffer(d,t,x['count']*k,v.get('byteOffset',0)+x.get('byteOffset',0)).reshape(-1,k); return r.astype('f4')/{'u1':255,'<u2':65535}[t] if x.get('normalized') else r
    return {k:np.array(a(v)) for k,v in p['attributes'].items()},a(p['indices']).astype(int).reshape(-1,3)
def yoz(f,D,F):
    b=b'';vw=[];ac=[];at={}
    for k,d in D.items():
        d=np.asarray(d,'<f4'); a=dict(bufferView=len(vw),componentType=5126,count=len(d),type=NOM[k])
        if k=='POSITION': a.update(min=d.min(0).tolist(),max=d.max(0).tolist())
        at[k]=len(ac); ac.append(a); r=d.tobytes(); vw.append(dict(buffer=0,byteOffset=len(b),byteLength=len(r))); b+=r
    r=np.asarray(F,'<u4').tobytes(); ac.append(dict(bufferView=len(vw),componentType=5125,count=int(np.size(F)),type='SCALAR')); vw.append(dict(buffer=0,byteOffset=len(b),byteLength=len(r))); b+=r; n=f.split('/')[-1][:-4]
    js=json.dumps(dict(asset=dict(version='2.0'),scene=0,scenes=[dict(nodes=[0])],nodes=[dict(mesh=0,name=n)],meshes=[dict(name=n,primitives=[dict(attributes=at,indices=len(ac)-1)])],buffers=[dict(byteLength=len(b))],bufferViews=vw,accessors=ac)).encode(); js+=b' '*(-len(js)%4)
    open(f,'wb').write(struct.pack('<4sIIII',b'glTF',2,28+len(js)+len(b),len(js),0x4E4F534A)+js+struct.pack('<II',len(b),0x004E4942)+b)
