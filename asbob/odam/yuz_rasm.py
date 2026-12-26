"""Yuz teksturasi: MakeHuman (CC0) fotosurat terisi 1:1 piksel, qosh tuklari, kiprik chizig'i, soqol osti, ajin normali. bitta.py ishlatadi"""
import numpy as np,cv2
from scipy.interpolate import LinearNDInterpolator
from scipy.spatial import cKDTree
W=np.load('mh/win.npz'); A0=(.747,.350,.996,.598) # yuz oynasi (xom uv: u0,v0,u1,v1)
B0=(.615,0.,1.,1.); C0=(0.,0.,.625,1.)
TERI=dict(nayza='young_asian_male',qilich='young_caucasian_male2',bahodir='middleage_asian_male',kamon='young_caucasian_male',chavandoz='middleage_caucasian_male',amir='middleage_caucasian_male',bobo='old_caucasian_male',mogul='old_asian_male',xitoy='young_asian_male',usmonli='middleage_caucasian_male',savdogar='middleage_asian_male',dehqon='old_asian_male',temirchi='middleage_caucasian_male',olim='old_asian_male',vazir='old_caucasian_male',nogora='young_caucasian_male',chopon='middleage_asian_male',temur='middleage_asian_male')
SILLIQ=('ona','qiz','bola'); OQ=('bobo','olim','vazir')
gb=lambda a,s:cv2.GaussianBlur(a.astype('f'),(0,0),s); ss=lambda a,b,v:(lambda q:q*q*(3-2*q))(np.clip((v-a)/(b-a),0,1))
def namuna(nom): # namuna rasmidan proyeksiya (odam_mim.py): rasm, qaragani, kiyim yopmagani, qovoq, soqol, mo'ylov, |x|, z, y (mm) va terisining tusi
    d=np.load(f'x/{nom}_m.npz'); a=d['surat'].astype('f'); q=[d['xar'][...,i].astype('f') for i in range(8)]; m=(q[5]>14)&(q[5]<45)&(q[6]<-12)&(q[6]>-42)&(q[3]<.05)&(q[0]>.4); c=a[m]; l=c.mean(1); c=np.median(c[(l>np.quantile(l,.35))&(l<np.quantile(l,.85))],0); kul=c@[.3,.55,.15]
    return a,q+[[[d['kip_ust'+k],d['kip_ost'+k]] for k in 'LR']],np.minimum((kul+(c-kul)*.80)*(120. if nom in SILLIQ else 104.)/kul,[186,148,126])
def egri(p,t): # nuqtalardan silliq chiziq
    s=np.r_[0,np.cumsum(np.linalg.norm(np.diff(p,axis=0),axis=1))]; s/=s[-1]; return np.stack([np.interp(t,s,p[:,k]) for k in(0,1)],-1)
