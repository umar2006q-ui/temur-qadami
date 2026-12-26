"""Bitta odamning mimikasi: od.py dagi yuz shakli (V) ustiga 28 kanal, tish va til. -> x/<nom>_m.npz (metr, tayyor model o'lchamida). <bpy bor python> odam_mim.py <nom>"""
import sys,os; S0='/tmp/claude-0/s/075580576344/scratchpad/'; sys.path[:0]=[S0+'tn',S0+'od',S0+'g3']; os.chdir(S0+'od')
s=open(S0+'od/od.py').read(); i=s.index('HP=px(hp)'); exec(compile(s[:i]+'HP=px(hp)\n','od.py','exec'))
import bosh,importlib.util as iu; sp=iu.spec_from_file_location('mimika','/home/user/temur-qadami/asbob/odam/mimika.py'); M=iu.module_from_spec(sp); sp.loader.exec_module(M)
D,Q=M.kanallar(V,G,bosh.mhclo); MM=lambda p:np.c_[(p[:,0]-cxu)*m,-p[:,2]*m,(sole-p[:,1])*m]; kq=sk*m; ki=list(k_); o3=lambda d:np.stack([d[:,0],-d[:,2],d[:,1]],1)*.1
def zich(X):
    o=obj('q',X,J,mat('t')); s_=o.modifiers.new('s','SUBSURF'); s_.levels=s_.render_levels=1; qolla(o); p,n,f=olish(o); bpy.data.objects.remove(o); return np.array(p),np.array(n),f
