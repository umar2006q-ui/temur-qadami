"""Daraxt modellarini joyida yaxshilaydi (qala.py va orman.py dan keyin): shoxlarning bir qismi ko'ndalang buriladi (hajm, yuk qo'shilmaydi), toj ichida soya,
uzoq surat shu modeldan silliq qayta olinadi va bitta tekislik bo'ladi (kameraga shaderda qaraydi). python3 asbob/daraxt.py; qayta ishlatsa bo'ladi: tayyor modelda UV2.y = 2"""
import json,struct,numpy as np
from PIL import Image
from multiprocessing import Pool
from scipy.sparse import coo_matrix; from scipy.sparse.csgraph import connected_components as cc
from scipy.ndimage import gaussian_filter as gf
NOM=dict(POSITION='VEC3',NORMAL='VEC3',COLOR_0='VEC4',TEXCOORD_0='VEC2',TEXCOORD_1='VEC2'); SS=4
def oqi(n):
    b=open(f'model/{n}.glb','rb').read(); L=struct.unpack('<I',b[12:16])[0]; j=json.loads(b[20:20+L]); B=b[28+L:]; p=j['meshes'][0]['primitives'][0]
    def A(i): a=j['accessors'][i]; v=j['bufferViews'][a['bufferView']]; k=int((a['type'][-1:]).replace('R','1')); return np.frombuffer(B,{5126:'<f4',5125:'<u4'}[a['componentType']],a['count']*k,v.get('byteOffset',0)).reshape(-1,k).copy()
    return {k:A(i) for k,i in p['attributes'].items()},A(p['indices']).reshape(-1,3)
def yoz(n,D,F):
    b=b'';vw=[];ac=[];at={}
    for k,d in D.items():
        d=np.asarray(d,'<f4'); a=dict(bufferView=len(vw),componentType=5126,count=len(d),type=NOM[k])
        if k=='POSITION': a.update(min=d.min(0).tolist(),max=d.max(0).tolist())
        at[k]=len(ac); ac.append(a); r=d.tobytes(); vw.append(dict(buffer=0,byteOffset=len(b),byteLength=len(r))); b+=r
    r=np.asarray(F,'<u4').tobytes(); ac.append(dict(bufferView=len(vw),componentType=5125,count=np.size(F),type='SCALAR')); vw.append(dict(buffer=0,byteOffset=len(b),byteLength=len(r))); b+=r
    js=json.dumps(dict(asset=dict(version='2.0'),scene=0,scenes=[dict(nodes=[0])],nodes=[dict(mesh=0,name=n)],meshes=[dict(name=n,primitives=[dict(attributes=at,indices=len(ac)-1)])],buffers=[dict(byteLength=len(b))],bufferViews=vw,accessors=ac)).encode(); js+=b' '*(-len(js)%4)
    open(f'model/{n}.glb','wb').write(struct.pack('<4sIIII',b'glTF',2,28+len(js)+len(b),len(js),0x4E4F534A)+js+struct.pack('<II',len(b),0x004E4942)+b)
