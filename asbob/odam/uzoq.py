"""Uzoqdan ko'rinadigan modellar: har bo'lak (yuz, salla, chopon, etik...) o'z ulushi bilan alohida yengillashadi, shunda bosh ham, ot tanasi ham yo'qolib qolmaydi.
python3 asbob/odam/uzoq.py <papka> <libmeshoptimizer.so>   (oldin va keyin: asbob/odam/uzoq.gd)"""
import sys,os,glob,ctypes,struct,numpy as np,scipy.sparse as sp
from scipy.sparse.csgraph import connected_components
P0,LIB=sys.argv[1:3]; MO=ctypes.CDLL(os.path.abspath(LIB)); MO.meshopt_simplifyWithAttributes.restype=MO.meshopt_simplifySloppy.restype=ctypes.c_size_t; Z=ctypes.c_size_t; P=lambda a:a.ctypes.data_as(ctypes.c_void_p)
def oq(f):
    b=open(f,'rb').read(); n=struct.unpack('<i',b[:4])[0]; o=4; r=[]
    for k,t in((3,'<f4'),(3,'<f4'),(4,'<f4'),(2,'<f4'),(4,'u1'),(4,'u1')): s=n*k*np.dtype(t).itemsize; r.append(np.frombuffer(b[o:o+s],t).reshape(n,k)); o+=s
    return *r,np.frombuffer(b[o:],'<u4').reshape(-1,3)
def yengil(p,n,uv,t,soni,mato):
    if len(t)<=soni: return t
    v,i=np.unique(t,return_inverse=True); t_=np.ascontiguousarray(i.reshape(-1,3),'u4'); q=p[v]; p_=np.ascontiguousarray(q+mato*np.c_[np.sin(q[:,1]*34+1),0*q[:,0],np.sin(q[:,1]*46+q[:,0]*17)+np.sin(q[:,0]*41)],'f'); a_=np.ascontiguousarray(np.c_[n[v],uv[v]],'f'); aw=np.array([.12,.12,.12,.3,.3],'f'); d=np.zeros(t_.size,'u4'); e=ctypes.c_float()
    r=MO.meshopt_simplifyWithAttributes(P(d),P(t_),Z(t_.size),P(p_),Z(len(v)),Z(12),P(a_),Z(20),P(aw),Z(5),None,Z(soni*3),ctypes.c_float(1.),ctypes.c_uint(0),ctypes.byref(e))
    if not 0<r<=soni*3*(1.4 if soni<60 else 4): # yirik bo'lak (ot tanasi) shaklini yo'qotmasin
        d2=np.zeros(t_.size,'u4'); r2=MO.meshopt_simplifySloppy(P(d2),P(t_),Z(t_.size),P(p_),Z(len(v)),Z(12),None,Z(soni*3),ctypes.c_float(1.),ctypes.byref(e))
        if r2 or not r: d,r=d2,r2
    return v[d[:r].reshape(-1,3)] if r else t[:0]
def bolaklar(p,t):
    _,g=np.unique(np.round(p,4),axis=0,return_inverse=True); T=g.ravel()[t]; m=T.max()+1; A=sp.coo_matrix((np.ones(len(T)*2),(np.r_[T[:,0],T[:,1]],np.r_[T[:,1],T[:,2]])),(m,m)); l=connected_components(A,False)[1][T[:,0]]; return [t[l==i] for i in np.unique(l)]
def yasa(M,soni,mayda,bosh):
    p,n,tg,uv,c0,c1,t=M; B=bolaklar(p,t); yu=np.array([np.linalg.norm(np.cross(p[b[:,1]]-p[b[:,0]],p[b[:,2]]-p[b[:,0]]),axis=1).sum()/2 for b in B]); bo=np.array([bosh and np.bincount(c0[b][:,:,0].ravel()).argmax()==2 for b in B]); k=(yu>mayda)|(bo&(yu>mayda*.4)); B=[b for b,q in zip(B,k) if q]; yu,bo=yu[k],bo[k]
    w=yu**.62*np.where(bo,2.2,1.); q=np.minimum(np.maximum(8,soni*w/w.sum()),[len(b) for b in B]).astype(int); R=np.vstack([yengil(p,n,uv,b,int(s),.012 if y>.6 else 0.) for b,s,y in zip(B,q,yu)]); return R,len(B),[len(b) for b in B if not len(b)]
for f in sorted(glob.glob(P0+'/*_0.ol')):
    nom=os.path.basename(f)[:-5]; te,ot=nom=='temur',nom=='ot'; r=[nom]
    for u,soni,mayda in((1,4200,.0008),(2,900,.004),(3,310,.012)):
        if u==1 and not te: continue
        if u==3 and ot: soni,mayda=520,.01
        if u>1 and te: soni,mayda=(2200,1200)[u-2],(.002,.004)[u-2]
        mb=0 if te else 1; M=oq(f'{P0}/{nom}_{mb}.ol'); t,k,_=yasa(M,soni,mayda,not ot); v,i=np.unique(t,return_inverse=True); open(f'{P0}/{nom}_{u}.qoy','wb').write(struct.pack('<2i',mb,len(v))+v.astype('<i4').tobytes()+i.astype('<i4').tobytes()); r.append(f'{u}: {len(t)} uchb {k} bo\'lak')
        # bosh, gavda va oyoq joyida turibdimi
        y=M[0][t].reshape(-1,3,3).mean(1)[:,1]; A=np.linalg.norm(np.cross(M[0][t[:,1]]-M[0][t[:,0]],M[0][t[:,2]]-M[0][t[:,0]]),axis=1)/2; e=M[0][M[6]]; Ae=np.linalg.norm(np.cross(e[:,1]-e[:,0],e[:,2]-e[:,0]),axis=1)/2; h=M[0][:,1].max(); ye=e.mean(1)[:,1]; q=[A[(y>a*h)&(y<=b*h)].sum()/max(1e-6,Ae[(ye>a*h)&(ye<=b*h)].sum()) for a,b in((0,.3),(.3,.8),(.8,1.01))]; r.append('yuza %.2f %.2f %.2f'%tuple(q)); assert min(q)>.35,(nom,u,q)
    print(*r)