p0,n0,f0=zich(B[ki]); t=np.array([[a[0],a[j],a[j+1]] for a in f0 for j in range(1,len(a)-1)])
nor=lambda p,t=t:(lambda n:n/(np.linalg.norm(n,axis=1,keepdims=True)+1e-12))((lambda e:np.stack([sum(np.bincount(t[:,j],e[:,c],len(p)) for j in range(3)) for c in range(3)],1))(np.cross(p[t[:,1]]-p[t[:,0]],p[t[:,2]]-p[t[:,0]])))
A0=nor(p0); DZ=np.stack([zich(o3(D[i][ki]))[0] for i in range(28)]); DN=np.stack([nor(p0+x)-A0 for x in DZ]); R=dict(p=MM(px(p0)),n=A0,D=(DZ*kq).astype('f2'),DN=DN.astype('f2'),kozy=(sole-ey)*m)
for a,(v,uv,F_,dd) in Q.items(): f=np.array([[g[0],g[j],g[j+1]] for g in F_ for j in range(1,len(g)-1)]); pp=o3(v); R.update({a+'n':nor(pp,f[...,0]),a+'p':MM(px(pp)),a+'u':uv[f[...,1]],a+'t':f[...,0],a+'D':(np.stack([o3(x) for x in dd])*kq).astype('f2')})
KC=M.cheti(p0,t,o3(Q['koz'][0]),np.array([[g[0][0],g[j][0],g[j+1][0]] for g in Q['koz'][2] for j in range(1,len(g)-1)])) # qovoq cheti (metr); teksturadagi o'rni pastda: R['kip_*']
d=np.load(f'x/{nom}.npz',allow_pickle=True)
# --- yuz rasmi: namuna rasmini shu shaklga proyeksiyalash (xom uv oynasi A0, 1000 px). Hisob: har teksel -> yuz nuqtasi -> rasm pikseli
from scipy.interpolate import LinearNDInterpolator
A0=(.747,.350,.996,.598); w,h=1000,992; huv=np.asarray(huv); ok=(huv[:,0]>A0[0]-.03)&(huv[:,0]<A0[2]+.03)&(huv[:,1]>A0[1]-.03)&(huv[:,1]<A0[3]+.03); _,ix=np.unique((huv[ok]*1e5).astype(int),axis=0,return_index=True); uu=huv[ok][ix]; vv=li[ok][ix]
for a,q in KC.items(): d_,i_=__import__('scipy.spatial',fromlist=['cKDTree']).cKDTree(p0[vv]).query(q,3); R['kip_'+a]=(uu[i_]/(d_[...,None]+1e-5)).sum(1)/(1/(d_[...,None]+1e-5)).sum(1)
kf=I4.shape[0]/Hh; zb=B[:,2]; P0=p0; N0=A0n=nor(p0); T_=T; X0,Y0,Zz=np.abs(P0[:,0]),P0[:,1],P0[:,2]-T_
yq=[i for i in range(len(d['lv']))]; kp,kt=d['kiyim|p'],d['kiyim|t']; bv=BVHTree.FromPolygons(kp.tolist(),kt.tolist()); mp=MM(px(p0)); yop=np.array([1. if bv.ray_cast(Vector(a+[0,-.004,0]),Vector((0,-1,0)),.6)[0] is None else 0. for a in mp]); CH=dict(amir=.035,bahodir=.031,nayza=.031,qilich=.032,mogul=.035,chopon=.036,chavandoz=.034,kamon=.034).get(nom); yop[(p0[:,2]-T)<(CH or .034)]=1; yop[(p0[:,2]-T)>(CH or 9)]=0 # soyabon yoki mo'yna ostidagi qosh rasmda baribir ko'rinadi; dubulg'a cheti esa yuzga tushmasin # kiyim yopgan joyda rasmda teri yo'q
qv=lambda c:np.linalg.norm(DZ[c],axis=1)/np.linalg.norm(DZ[c],axis=1).max(); sq,ml=bosh.soqol_joy(P0,N0,T_)*~((X0>.060)&(Y0>-.032)&(Zz>-.066))*(X0<.0715)*~((Y0>-.045)&(Zz<-.078)),bosh.moylov_joy(P0,N0,T_)
K_=np.c_[HP[:,0]*kf,HP[:,1]*kf,-N0[:,1],yop,np.maximum(qv(0),qv(1)),sq,ml,X0*1000,Zz*1000,Y0*1000][vv]; gx,gy=np.meshgrid(A0[0]+(np.arange(w)+.5)/w*(A0[2]-A0[0]),A0[3]-(np.arange(h)+.5)/h*(A0[3]-A0[1])); Kx=LinearNDInterpolator(uu,K_,fill_value=0)(np.c_[gx.ravel(),gy.ravel()]).reshape(h,w,-1).astype('f'); R['xar']=Kx[...,2:].astype('f2')
R['surat']=cv2.remap(I4,Kx[...,0]-.5,Kx[...,1]-.5,cv2.INTER_CUBIC,borderMode=cv2.BORDER_REPLICATE)[...,::-1]
# --- soqol, mo'ylov: ildiz teridan, rangi rasmning o'sha joyidan. (iyak uzunligi, yonoq uzunligi m; yonoqdagi chegarasi |x|; tolalar soni)
US=dict(amir=(.040,.013,1,850),bahodir=(.044,.015,1,850),bobo=(.072,.024,1,950),chavandoz=(.016,.005,.9,520),chopon=(.032,.018,1,900),dehqon=(.024,.013,1,850),kamon=(.016,.004,.9,480),mogul=(.062,.020,1,950),nayza=(.036,.014,1,850),nogora=(.038,.015,1,880),olim=(.066,.024,1,950),qilich=(.036,.016,1,850),savdogar=(.022,.013,1,850),temirchi=(.028,.014,1,880),usmonli=(.026,.006,.9,560),vazir=(.046,.015,1,900),xitoy=(.040,.0,.026,260)).get(nom)
if US:
    Lc,Ly,ch,ns=US; f3=t; rs=np.random.default_rng(sum(map(ord,nom))); ww=sq*(1 if ch>=.9 else (X0<ch)*(Zz<-.082)); g=lambda W_,n:bosh.namuna(P0,f3,N0,W_,n); lu=cv2.GaussianBlur(I4,(0,0),1.2)[...,::-1].astype('f')
    def tuk(W_,n,L,yo,eg,en):
        q,nn=g(W_,n); s_=np.sign(q[:,0]); X=np.abs(q[:,0]); D_=yo(q,nn,s_,X)+rs.normal(0,.13,(n,3)); D_/=np.linalg.norm(D_,axis=1,keepdims=True); l=L(q,X)*rs.uniform(.65,1.12,n); k=np.linspace(0,1,4); E=eg(q,s_,X)+rs.normal(0,.12,(max(n//14,1),3))[rs.integers(0,max(n//14,1),n)]; Y=q[:,None]-nn[:,None]*.0008+l[:,None,None]*(D_[:,None]*k[None,:,None]+E[:,None]*(k**2*.5)[None,:,None])
        i=cKDTree(P0).query(q)[1]; e=en*rs.uniform(.75,1.25,n); sd=np.cross(Y[:,-1]-Y[:,0],nn); sd/=np.linalg.norm(sd,axis=1,keepdims=True)+1e-9; kn=np.array([1.,1.05,.75,.10]); a=Y-sd[:,None]*(e[:,None]*kn[None])[...,None]/2; b=Y+sd[:,None]*(e[:,None]*kn[None])[...,None]/2; V_=np.stack([a,b],2).reshape(n,8,3); return MM(px(V_.reshape(-1,3))).reshape(n,8,3),i
    z_=lambda q:q[:,2]-T_
    a1,i1=tuk(ww,ns,lambda q,X:np.interp(X,[0,.018,.040,.060,.075],[Lc,Lc*.88,Lc*.45+Ly*.5,Ly,Ly*.75])*np.interp(z_(q),[-.10,-.075,-.05],[1,.75,.55]),lambda q,nn,s_,X:nn*.55+np.c_[-s_*.03,np.where(X>.05,-.20,-.12),np.full(len(q),-.85)],lambda q,s_,X:np.c_[-s_*.40*np.clip(X/.04,0,1),np.full(len(q),.10),np.full(len(q),-.60)],.0013 if Lc<.03 else .0016)
    a2,i2=tuk(ml*(1 if ch>.5 else (X0>.004)),200 if ch>.5 else 130,lambda q,X:np.interp(X,[0,.012,.03],[.008,.012,.017])*(1. if Lc>.02 else .7),lambda q,nn,s_,X:nn*.28+np.c_[s_*np.interp(X,[0,.012,.032],[.45,.9,.55]),0*X,np.interp(X,[0,.012,.032],[-.8,-.50,-.95])],lambda q,s_,X:np.c_[s_*.05,.25+0*X,np.full(len(q),-.5)],.0011)
    R.update(tola=np.concatenate([a1,a2]).astype('f'),ildiz=np.r_[i1,i2],nsoqol=len(i1)); c=lambda i:lu[(HP[i,1]*kf).astype(int).clip(0,I4.shape[0]-1),(HP[i,0]*kf).astype(int).clip(0,I4.shape[1]-1)]; past=MM(px(P0)); print(nom,'soqol rangi',np.quantile(c(i1),[.15,.5,.85],axis=0).round().tolist()); R['soqolrang']=c(i1)
print(nom,'yuz eni rasmda px',round(float(np.ptp(HP[(X0<.075)&(np.abs(Zz)<.02),0])*kf))); np.savez(f'x/{nom}_m.npz',**R)
