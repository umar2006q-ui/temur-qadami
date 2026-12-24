import sys,numpy as np,cv2,json
from scipy.spatial.transform import Rotation as Ro
def teri(nom,lod,k,f): # k klip nomi, f faza
    d=np.load(f'g/{nom}.npz'); J=json.load(open(f'g/{nom}.json')); A=d['A']; c=J['klip'].index(k)*33; x=c+f*32; i=int(min(x,c+31)); r=x-i; q=A[0::2,i]*(1-r)+A[0::2,i+1]*r; t=A[1::2,i,:3]*(1-r)+A[1::2,i+1,:3]*r; q/=np.linalg.norm(q,axis=1,keepdims=True); R=Ro.from_quat(q).as_matrix(); G=np.array([[-1,0,0],[0,0,1.],[0,1,0]]); p=d[f'p{lod}']@G.T; z=d['asos']; w=d[f'w{lod}']; o=np.argsort(-w,1)[:,:4]; v=np.take_along_axis(w,o,1); v/=v.sum(1,keepdims=True)
    P=sum(v[:,j,None]*(np.einsum('nij,nj->ni',R[o[:,j]],p-z[o[:,j]])+t[o[:,j]]) for j in range(4)); return P,d[f't{lod}'],d[f'u{lod}']
RS={}
def chiz(im,P,t,u,nom,burch,mx,my,k):
    if nom not in RS: RS[nom]=cv2.imread(f'g/{nom}.png')
    T=RS[nom]; c=u[t].mean(1); col=T[((1-c[:,1])*T.shape[0]).astype(int).clip(0,T.shape[0]-1),(c[:,0]*T.shape[1]).astype(int).clip(0,T.shape[1]-1)].astype(float); a=np.radians(burch); X=P[:,0]*np.cos(a)+P[:,2]*np.sin(a); Z=-P[:,0]*np.sin(a)+P[:,2]*np.cos(a); q=np.c_[X,P[:,1],Z]; e=q[t]; n=np.cross(e[:,1]-e[:,0],e[:,2]-e[:,0]); n/=np.linalg.norm(n,axis=1,keepdims=True)+1e-9; n*=np.sign(n[:,2:]+1e-9); s=(.45+.75*np.clip(n@np.array([.4,.6,.7]),0,1))[:,None]; return e,np.minimum(255,col*s*1.35+12)
def kadr(L,burch,W=230,Hh=250,k=110,mx=115,my=235): # L: [(nom,lod,klip,faza)]
    im=np.full((Hh,W,3),(120,110,100),'u1'); E=[];C=[]
    for l in L: P,t,u=teri(*l); e,c=chiz(im,P,t,u,l[0],burch,mx,my,k); E.append(e);C.append(c)
    E=np.concatenate(E);C=np.concatenate(C); o=np.argsort(E[:,:,2].mean(1)); xy=np.stack([mx+E[...,0]*k,my-E[...,1]*k],-1); cv2.line(im,(0,my),(W,my),(70,70,70),1)
    for i in o: cv2.fillConvexPoly(im,(xy[i]*16).round().astype('i4'),tuple(C[i]),shift=4)
    return im
if __name__=='__main__':
    nom=sys.argv[1]; ks=sys.argv[2].split(','); b=float(sys.argv[3]); ot=len(sys.argv)>4 and sys.argv[4]!='-'; lod=int(sys.argv[5]) if len(sys.argv)>5 else 1; Q={'ottik':'tik','otyur':'qadam','otyort':'yort','otchop':'chop','otzarba':'tik','otsakra':'sakra','min':'tik','otyiqil':'tik'}
    rows=[]
    for k in ks:
        r=[]
        for f in(0,.125,.25,.375,.5,.625,.75,.875): L=[(nom,lod,k,f)]+([('ot',lod,Q[k],f)] if ot else []); r.append(kadr(L,b,k=78 if ot else 105,W=260 if ot else 210,mx=130 if ot else 105))
        rows.append(np.hstack(r))
    cv2.imwrite(f'r/k_{nom}.png',np.vstack(rows))
