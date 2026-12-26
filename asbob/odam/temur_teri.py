"""Temurning 2048 lik yuz teksturasi: rang, normal, (soya, g'adir-budir, ajin balandligi). temur_bosh.py dan keyin"""
import numpy as np,cv2,sys; from scipy.spatial import cKDTree
S0='/tmp/claude-0/s/075580576344/scratchpad/'; sys.path.insert(0,S0+'tn')
ss=lambda a,b,v:np.clip((v-a)/(b-a),0,1)**2*(3-2*np.clip((v-a)/(b-a),0,1)); rn=np.random.default_rng(5); gb=lambda a,s:cv2.GaussianBlur(a.astype('f'),(0,0),s)
d=np.load(S0+'od/x/temur_bosh1.npz'); p,n,t,u,D,A,T,col=[d[k] for k in('p','n','t','u','D','A','T','col')]; D=D.astype(float); N_=2048
OY=[((.747,.350,.996,.598),(0,640,1408,2048)),((.615,0.,1.,1.),(1412,640,2044,2048)),((0.,0.,.625,1.),(0,330,520,636))] # uv oynasi -> atlasdagi joyi
KOZ,TISH,TIL,TUK=(528,124,1040,636),(1044,124,1556,636),(1560,380,1816,636),(1820,380,2044,636)
def joyla(u): # xom uv -> atlas pikseli
    r=np.zeros_like(u); ichi=lambda w:((u[...,0]>w[0])&(u[...,0]<w[2])&(u[...,1]>w[1])&(u[...,1]<w[3])).all(1); a=ichi(OY[0][0]); c=~a&(u[...,0].max(1)<OY[2][0][2]); X=(a,~a&~c,c)
    for m,(w,f) in zip(X,OY): r[m]=np.stack([f[0]+(u[m][...,0]-w[0])/(w[2]-w[0])*(f[2]-f[0]),f[3]-(u[m][...,1]-w[1])/(w[3]-w[1])*(f[3]-f[1])],-1)
    return r,X
PX,(old,yon,past)=joyla(u); I4=(PX*16).round().astype('i4'); tr=np.concatenate([np.flatnonzero(m) for m in(past,yon,old)])
def ras(v,s=1.2): # nuqtadagi qiymat -> atlas
    v=np.asarray(v,'f'); v=v.reshape(len(v),-1); r=np.zeros((N_,N_,v.shape[1]),'f'); w=np.zeros((N_,N_),'f'); c=v[t].mean(1)
    for k in range(v.shape[1]):
        r_=np.zeros((N_,N_),'f'); [cv2.fillConvexPoly(r_,I4[i],float(c[i,k]),8,4) for i in tr]; r[...,k]=r_
    [cv2.fillConvexPoly(w,I4[i],1.,8,4) for i in tr]; w0=gb(w,s)+1e-4; r=np.dstack([gb(r[...,k]*w,s)/w0 for k in range(r.shape[2])]); q=np.zeros_like(r); e=w0
    for s2 in(3,9,30): # chetlarni to'ldirish: mipda qora chiziq bo'lmasin
        e=gb(w,s2)+1e-6; q=np.where((w>0)[...,None],r,q); q=np.where(((w==0)&(e>1e-3))[...,None],np.dstack([gb(r[...,k]*w,s2)/e for k in range(r.shape[2])]),q) if s2==3 else q
    return q,w
