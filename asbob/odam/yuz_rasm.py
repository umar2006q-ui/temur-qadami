"""Yuz teksturasi: MakeHuman (CC0) fotosurat terisi 1:1 piksel, qosh tuklari, kiprik chizig'i, soqol osti, ajin normali. bitta.py ishlatadi"""
import numpy as np,cv2
from scipy.interpolate import LinearNDInterpolator
from scipy.spatial import cKDTree
W=np.load('mh/win.npz'); A0=(.747,.350,.996,.598) # yuz oynasi (xom uv: u0,v0,u1,v1)
B0=(.615,0.,1.,1.); C0=(0.,0.,.625,1.)
TERI=dict(nayza='young_asian_male',qilich='young_caucasian_male2',bahodir='middleage_asian_male',kamon='young_caucasian_male',chavandoz='middleage_caucasian_male',amir='middleage_caucasian_male',bobo='old_caucasian_male',mogul='old_asian_male',xitoy='young_asian_male',usmonli='middleage_caucasian_male',savdogar='middleage_asian_male',dehqon='old_asian_male',temirchi='middleage_caucasian_male',olim='old_asian_male',vazir='old_caucasian_male',nogora='young_caucasian_male',chopon='middleage_asian_male',temur='middleage_asian_male')
SILLIQ=('ona','qiz','bola'); OQ=('bobo','olim','vazir')
Q1=([70,63,105,66,107],[46,53,52,65,55]); Q2=([300,293,334,296,336],[276,283,282,295,285])
K1=([33,246,161,160,159,158,157,173,133],[33,7,163,144,145,153,154,155,133]); K2=([263,466,388,387,386,385,384,398,362],[263,249,390,373,374,380,381,382,362])
def lm_uv(): # mediapipe nuqtalarining MakeHuman uv dagi o'rni
    U=[];m={};g=None
    for l in open('mh/base.obj'):
        a=l.split()
        if not a: continue
        if a[0]=='vt': U.append([float(x) for x in a[1:3]])
        elif a[0]=='g': g=a[1]
        elif a[0]=='f' and g=='body':
            for x in a[1:]:
                v,t=x.split('/')[:2]
                if U[int(t)-1][0]>.62: m[int(v)-1]=int(t)-1
    q=np.load('mh/lmtopo.npz'); U=np.array(U); i=np.vectorize(lambda v:m.get(v,-1))(q['i']); e=U[i]; L=(e*q['k'][...,None]).sum(1)/q['k'].sum(1,keepdims=True); L[(i<0).any(1)|((e.max(1)-e.min(1)).max(1)>.03)]=np.nan # ichki qovoq nuqtalari boshqa bo'lakda
    for k in K1+K2: a=L[k]; o=np.linalg.norm(a-np.nanmedian(a,0),axis=1)>.035; L[np.array(k)[o]]=np.nan
    return L
def egri(p,t): # nuqtalardan silliq chiziq
    s=np.r_[0,np.cumsum(np.linalg.norm(np.diff(p,axis=0),axis=1))]; s/=s[-1]; return np.stack([np.interp(t,s,p[:,k]) for k in(0,1)],-1)