AT={k:np.asarray(Image.open(f'rasm/{k}.png'),float)/255 for k in('daraxt','orman')}
ss=lambda a,b,x:(lambda t:t*t*(3-2*t))(np.clip((x-a)/(b-a),0,1))
def ish(a): # ulush: shoxlarning shunchasi ko'ndalang buriladi
    k,ulush=a
    r=np.random.default_rng(k); D,F=oqi(f'daraxt{k}'); V,U=D['POSITION'],D['TEXCOORD_0']; J=[]
    m=U[F].mean(1); barg=(m[:,0]<.25)|(m[:,0]>.5)|((m[:,0]<.5)&((m[:,1]<.5) if k>6 else (m[:,1]>.5)))
    l=cc(coo_matrix((np.ones(len(F)*3),(F.ravel(),np.roll(F,1,1).ravel())),(len(V),)*2))[1]
    if not (D['TEXCOORD_1'][:,1]>1.5).any(): # burilgan model qayta burilmaydi
        for c in np.unique(l[F[barg][:,0]]):
            if r.random()>=ulush: continue
            i=l==c; m0=V[i].mean(0); q=V[i]-m0; a=np.linalg.svd(q,full_matrices=False)[2][0]; t=np.pi/2+r.uniform(-.3,.3); V[i]=m0+q*np.cos(t)+np.cross(a,q)*np.sin(t)+np.outer(q@a,a)*(1-np.cos(t))
        D['TEXCOORD_1'][:,1]=2
    # soya: toj ichida va ostida qorong'i, chetida va tepasida yorug'
    V=D['POSITION']; b=V[np.unique(F[barg])]; y0,y1=np.percentile(b[:,1],[2,99]); h=np.linspace(y0,y1,9); e=max(.05,(y1-y0)*.12); ox=b[:,[0,2]].mean(0); rb=np.hypot(*(b[:,[0,2]]-ox).T); R=np.array([np.percentile(rb[np.abs(b[:,1]-q)<e],88) if (np.abs(b[:,1]-q)<e).sum()>5 else rb.max()*.3 for q in h])
    t=np.maximum(np.hypot(*(V[:,[0,2]]-ox).T)/np.maximum(np.interp(V[:,1],h,R),.04),((V[:,1]-y0)/(y1-y0)).clip(0)**1.5*1.05); w=.34+.66*ss(.25,1.,t); w=np.where(V[:,1]<y0,.8,w)*(.82+.18*ss(y0,y1,V[:,1])); D['COLOR_0'][:]=w[:,None]; yoz(f'daraxt{k}',D,F)
    # uzoq surat: katta o'lchamda chizilib, yumshoq kichraytiriladi
    at='orman' if k>6 else 'daraxt'; T=AT[at]; Q,_=oqi(f'daraxt{k}_uzoq'); q=Q['TEXCOORD_0'][:4]*[2048,1024]; en=np.ptp(Q['POSITION'][:4],0)[[0,2]].max(); W_,H_=(341,340) if k>6 else (512,512) if k!=3 else (0,0)
    if W_==0: x0,y0_=int(round(q[:,0].min()))-2,int(round(q[:,1].min()))-2; W_,H_=int(round(np.ptp(q[:,0])))+4,int(round(np.ptp(q[:,1])))+4
    else: x0,y0_=int(round(q[:,0].min()))-2,int(round(q[:,1].min()))-2
    P=V[F]; ar=np.linalg.norm(np.cross(P[:,1]-P[:,0],P[:,2]-P[:,0]),axis=1); U=D['TEXCOORD_0']
    for z in((0,1) if k>6 else (0,)):
        buf=np.zeros((H_*SS*W_*SS,4)); dep=np.full(H_*SS*W_*SS,-9.)
        for _ in range(5):
            i=r.choice(len(F),5000000,p=ar/ar.sum()); s=np.sqrt(r.random(len(i))); g=r.random(len(i)); B_=np.c_[1-s,s*(1-g),s*g][...,None]; p=(P[i]*B_).sum(1); u=(U[F[i]]*B_).sum(1); so=(w[F[i]]*B_[...,0]).sum(1); c=T[np.clip(u[:,1]*1024,0,1023).astype(int),np.clip(u[:,0]*2048,0,2047).astype(int)]; j=(c[:,3]>.5)&(p[:,1]>=0)&(p[:,1]<=1); p,c,so=p[j],c[j],so[j]
            a_,d=(p[:,0],p[:,2]) if z==0 else (p[:,2],-p[:,0]); X=np.clip((a_/en+.5)*W_*SS,0,W_*SS-1).astype(int); Y=np.clip((1-p[:,1])*H_*SS,0,H_*SS-1).astype(int); i=Y*W_*SS+X; o=np.argsort(d); i,d,c,so=i[o],d[o],c[o],so[o]; ox_=np.unique(i[::-1],return_index=True); j=len(i)-1-ox_[1]; i=ox_[0]; g=d[j]>dep[i]; i,j=i[g],j[g]; dep[i]=d[j]; buf[i]=np.c_[c[j][:,:3]*so[j][:,None],np.ones(len(j))]
        im=buf.reshape(H_,SS,W_,SS,4).mean((1,3)); im[...,:3]/=np.maximum(im[...,3:],1e-3); im[...,3]=np.clip(im[...,3]*1.6,0,1); xz=x0+z*342; J.append((at,y0_,xz,im))
    h=en/2; q=q/[2048,1024]; q=np.array([[q[:,0].min(),q[:,1].max()],[q[:,0].max(),q[:,1].max()],[q[:,0].max(),q[:,1].min()],[q[:,0].min(),q[:,1].min()]])
    yoz(f'daraxt{k}_uzoq',dict(POSITION=[[-h,0,0],[h,0,0],[h,1,0],[-h,1,0]],NORMAL=[[0,0,1]]*4,COLOR_0=np.ones((4,4)),TEXCOORD_0=q,TEXCOORD_1=[[1,0]]*4),[[0,1,2],[0,2,3]]); print(k,len(F),'uchb',len(V),'nuqta, soya',w.min().round(2),'surat',x0,y0_,W_,H_)
    return J
with Pool(4) as p:
    for J in p.map(ish,((0,.35),(1,.35),(2,0),(3,0),(7,.2),(8,.2),(9,0)),chunksize=1):
        for at,y,x,im in J: AT[at][y:y+im.shape[0],x:x+im.shape[1]]=im
for k,a in AT.items(): a=a*255; op=a[...,3:]/255; o=a[...,:3]*op; b=np.dstack([gf(o[...,i],6) for i in range(3)])/np.maximum(gf(op[...,0],6),1e-3)[...,None]; a[...,:3]=np.where(op>.35,a[...,:3],b); Image.fromarray(a.clip(0,255).astype('u1')).save(f'rasm/{k}.png')