x,y,z=np.abs(p[:,0]),p[:,1],p[:,2]-T; k=lambda a:['yumL','yumR','kat','qis','qoshP','qoshI','qoshT','burun','kulL','kulR','gam','jag','iyak','lab','fv','oo','uu','ii','sh','ss','til','tilorq','kozX','kozY','nafas','ustlab','ostlab','yon'].index(a); mag=lambda a:np.linalg.norm(D[k(a)],axis=1)
qov=np.maximum(mag('yumL')/mag('yumL').max(),mag('yumR')/mag('yumR').max()); 
oy=np.zeros(len(p)) # old yuz: rasm tushgan joylar
import bosh
sq,ml=bosh.soqol_joy(p,n,T),bosh.moylov_joy(p,n,T); ajd=np.zeros(len(p)); yz=np.flatnonzero((y<-.02)&(n[:,1]<.15)&(z>-.12)); tk=cKDTree(np.c_[p[yz][:,0],z[yz]])
def chiziq(L): # siniq chiziqlar -> chuqurlik (m), ikki tomonga ko'zgu
    q=np.zeros(len(p))
    for pts,ch,en in L:
        a=np.array(pts); s=np.r_[0,np.cumsum(np.linalg.norm(np.diff(a,axis=0),axis=1))]; g=np.linspace(0,s[-1],60); c=np.c_[np.interp(g,s,a[:,0]),np.interp(g,s,a[:,1])]
        for m in((1,) if abs(a[:,0].mean())<.001 else(1,-1)):
            e=cKDTree(c*[m,1]); r,i=e.query(np.c_[p[yz][:,0],z[yz]]); uc=np.sin(np.pi*(g[i]/s[-1]).clip(.03,.97))**.7; q[yz]=np.maximum(q[yz],ch*uc*np.exp(-(r/en)**2))
    return q
AJ=bosh.AJIN; doim=chiziq([a for a in AJ]); 
PE=[([(-.052,h-.005),(-.025,h),(0,h-.0025),(.025,h),(.052,h-.005)],1.,.0013) for h in(.052,.060,.068,.076)]; QO=[([(.0075,.020),(.0085,.032),(.0070,.044)],1.,.0014),([(.0135,.027),(.0150,.038)],.6,.0012),([(-.009,.0165),(0,.0145),(.009,.0165)],.9,.0014)]; KU=[([(.053,.0145),(.063,.020),(.073,.026)],1.,.0012),([(.054,.0110),(.065,.0115),(.075,.0125)],1.,.0012),([(.053,.0070),(.063,.002),(.071,-.004)],1.,.0012),([(.050,.0030),(.058,-.006),(.065,-.014)],.7,.0012),([(.022,-.0005),(.034,-.0075),(.048,-.0045)],.7,.0014)]
harak=np.maximum.reduce([chiziq(PE),chiziq(QO),chiziq(KU)])
print('raster'); G,w=ras(np.c_[qov,A,sq,ml,doim*1000,harak,x*1000,z*1000,y*1000,col.mean(1),mag('jag')/mag('jag').max(),(n[:,1]),np.where(y<-.05,mag('qis')/mag('qis').max(),0)*(np.abs(z)<.02)]); qv,ao_,sq_,ml_,dj,hj,X_,Z_,Y_,cl,jg,ny,qs_=[G[...,i] for i in range(13)]; 
dj,hj=gb(dj,3.5),gb(hj,2.); sq_,ml_,qv,qs_=[gb(a,2.5) for a in(sq_,ml_,qv,qs_)]
te=cv2.imread(S0+'tn/t/teri_b.jpg').astype('f'); tq=cv2.imread(S0+'tn/t/teri.jpg').astype('f'); T_=te.shape[0]; R=np.zeros((N_,N_,3),'f'); R0=R.copy()
for a,b in((te,R),(tq,R0)):
    for wn,f in OY:
        W_,H_=f[2]-f[0],f[3]-f[1]; gx,gy=np.meshgrid((wn[0]+(np.arange(W_)+.5)/W_*(wn[2]-wn[0]))*T_-.5,(1-wn[3]+(np.arange(H_)+.5)/H_*(wn[3]-wn[1]))*T_-.5); q=a if (wn[2]-wn[0])*T_/W_<1.3 else gb(a,.45*(wn[2]-wn[0])*T_/W_); b[f[1]:f[3],f[0]:f[2]]=cv2.remap(q,gx.astype('f'),gy.astype('f'),cv2.INTER_LANCZOS4,borderMode=cv2.BORDER_REPLICATE)