def yuz(nom,teri_u,teri_t,teri_p,ildiz,tus,FA,FB,FC,S_,H_,soqol_tus):
    """-> uv (atlas), {R,N,O} bo'laklar ro'yxati [(joy,rasm,normal,orm)]"""
    rn=np.random.default_rng(sum(map(ord,nom))); u=teri_u*(W['b']-W['a'])+W['a']; te=cv2.imread(f"mh/{TERI.get(nom,'young_asian_male')}.jpg")[...,::-1].astype('f'); T=te.shape[0]
    def kes(r,w,h,k=1): x0,x1=r[0]*T,r[2]*T; y0,y1=(1-r[3])*T,(1-r[1])*T; X,Y=np.meshgrid(x0+(np.arange(w*k)+.5)/(w*k)*(x1-x0)-.5,y0+(np.arange(h*k)+.5)/(h*k)*(y1-y0)-.5); im=te if (x1-x0)/(w*k)<1.3 else cv2.GaussianBlur(te,(0,0),.45*(x1-x0)/(w*k)); return cv2.remap(im,X.astype('f'),Y.astype('f'),cv2.INTER_CUBIC,borderMode=cv2.BORDER_REPLICATE)
    x0,y0,x1,y1=FA; w,h=x1-x0,y1-y0; k=2; R=kes(A0,w,h,k)
    med=np.median(R[int(h*k*.3):int(h*k*.7),int(w*k*.1):int(w*k*.3)].reshape(-1,3),0); med=np.maximum(med,30); nis=np.asarray(tus,float)/med # peshona rangidan odam rangiga
    yum=cv2.GaussianBlur(R,(0,0),14); det=R-yum; R=med+(yum-med)*.85+det*(.55 if nom in SILLIQ else 1.35); R=(R*nis).clip(0,255)
    # rang namuna rasmidan: uning chizilgan yorug'lik va soyasi tekislanadi, mayda teri donadorligi fotosuratdan
    ref,(ny,yp,qv,sq,ml,xx,zz,yy,KIP),_=namuna(nom); mh=R; lu=gb(ref.mean(2),1.5); soq=ss(.62,.40,lu/max(float(np.asarray(tus).mean()),1)) if nom not in OQ+('nogora',) else np.maximum(ss(.62,.40,lu/float(np.asarray(tus).mean())),ss(.30,.18,(ref[...,0]-ref[...,2])/np.maximum(ref[...,0],1)))*ss(.05,.3,gb(np.maximum(sq,ml),6)); wf=gb(ss(.30,.58,ny)*(gb(yp,7)>.93),6)
    m=np.clip((1-ss(.0,.5,gb(soq,3)))*wf*ss(.25,.05,qv),1e-3,1)
    def tekis(R,s_,ku): e=gb(m,s_)+1e-3; lo=np.dstack([gb(R[...,i]*m,s_)/e for i in range(3)]); return R*(1-m[...,None])+m[...,None]*R*(np.asarray(tus)/np.maximum(lo,18))**ku
    ref=tekis(tekis(ref,60,.72),20,.40).clip(0,235); L1=ref.mean(2,keepdims=True)+1; mc=m*(1-ss(6,14,ref[...,0]-ref[...,1]-(L1[...,0]*.42)))+1e-3; ch=np.dstack([gb(ref[...,i]/L1[...,0]*mc,18)/gb(mc,18) for i in range(3)]); lab=((xx/27.)**2+((zz+69)/13.)**2<1); k_=(.80*m*~lab)[...,None]; ref=ref*(1-k_)+k_*L1*ch # tusi bir tekis
    yo=m*~lab*((zz<-7)|(zz>40)|(xx<14)&(zz<3)); ref+=(np.maximum(gb(ref.mean(2),13)-gb(ref.mean(2),1.)-5,0)*.60*yo)[...,None] # rasmdagi qalamdek qora chiziqlar yumshaydi, ajin qoladi
    hi=ref.mean(2)-gb(ref.mean(2),10); ref-=(np.maximum(hi-4,0)*.7*m)[...,None]; dt=(det*nis).mean(2); q=np.maximum(ss(.14,.30,qv),0); ref=ref*(1-q[...,None])+q[...,None]*mh*.80
    if nom not in OQ+('nogora',): ref[...,1]=np.minimum(ref[...,1],ref[...,0]*.94); ref[...,2]=np.minimum(ref[...,2],ref[...,1]*.94) # qosh va soya ko'kimtir bo'lib qolmasin
    R=mh*(1-wf[...,None])+wf[...,None]*(ref+(dt*(.75 if nom not in SILLIQ else .5)*(1-soq*.8))[...,None]); R=R.clip(0,255)
    P=lambda q:np.c_[(q[:,0]-A0[0])/(A0[2]-A0[0])*w*k,(A0[3]-q[:,1])/(A0[3]-A0[1])*h*k]
    mask=np.zeros((h*k,w*k),'f')
    # soqol, mo'ylov va soch osti: ildizlar yaqinidagi teri qorayadi, kalta tuklar bilan
    if len(ildiz):
        d=cKDTree(ildiz).query(teri_p)[0]; m=np.clip(1.25-d/.0065,0,1)
        if nom in('ona','qiz'): zq=np.quantile(ildiz[np.abs(ildiz[:,0]-ildiz[:,0].mean())<.04,2],.15); m=np.maximum(m,ss(zq,zq+.012,teri_p[:,2])) # sochlar orasidan bosh terisi ko'rinmasin
        c=teri_t.ravel(); ua=u.reshape(-1,2); ok=(ua[:,0]>A0[0]-.02)&(ua[:,1]>A0[1]-.02)&(ua[:,1]<A0[3]+.02); _,i=np.unique((ua[ok]*1e5).astype(int),axis=0,return_index=True); ub=ua[ok][i]; mb=m[c[ok][i]]
        X,Y=np.meshgrid(np.arange(w)+.5,np.arange(h)+.5); g=LinearNDInterpolator(np.c_[(ub[:,0]-A0[0])/(A0[2]-A0[0])*w,(A0[3]-ub[:,1])/(A0[3]-A0[1])*h],mb,fill_value=0)(np.c_[X.ravel(),Y.ravel()]).reshape(h,w); g=cv2.GaussianBlur(cv2.resize(g.astype('f'),(w*k,h*k)),(0,0),5); z=cv2.GaussianBlur(rn.normal(0,1,(h*k,w*k)).astype('f'),(0,0),sigmaX=4,sigmaY=.7); z/=z.std(); mask=np.clip(g*(.80+.22*z),0,.95)*(.8 if nom in OQ else 1.); R=R*(1-mask[...,None])+np.asarray(soqol_tus,float)*mask[...,None]
    def chiz(p,q,al,en,rang):
        nonlocal R
        M=np.zeros((h*k,w*k),'u1')
        for a,b in zip(p,q): cv2.line(M,tuple((a*16).round().astype(int).tolist()),tuple((b*16).round().astype(int).tolist()),255,en,cv2.LINE_AA,4)
        M=cv2.GaussianBlur(M.astype('f')/255,(0,0),.7)[...,None]*al; R=R*(1-M)+rang*M
    ayol=nom in('ona','qiz')
    G=np.zeros((h*k,w*k),'f') # ko'z chuqurligi: qovoq va burun yonida yumshoq soya
    for ust,ost in KIP: c=np.r_[P(ust),P(ost)]; o=c.mean(0); s=np.ptp(c,axis=0); cv2.ellipse(G,tuple(int(x) for x in o-[s[0]*.35,0]),(int(s[0]*1.25+12),int(s[1]*.62+10)),0,0,360,1.,-1)
    G=cv2.GaussianBlur(G,(0,0),17)[...,None]*(.16 if nom not in SILLIQ else .10); R=R*(1-G*np.array([.8,1.,1.1]))
    for ust,ost in KIP: # kiprik ildizi va qovoq soyasi
        a=egri(P(ust),np.linspace(0,1,40)); b=egri(P(ost),np.linspace(0,1,40)); chiz(a[:-1],a[1:],.80,4 if ayol else 3,np.array([22,15,12.])); chiz(b[:-1],b[1:],.45,2,np.array([40,24,18.]))
    R=cv2.resize(R.astype('f'),(w,h),interpolation=cv2.INTER_AREA); lu=R.mean(2); mk=cv2.resize(mask,(w,h))
    H=cv2.GaussianBlur(lu,(0,0),1.0)-cv2.GaussianBlur(lu,(0,0),9); kq=.02 if nom in SILLIQ else .055; gy,gx=np.gradient(H); N=np.dstack([-gx*kq,gy*kq,np.ones_like(H)]); N/=np.linalg.norm(N,axis=2,keepdims=True); O=np.zeros_like(R); O[...,1]=132+60*mk; L_=[(FA,R,N*127.5+127.5,O)]
    for r,F in((B0,FB),(C0,FC)): x=kes(r,F[2]-F[0],F[3]-F[1]); x=((med+(x-med)*.95)*nis).clip(0,255); x=x*.12+np.asarray(soqol_tus,float)*.88 if nom in('ona','qiz') and r is B0 else x; O=np.zeros_like(x); O[...,1]=140; L_.append((F,x,np.full_like(x,127.5)+[0,0,127.5],O))
    kir=lambda r:((u[...,0]>r[0])&(u[...,0]<r[2])&(u[...,1]>r[1])&(u[...,1]<r[3])).all(1); a=kir(A0); c=~a&(u[...,0].max(1)<C0[2]); v=np.zeros_like(u)
    for m,r,F in((a,A0,FA),(~a&~c,B0,FB),(c,C0,FC)): v[m]=np.stack([(F[0]+(u[m][...,0]-r[0])/(r[2]-r[0])*(F[2]-F[0]))/S_,1-(F[3]-(u[m][...,1]-r[1])/(r[3]-r[1])*(F[3]-F[1]))/H_],-1)
    return v,L_