def yuz(nom,teri_u,teri_t,teri_p,ildiz,tus,FA,FB,FC,S_,H_,soqol_tus):
    """-> uv (atlas), {R,N,O} bo'laklar ro'yxati [(joy,rasm,normal,orm)]"""
    rn=np.random.default_rng(sum(map(ord,nom))); u=teri_u*(W['b']-W['a'])+W['a']; te=cv2.imread(f"mh/{TERI.get(nom,'young_asian_male')}.jpg")[...,::-1].astype('f'); T=te.shape[0]
    def kes(r,w,h,k=1): x0,x1=r[0]*T,r[2]*T; y0,y1=(1-r[3])*T,(1-r[1])*T; X,Y=np.meshgrid(x0+(np.arange(w*k)+.5)/(w*k)*(x1-x0)-.5,y0+(np.arange(h*k)+.5)/(h*k)*(y1-y0)-.5); im=te if (x1-x0)/(w*k)<1.3 else cv2.GaussianBlur(te,(0,0),.45*(x1-x0)/(w*k)); return cv2.remap(im,X.astype('f'),Y.astype('f'),cv2.INTER_CUBIC,borderMode=cv2.BORDER_REPLICATE)
    x0,y0,x1,y1=FA; w,h=x1-x0,y1-y0; k=2; R=kes(A0,w,h,k)
    med=np.median(R[int(h*k*.3):int(h*k*.7),int(w*k*.1):int(w*k*.3)].reshape(-1,3),0); med=np.maximum(med,30); nis=np.asarray(tus,float)/med # peshona rangidan odam rangiga
    yum=cv2.GaussianBlur(R,(0,0),14); det=R-yum; R=med+(yum-med)*.85+det*(.55 if nom in SILLIQ else 1.35); R=(R*nis).clip(0,255)
    L=lm_uv(); P=lambda i:(lambda q:q[~np.isnan(q[:,0])])(np.c_[(L[i,0]-A0[0])/(A0[2]-A0[0])*w*k,(A0[3]-L[i,1])/(A0[3]-A0[1])*h*k])
    qr=np.array([186,178,168.] if nom in OQ else [44,33,26.] if nom not in('kamon','nogora') else [70,48,32.]); mask=np.zeros((h*k,w*k),'f')
    # soqol, mo'ylov va soch osti: ildizlar yaqinidagi teri qorayadi, kalta tuklar bilan
    if len(ildiz):
        d=cKDTree(ildiz).query(teri_p)[0]; m=np.clip(1.25-d/.0065,0,1); c=teri_t.ravel(); ua=u.reshape(-1,2); ok=(ua[:,0]>A0[0]-.02)&(ua[:,1]>A0[1]-.02)&(ua[:,1]<A0[3]+.02); _,i=np.unique((ua[ok]*1e5).astype(int),axis=0,return_index=True); ub=ua[ok][i]; mb=m[c[ok][i]]
        X,Y=np.meshgrid(np.arange(w)+.5,np.arange(h)+.5); g=LinearNDInterpolator(np.c_[(ub[:,0]-A0[0])/(A0[2]-A0[0])*w,(A0[3]-ub[:,1])/(A0[3]-A0[1])*h],mb,fill_value=0)(np.c_[X.ravel(),Y.ravel()]).reshape(h,w); g=cv2.GaussianBlur(cv2.resize(g.astype('f'),(w*k,h*k)),(0,0),5); z=cv2.GaussianBlur(rn.normal(0,1,(h*k,w*k)).astype('f'),(0,0),sigmaX=4,sigmaY=.7); z/=z.std(); mask=np.clip(g*(.50+.27*z),0,.92)*(.8 if nom in OQ else 1.); R=R*(1-mask[...,None])+np.asarray(soqol_tus,float)*mask[...,None]
    def chiz(p,q,al,en,rang):
        nonlocal R
        M=np.zeros((h*k,w*k),'u1')
        for a,b in zip(p,q): cv2.line(M,tuple((a*16).round().astype(int).tolist()),tuple((b*16).round().astype(int).tolist()),255,en,cv2.LINE_AA,4)
        M=cv2.GaussianBlur(M.astype('f')/255,(0,0),.7)[...,None]*al; R=R*(1-M)+rang*M
    ayol=nom in('ona','qiz')
    for ust,ost in(Q1,Q2): # qosh: ichkaridan tashqariga yotgan tuklar (Q: birinchi nuqta tashqi uchi)
        a,b=P(ust)[::-1],P(ost)[::-1]; n=190 if not ayol else 170
        for qat,(al,en,rg) in enumerate(((.55,3,qr*1.25),(.75,2,qr),(.6,1,qr*.7))):
            t=rn.beta(1.15,1.25,n); s=rn.uniform(.05,.95,n)*(.6 if ayol else 1.); s=np.where(rn.random(n)<.25,s+rn.normal(0,.22,n),s); p0=egri(a,t)*(1-s[:,None])+egri(b,t)*s[:,None]; o=egri(a,np.minimum(t+.10,1))*(1-s[:,None])+egri(b,np.minimum(t+.10,1))*s[:,None]-p0; yq=(egri(a,t)-egri(b,t)); yq/=np.linalg.norm(yq,axis=1,keepdims=True)+1e-6; ln=np.linalg.norm(o,axis=1,keepdims=True)+1e-6; v=o/ln*rn.uniform(8,17,(n,1))+yq*((1-t[:,None]*1.5)*rn.uniform(1,10,(n,1))*(s[:,None]*1.2)); chiz(p0,p0+v,al,en,rg)
    G=np.zeros((h*k,w*k),'f') # ko'z chuqurligi: qovoq va burun yonida yumshoq soya
    for ust,ost in(K1,K2): c=np.r_[P(ust),P(ost)]; o=c.mean(0); s=np.ptp(c,axis=0); cv2.ellipse(G,tuple(int(x) for x in o-[s[0]*.35,0]),(int(s[0]*1.25+12),int(s[1]*.62+10)),0,0,360,1.,-1)
    G=cv2.GaussianBlur(G,(0,0),17)[...,None]*(.42 if nom not in SILLIQ else .26); R=R*(1-G*np.array([.8,1.,1.1]))
    for ust,ost in(K1,K2): # kiprik ildizi va qovoq soyasi
        a=egri(P(ust),np.linspace(0,1,40)); b=egri(P(ost),np.linspace(0,1,40)); chiz(a[:-1],a[1:],.85,5 if ayol else 4,np.array([22,15,12.])); chiz(b[:-1],b[1:],.45,2,np.array([40,24,18.]))
    R=cv2.resize(R.astype('f'),(w,h),interpolation=cv2.INTER_AREA); lu=R.mean(2); mk=cv2.resize(mask,(w,h))
    H=cv2.GaussianBlur(lu,(0,0),1.0)-cv2.GaussianBlur(lu,(0,0),9); kq=.02 if nom in SILLIQ else .055; gy,gx=np.gradient(H); N=np.dstack([-gx*kq,gy*kq,np.ones_like(H)]); N/=np.linalg.norm(N,axis=2,keepdims=True); O=np.zeros_like(R); O[...,1]=132+60*mk; L_=[(FA,R,N*127.5+127.5,O)]
    for r,F in((B0,FB),(C0,FC)): x=kes(r,F[2]-F[0],F[3]-F[1]); x=((med+(x-med)*.95)*nis).clip(0,255); O=np.zeros_like(x); O[...,1]=140; L_.append((F,x,np.full_like(x,127.5)+[0,0,127.5],O))
    kir=lambda r:((u[...,0]>r[0])&(u[...,0]<r[2])&(u[...,1]>r[1])&(u[...,1]<r[3])).all(1); a=kir(A0); c=~a&(u[...,0].max(1)<C0[2]); v=np.zeros_like(u)
    for m,r,F in((a,A0,FA),(~a&~c,B0,FB),(c,C0,FC)): v[m]=np.stack([(F[0]+(u[m][...,0]-r[0])/(r[2]-r[0])*(F[2]-F[0]))/S_,1-(F[3]-(u[m][...,1]-r[1])/(r[3]-r[1])*(F[3]-F[1]))/H_],-1)
    return v,L_