R=R.clip(0,255); L=R.mean(2); TUS=np.array([74,104,146.]) # BGR: qoraygan bug'doyrang teri
soch=ss(105,60,gb(L,1.2)); teri=(1-ss(.0,.35,gb(soch,2.5)))*(w>0)*(Y_<0); 
# rasmga chizilgan yorug'lik va soyani tekislash: yorug'likni o'yinning o'zi beradi
def tekis(R,s,ku,m): e=gb(m,s)+1e-3; lo=np.dstack([gb(R[...,i]*m,s)/e for i in range(3)]); return R*(1-m[...,None])+m[...,None]*R*(TUS/np.maximum(lo,20))**ku
F_=np.zeros((N_,N_),'f'); F_[640:,:1408]=1; mt=teri*F_*ss(.25,.05,qv)*(1-ss(.3,.8,ml_)*.0); lb=(x<.004)&(n[:,1]<-.3)&(z<-.04)&(z>-.10)&(y<-.05); jz=D[k('jag')][:,2]; zl=500*float(p[lb&(jz>-.004)][:,2].min()+p[lb&(jz<-.008)][:,2].max()-2*T); print('lab chizig\'i',zl); lab=gb(ss(10,24,R[...,2]-R[...,1]-46)*(((X_/27.)**2+((Z_-zl)/np.where(Z_>zl,9.5,11.5))**2)<1),1.5)*F_ # lab: qizilroq
R=tekis(R,70,.55,np.clip(mt-lab,0,1)); R=tekis(R,24,.50,np.clip(mt-lab,0,1)); tm_=np.clip(mt-lab,0,1); L1=R.mean(2,keepdims=True)+1; to_y=ss(.36,.48,(R[...,2]-R[...,0])/np.maximum(R[...,2],1))*tm_+1e-3; ch=np.dstack([gb(R[...,i]/L1[...,0]*to_y,16)/gb(to_y,16) for i in range(3)]); R=R*(1-.85*tm_[...,None])+.85*tm_[...,None]*L1*ch; hi=R.mean(2)-gb(R.mean(2),9) # rasmdagi oq yaltirash o'rniga teri tusi; R-=(np.maximum(hi-4,0)*.8*mt)[...,None]
# qovoq: rasmdagi ko'z va kiprik bo'yog'i o'rniga toza teri, ustiga ko'z qisilganda ham to'g'ri turadigan soya
tz=tekis(R0,60,1.,np.ones((N_,N_),'f')); q=np.maximum(ss(.16,.34,qv),ss(.78,.92,qs_)*.85)*F_; dk=np.clip(1-.30*ss(.2,.9,qv),0,1); R=R*(1-q[...,None])+q[...,None]*tz*dk[...,None]*np.array([.93,.95,1.0]); 
# boshqa oynalar (bo'yin, quloq, og'iz ichi): toza teri, og'iz ichi qizg'ish va soyada
E=((1-F_)*(w>0))[...,None]; ich=np.maximum(ss(.35,.12,ao_)*(X_<40)*(Z_<-40)*(Z_>-100)*(Y_<-10),(1-F_)*(X_<42)*(Z_<-38)*(Z_>-105)*(Y_<20)*(w>0)); R=R*(1-E)+E*tekis(R,50,.5,np.ones((N_,N_),'f')); og=np.array([24,22,62.]); R=R*(1-ich[...,None])+ich[...,None]*og*(.35+.65*(R.mean(2)/110).clip(.5,1.3))[...,None]
R*=np.minimum(1,cl+.0)[...,None]**.9
yn_=ss(38,52,X_)*mt; mn_=gb(R.mean(2),7)/np.maximum(gb(R.mean(2),.8),20); R*=(1+(mn_-1)*.65*yn_)[...,None] # yonoq chetida rasmning tirnalgandek chiziqlari yumshaydi
pore=np.zeros((N_,N_),'f'); c=rn.uniform(0,N_,(int(N_*N_/38),2)); yx=np.mgrid[0:N_,0:N_].reshape(2,-1).T; r_=cKDTree(c).query(yx,workers=4)[0].reshape(N_,N_); pore=np.exp(-(r_/1.25)**2).astype('f'); mik=gb(rn.normal(0,1,(N_,N_)),1.1); mik/=mik.std(); yir=gb(rn.normal(0,1,(N_,N_)),11); yir/=yir.std(); tm=np.clip(teri+ (1-F_)*(w>0)*.8+q*.5,0,1)*(1-ich)*(1-lab*.8); R*=(1+(-.09*pore+.022*mik+.014*yir)*tm)[...,None]; R[...,2]+=2*yir*tm; 
lz=lab*F_; R=R*(1-.35*lz[...,None])+.35*lz[...,None]*np.array([88,84,150.])*(R.mean(2)/100).clip(.5,1.25)[...,None]
# balandlik (mm) -> normal; 1 piksel = .156 mm (yuz oynasida)
Hm=-dj*.75-pore*.045*tm+mik*.006*tm+gb(rn.normal(0,1,(N_,N_)),2.6)*.10*tm; lu=R.mean(2); tuk_=np.maximum(ss(.1,.5,sq_),ss(.1,.5,ml_))*F_; Hm+=(gb(lu,.8)-gb(lu,5))*.0045*(tuk_+soch*.6).clip(0,1); yl=gb(rn.normal(0,1,(N_,N_)),1.)*0
lc=cv2.GaussianBlur(rn.normal(0,1,(N_,N_)).astype('f'),(0,0),sigmaX=6,sigmaY=1.4); lc/=lc.std(); Hm+=lz*lc*.05 # lab chiziqlari
gy,gx=np.gradient(Hm); Nn=np.dstack([-gx/.156*.8,gy/.156*.8,np.ones_like(gx)]); Nn/=np.linalg.norm(Nn,axis=2,keepdims=True)
Tz=np.exp(-((X_)/16)**2)*(Z_>-45)*F_; ro=150-34*Tz-52*lz+30*tuk_+10*ss(60,110,Y_)-ich*70+yir*6*tm+14*(1-F_); O=np.dstack([ao_.clip(0,1)**.8*255*(w>0)+255*(w==0),ro.clip(40,235),(hj*255).clip(0,255)])
def kop(im,r,f=None): h,b=r[3]-r[1],r[2]-r[0]; R[r[1]:r[3],r[0]:r[2]]=cv2.resize(im,(b,h),interpolation=cv2.INTER_AREA)
ko=cv2.imread(S0+'tn/t/koz.png').astype('f'); l=ko.mean(2,keepdims=True); oq=ss(95,135,l); kop((ko*(1-oq)*1.15+oq*(ko*np.array([.72,.77,.83]))),KOZ); O[KOZ[1]:KOZ[3],KOZ[0]:KOZ[2]]=(255,26,0)
ti=cv2.imread(S0+'38/z/teeth/teeth_base/teeth.png').astype('f'); gm=ss(20,60,ti[...,2:3]-ti[...,1:2]); kop(ti*(1-gm)*np.array([.60,.72,.80])+gm*ti*np.array([.34,.34,.42]),TISH); O[TISH[1]:TISH[3],TISH[0]:TISH[2]]=(255,70,0)
kop(cv2.imread(S0+'38/z/tongue/tongue01/tongue01_diffuse.png').astype('f')*np.array([.30,.32,.46]),TIL); O[TIL[1]:TIL[3],TIL[0]:TIL[2]]=(255,85,0)
g=np.linspace(0,1,TUK[2]-TUK[0])[None,:,None]; v=np.linspace(0,1,TUK[3]-TUK[1])[:,None,None]; R[TUK[1]:TUK[3],TUK[0]:TUK[2]]=np.array([20,24,32.])*(.55+.9*g)*(1.15-.4*v); O[TUK[1]:TUK[3],TUK[0]:TUK[2]]=(255,150,0) # x: tola tusi
for r in(KOZ,TISH,TIL,TUK): Nn[r[1]:r[3],r[0]:r[2]]=(0,0,1)
O=np.dstack([O[...,0],O[...,1],O[...,2]]); J=S0+'od/t/temur_y_'; cv2.imwrite(J+'r.png',R.clip(0,255)); cv2.imwrite(J+'n.png',(Nn*127.5+127.5)[...,::-1]); cv2.imwrite(J+'o.png',O.clip(0,255)[...,::-1]); np.savez(S0+'od/x/temur_yuv.npz',u=np.stack([PX[...,0]/N_,1-PX[...,1]/N_],-1),qov=qov)
cv2.imwrite(S0+'38/f5.jpg',np.hstack([cv2.resize(a,(900,900),interpolation=cv2.INTER_AREA) for a in(R.clip(0,255),(Nn*127.5+127.5)[...,::-1],O[...,::-1].clip(0,255))]))
