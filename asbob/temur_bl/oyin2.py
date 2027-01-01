# 2-bosqich: pish/*.npz -> o'yin holatiga burish, soqol, suyak vaznlari, 4 daraja, teksturalar -> chiq2/. Ishlatish: oyin2.py [_4]
import sys,ast,ctypes,json,os,time; sys.path.insert(0,'.'); t0=time.time(); import harakat as HR; from harakat import *; import zirh_bl as Z, soch as SC, cv2, meshoptimizer, glob
from skimage.measure import marching_cubes; from scipy.ndimage import distance_transform_edt
K=sys.argv[1] if len(sys.argv)>1 else ''; CH=S+'chiq2/'; os.makedirs(CH,exist_ok=True); ZS=.849; T=lambda *a:print(round(time.time()-t0,1),*a,flush=True)
MO=ctypes.CDLL(glob.glob(os.path.dirname(meshoptimizer.__file__)+'/_mesh*.so')[0]); MO.meshopt_simplifyWithAttributes.restype=MO.meshopt_simplifySloppy.restype=ctypes.c_size_t
SU=['tos','tana','bosh','yelkaL','bilakL','qolL','yelkaR','bilakR','qolR','sonL','boldirL','oyoqL','sonR','boldirR','oyoqR','qurolR','qurolL','plash1','plash2','eOL','eOL2','eOR','eOR2','eBL','eBL2','eBR','eBR2','-']
GM=np.array([[-1,0,0],[0,0,1.],[0,1,0]]); src=open(S+'../tq/asbob/odam/rig.py').read(); rn=np.random.default_rng(5)
for f in ast.parse(src).body: # o'yin qolipining sinalgan funksiyalari
    if isinstance(f,ast.FunctionDef) and f.name in('yengil','birga','qobiq','etak','yop_og','og4','soch_qism','tangens'): exec(ast.get_source_segment(src,f).replace('ctypes.c_size_t(12),None,ctypes.c_size_t(soni*3),ctypes.c_float(1.)','ctypes.c_size_t(12),ctypes.c_size_t(soni*3),ctypes.c_float(1.)'))
srgb=lambda a:np.where(a<.0031308,a*12.92,1.055*np.maximum(a,1e-9)**(1/2.4)-.055).clip(0,1)
def payvand(p,n,uv,w,t,m=None):
    k=np.round(np.c_[p[t.ravel()],uv.reshape(-1,2)*4],5).astype('f'); _,i,inv=np.unique(np.ascontiguousarray(k).view('V20').ravel(),return_index=True,return_inverse=True); v=t.ravel()[i]; r=(p[v],n.reshape(-1,3)[i] if n.ndim==3 else n[v],uv.reshape(-1,2)[i],w[v],inv.reshape(-1,3).astype('u4')); return r if m is None else (r,m[:,v])
asos=np.array(json.loads(open(S+'../oy/asos.json').read())); AB=np.stack([-asos[:,0],asos[:,2],asos[:,1]-ZS],-1) # Blender o'qlarida
bpy.ops.wm.read_factory_settings(use_empty=True); V,P,r=odam(); ar,bosh,oxir,cu=skelet(P); Z.TR_=cKDTree(P[:13380]); Z.WT_=WW[:13380]
import mimika_bl as Mi; KN={}; GS={}; SIL={'l':np.zeros(3),'r':np.zeros(3)}; WB=np.zeros((13380,len(Mi.WT)),'f4'); WN=list(Mi.WT)
for i_,b_ in enumerate(WN):
    for v_,w_ in Mi.WT[b_]:
        if v_<13380: WB[v_,i_]=w_
def barmoq(p,n,q): # har barmoq bo'g'imi alohida bukiladi (MakeHuman suyaklari): o'ng qo'l dastani qisadi, chap qo'l bo'sh
    k='.'+q.upper(); kn,f_=KN[q]; g=GS[q]; A_=(1.12,1.50,.95) if q=='r' else (.34,.42,.25); d,i=Z.TR_.query(p,k=3); w=1/(d+1e-5); w=(WB[i]*w[...,None]).sum(1)/w.sum(1)[:,None]; jt=lambda b:B3(V[Mi.SK['joints'][Mi.SK['bones'][b]['head']]].mean(0)); o=np.zeros_like(p); m=np.zeros_like(n); qol=0
    for f in range(1,6):
        R=np.eye(3); t=np.zeros(3)
        for s in(1,2,3):
            b=f'finger{f}-{s}{k}'; h=jt(b)
            if f>1: r=oqburish(kn,g*A_[s-1]*(1+.06*(f-2)))
            else: r=oqburish(kn,g*((.55,.35,.65) if q=='r' else (.10,.12,.15))[s-1])@(oqburish(f_,-g*.55 if q=='r' else -g*.15) if s==1 else np.eye(3))
            t=R@(h-r@h)+t; R=R@r; x=w[:,WN.index(b)]; o+=x[:,None]*(p@R.T+t); m+=x[:,None]*(n@R.T); qol=qol+x
    return o+(1-qol)[:,None]*p,nz(m+(1-qol)[:,None]*n)
# ---------- holat: qo'llar pastda, o'ng qo'l musht
Rb={b:np.eye(3) for b in SUY}; Hb={b:bosh[b].copy() for b in SUY}
for s,(a,f,h),(l,g,t) in(('Left',(3,4,5),(9,10,11)),('Right',(6,7,8),(12,13,14))):
    for b,c,i,j in((s+'Arm',s+'ForeArm',a,f),(s+'ForeArm',s+'Hand',f,h),(s+'UpLeg',s+'Leg',l,g),(s+'Leg',s+'Foot',g,t)): Rb[b]=burish(bosh[c]-bosh[b],AB[j]-AB[i]); Hb[b]=AB[i]
    q='l' if s=='Left' else 'r'; H=s+'Hand'; mu=.45 if s=='Left' else 1.; kn=nz(cu[f'{q}-finger-2-1']-cu[f'{q}-finger-5-1']); f_=nz(cu[f'{q}-finger-3-4']-cu[f'{q}-finger-3-1']); th=cu[f'{q}-finger-1-4']
    # kaft ichkariga, bo'g'imlar o'qi oldinga (qilich dastasi shu o'qda)
    R=Rb[s+'ForeArm']; d=nz(R@(cu[f'{q}-finger-3-1']-bosh[H])); k1=R@kn; k1=nz(k1-d*(k1@d)); y=np.array([0,-1.,0]); y=nz(y-d*(y@d)); u=np.arctan2(np.cross(k1,y)@d,k1@y); Tw=oqburish(d,u); Rb[H]=burish(d,[0,-.05 if s=='Right' else -.12,-1])@Tw@R; Hb[H]=AB[h]
    Rb[s+'ForeArm']=oqburish(nz(AB[h]-AB[f]),u*.35)@R # bilak yarim buriladi
    Hb[H]=Hb[H]+SIL[q]; g=GS[q]=min((1,-1),key=lambda z:np.linalg.norm(oqburish(kn,z*1.2)@(cu[f'{q}-finger-3-4']-cu[f'{q}-finger-3-1'])+cu[f'{q}-finger-3-1']-th)); hp=lambda b:Rb[H]@(bosh[b]-bosh[H])+Hb[H]
    B1,B2,tb=s+'FingerBase',s+'HandFinger1',q.upper()+'Thumb'; KN[q]=(kn,f_); Rb[B1]=Rb[H]@oqburish(kn,g*1.15*mu); Hb[B1]=hp(B1); Rb[B2]=Rb[H]@oqburish(kn,g*2.6*mu); Hb[B2]=Rb[B1]@(bosh[B2]-bosh[B1])+Hb[B1]; Rb[tb]=Rb[H]@oqburish(f_,-g*.5*mu); Hb[tb]=hp(tb)
    Rb[s+'Foot']=np.eye(3); Hb[s+'Foot']=AB[t]; tk=s+'ToeBase'; Hb[tk]=bosh[tk]-bosh[s+'Foot']+AB[t]
    print(s,'siljish sm',*[(b,((Hb[b]-bosh[b])*100).round(1).tolist()) for b in(s+'Arm',s+'UpLeg',s+'Foot')],'burish',round(float(np.degrees(u))))
QM=np.eye(len(SUY)) # barmoqlar barmoq() da bukiladi, bu yerda kaft bilan yuradi
for s in('Left','Right'):
    for b in(s+'FingerBase',s+'HandFinger1',s[0]+'Thumb'): i=SUY.index(b); QM[i]=0; QM[i,SUY.index(s+'Hand')]=1
def poz(p,n,W):
    o=np.zeros_like(p); m=np.zeros_like(n); W=W/(W.sum(1,keepdims=True)+1e-9); nv=n.ndim==3
    for i,b in enumerate(SUY):
        w=W[:,i]
        if w.max()>1e-4: o+=w[:,None]*((p-bosh[b])@Rb[b].T+Hb[b]); m+=w[:,None]*(n@Rb[b].T)
    return o,nz(m)
XB=np.zeros((len(SUY),len(SU))) # CMU suyagi -> o'yin suyagi
for i,b in enumerate(SUY):
    s='L' if b[0]=='L' else 'R'; XB[i,SU.index('tos' if b=='Hips' or 'Hip' in b else 'yelka'+s if re.fullmatch('(Left|Right)Arm',b) else 'bilak'+s if 'ForeArm' in b else 'qol'+s if re.search('Hand|Finger|Thumb',b) else 'son'+s if 'UpLeg' in b else 'boldir'+s if re.search('(Left|Right)Leg',b) else 'oyoq'+s if re.search('Foot|Toe',b) else 'bosh' if re.search('Head|Neck',b) else 'tana')]=1
J={'boy':1.70,'tos':np.array([0,.01,.95]),'bel':np.array([0,.01,1.06]),'plash1':np.array([0,.11,1.42]),'plash2':np.array([0,.17,.92])}
for k,s,i in(('L',1,3),('R',-1,6)): J['yelka'+k]=AB[i]+[0,0,ZS]; J['son'+k]=AB[9 if k=='L' else 12]+[0,0,ZS]; J['tizza'+k]=AB[10 if k=='L' else 13]+[0,0,ZS]
bir=lambda n,b:np.eye(len(SU))[[SU.index(b)]*n]
def W_mh(p): d,i=Z.TR_.query(p,k=6); w=1/(d+1e-4); return (WW[:13380][i]*w[...,None]).sum(1)/w.sum(1)[:,None]
def qism(d,nom): # -> M=(p,n,uv,w,t), mimika
    p,t,u,n=d[nom+'|p'].copy(),d[nom+'|t'],d[nom+'|u'],d[nom+'|n']; m=d[nom+'|m'] if nom+'|m' in d else None; N=len(p); nn=nom[2:]
    if nn=='bosh': c=p[t][:,:,2].min(1)<.812; t,u,n=t[c],u[c],n[c] # toj ostidagi bosh terisi ko'rinmaydi
    nv=np.zeros_like(p); np.add.at(nv,t.ravel(),n.reshape(-1,3)); nv=nz(nv)
    if nn in('tig','dasta','dasta_t'): w=bir(N,'qurolR')
    elif nn in('plash','plash_h'): w=yop_og(p+[0,0,ZS],J)
    elif nn in('koz','tish','til') or nn.startswith('toj'): w=bir(N,'bosh')
    else:
        W=d[nom+'|w'] if nom+'|w' in d else W_mh(p)
        if nn[:3]=='qol': p,nv=barmoq(p,nv,nn[3].lower())
        W=W@QM; p,nv=poz(p,nv,W); w=W@XB/(W.sum(1,keepdims=True)+1e-9)
        if nn in('etak','etak_h','lamellar','charm','tilla','girih','polat'): q=p+[0,0,ZS]; e=etak(q,J,None,1.06); k=ss(1.02,.97,q[:,2])*(w[:,3:9].sum(1)<.25); w=w*(1-k)[:,None]+e*k[:,None]; w[:,9:15]*=(1-k)[:,None]
    w=w/(w.sum(1,keepdims=True)+1e-9); r=payvand(p,nv,u,w,t,m); return r if m is not None else (r,None)
Y,KD,ZD=[dict(np.load(S+f'pish/{t}.npz')) for t in('yuz','kiyim','zirh')]; nomlar=lambda d:[k[:-2] for k in d if k.endswith('|t')]
dk=np.array([cu[f'r-finger-{f}-{j}'] for f in(3,4) for j in(1,2,3)]); dk=barmoq(dk,dk*0+[0,0,1.],'r')[0]; c=(Rb['RightHand']@(dk-bosh['RightHand']).T).T.mean(0)+Hb['RightHand']; DJ=np.array([-.2993,-.0193,.82535-ZS]); SIL['r']=DJ-c; SIL['r'][1]=0; SIL['r']*=min(1,.035/np.linalg.norm(SIL['r'])); Hb['RightHand']+=SIL['r']; print('musht siljishi sm',(SIL['r']*100).round(1))
# ---------- soqol, mo'ylov, qosh
TK=[]; SC.tuk=lambda nom,X,R,mat:TK.append((nom,X)) or nom; SC.soqol(P); T('tolalar',[(n,len(x)) for n,x in TK]); tk=lambda *n:np.concatenate([x for m,x in TK if m in n])
UQ=(.888,.01,.992,.99); MI=[] # soch teksturasi joyi
bt=Y['y_bosh|t']; bp=Y['y_bosh|p']; bu=Y['y_bosh|u']; bv=BVHTree.FromPolygons(bp.tolist(),bt.tolist())
def yaqin(q): # yuzadagi eng yaqin nuqta -> uchburchak, baritsentrik, masofa
    o=[bv.find_nearest(tuple(x)) for x in q]; i=np.array([a[2] for a in o]); l=np.array([a[0] for a in o]); a,b,c=bp[bt[i]].transpose(1,0,2); v0,v1,v2=b-a,c-a,l-a; d00,d01,d11,d20,d21=[(x*y).sum(1) for x,y in((v0,v0),(v0,v1),(v1,v1),(v2,v0),(v2,v1))]; e=d00*d11-d01*d01+1e-20; v=(d11*d20-d01*d21)/e; w=(d00*d21-d01*d20)/e; return i,np.stack([1-v-w,v,w],1).clip(0,1),np.array([a[3] for a in o])
def mim_soch(p): i,b,_=yaqin(p); return np.einsum('kvjc,vj->kvc',Y['y_bosh|m'][:,bt[i]],b)
def soch(X,ntola,keng,qb,vx,bosq,kes,uz=11,silliq=1.):
    a=nz(np.gradient(X,axis=1)); c=X.mean(1,keepdims=True)-X.reshape(-1,3).mean(0); e=nz(np.cross(a,np.broadcast_to(c,a.shape)+1e-6)); w=.0005*e; A_=np.stack([X-w/2,X+w/2],2).reshape(len(X),-1,3); Q,L=soch_qism(A_,None,UQ,lambda p:bir(len(p),'bosh'),ntola,keng,max(qb,1),vx=vx,bosq=bosq,kes=kes,uz=uz); return ([Q] if qb else [])+([L] if ntola else [])
sq=tk('soqol','soqol2_kul'); sq=sq[(np.abs(sq[:,0,0])<.041)&(sq[:,0,1]<-.096)]; HL=[('soqol',soch(sq,420,7.,1300,.0028,.95,4,uz=12)),('moylov',soch(tk('moylov','moylov_kul'),230,4.,420,.0020,.9,4)),('qosh',soch(tk('qosh','qosh_kul'),240,1.3,0,.002,.5,3))]
# ---------- yig'ish
L0=[];ML=[]
for nom in nomlar(Y):
    M_,m=qism(Y,nom); (L0.append(M_),ML.append(m)) if 'qol' not in nom else MI.append(M_)
nbosh=len(L0[0][0]); SOCH=[q for _,l in HL for q in l]; HM=[q if len(q[0]) else q for q in SOCH]
for q in HM: L0.append(q); ML.append(mim_soch(q[0]))
nm_=sum(len(q[0]) for q in L0); mim=np.concatenate(ML,1); kl=[(k,qism(KD,k)[0]) for k in nomlar(KD)]; toj=[q for k,q in kl if 'toj' in k]; kiy=[q for k,q in kl if 'toj' not in k]; L0+=MI+toj+kiy; A0=birga([tuple(np.asarray(x) for x in q) for q in L0]); tj=np.zeros(len(A0[0]),bool); o=nm_+sum(len(q[0]) for q in MI); tj[o:o+sum(len(q[0]) for q in toj)]=1
# mimikada normal o'zgarishi
p0=A0[0][:nm_]; tb=np.asarray(A0[4]).astype(int); tb=tb[(tb<nm_).all(1)]; _,wi=np.unique(np.round(p0,5),axis=0,return_inverse=True); wi=wi.ravel(); nx=wi.max()+1
def nrm(p): f=np.cross(p[tb[:,1]]-p[tb[:,0]],p[tb[:,2]]-p[tb[:,0]]); n=np.zeros((nx,3)); [np.add.at(n,wi[tb[:,j]],f) for j in range(3)]; return nz(n)[wi]
n0=nrm(p0); nn=nbosh; DN=np.stack([(nrm(p0+mim[k])-n0)[:nn] for k in range(28)]); DN=np.clip(np.nan_to_num(DN),-1,1); T('mimika',mim.shape,np.abs(mim).max((1,2)).round(4).tolist())
h1=[HL[0][1][0],HL[1][1][0]]
zl=[qism(ZD,k)[0] for k in nomlar(ZD)]; zn=nomlar(ZD); Z0=birga(zl); ZL=[Z0]+[birga([(q[0]+nz(q[1])*d,)+tuple(q[1:]) for q in (yengil(q,max(mn,len(q[4])*k),2.) for q in zl)]) for k,mn,d in((.50,40,.012),)]*3 # soddalashgan to'n sovutni teshmasin
def yoz(nom,lod,mim=None,toj=None):
    D_={'lod':[]}; b=b''
    for li,(p,n,u,w,t) in enumerate(lod):
        i,v=og4(np.asarray(w),[3,2,1,1][li]); i=i.copy()
        if li==0 and mim is not None: i[:mim[0].shape[1],0]+=128
        if toj is not None: i[toj[li]]=[2,2,0,0]; v[toj[li]]=[128,127,0,0] # takror suyak: toj belgisi, zirhda yashiriladi (shader/odam.gdshader)
        pp=(p+[0,0,ZS])@GM.T; nn_=nz(n@GM.T); t=np.asarray(t).astype(int); tg=tangens(pp.astype(float),nn_,np.asarray(u).astype(float),t); D_['lod'].append([len(p),int(t.size)]); uu=np.c_[u[:,0],1-u[:,1]]
        b+=b''.join(np.ascontiguousarray(a).tobytes() for a in(pp.astype('<f4'),nn_.astype('<f4'),tg.astype('<f4'),uu.astype('<f4'),i,v,t[:,::-1].astype('<i4')))
    if mim is not None:
        mb=b''
        for k,x in(('mk',mim[0]),('mnk',mim[1])): x=x@GM.T; m=np.abs(x).max((1,2)).clip(1e-6); D_[k]=[round(float(a),6) for a in m]; mb+=np.concatenate([np.round(x/m[:,None,None]*127)+128,np.full(x.shape[:2]+(1,),255.)],-1).astype('u1').tobytes()
        D_['mim']=[mim[0].shape[1],mim[1].shape[1]]; D_['kozy']=round(float((Y['y_koz|p'][:,2].min()+Y['y_koz|p'][:,2].max())/2+ZS),4); open(CH+nom+'_m.bin','wb').write(mb)
    json.dump(D_,open(CH+nom+'.json','w')); open(CH+nom+'.bin','wb').write(b)
yq=lambda q,y:tuple([q[0],q[1],q[2]+np.where(y[:,None],[1.,0],0),q[3],q[4]]) # yuz teksturasidagi qism: u+1
# yuz atlasidagi nuqtalarni ajratish: vazn emas, kelib chiqishi bo'yicha (LOD dan oldin belgilangan bo'lishi kerak)
if __name__=='__main__':
    ny=nm_+sum(len(q[0]) for q in MI); A0=yq(A0,np.arange(len(A0[0]))<ny)
    LD=[A0]; TJ=[tj]; kl2=sorted(kl,key=lambda x:'toj' in x[0]) # toj oxirida; Temur sahnada bitta: 2-3-darajalar ham 1-darajaning o'zi (yanada soddalashsa tikuvlar buziladi, foydasi sezilmaydi)
    for h,z,ql,so,kt,kq,mn in((900,60,130,(260,90),.30,.20,24),):
        g=[yengil(L0[0],h)]+([yengil(L0[1],z)] if z else [])+[yengil(q,n) for q,n in zip(h1,so) if n]+[yengil(q,ql) for q in MI]; n1=sum(len(q[0]) for q in g)
        y=[yengil(q,max(mn,len(q[4])*(kt if 'toj' in k else kq)),mato=0) for k,q in kl2]; nt=sum(len(q[0]) for q,(k,_) in zip(y,kl2) if 'toj' in k)
        x=birga(g+y); m=np.arange(len(x[0])); LD.append(yq(x,m<n1)); TJ.append(m>=len(m)-nt)
    LD+=[LD[1]]*2; TJ+=[TJ[1]]*2
    T('daraja',[len(q[4]) for q in LD],[len(q[4]) for q in ZL])
    T('toj',[(int(m.sum()),round(float(np.asarray(q[0])[m][:,2].min()),3)) for q,m in zip(LD,TJ)])
    yoz('temur',LD,(mim,DN),TJ); yoz('zirh',ZL); T('yozildi',len(A0[0]))
    if 'setka' in sys.argv: sys.exit() # faqat model, teksturasiz
    # ---------- teksturalar
    O=4096 if K else 2048; o_=lambda a,s:cv2.resize(a.astype('f4'),(s,s),interpolation=cv2.INTER_AREA if s<len(a) else cv2.INTER_CUBIC); R_=lambda t,k:np.load(S+f'pish/{t}_{k}{K}.npy' if os.path.exists(S+f'pish/{t}_{k}{K}.npy') else S+f'pish/{t}_{k}.npy').astype('f4')
    def toldir(a,m): i=distance_transform_edt(~m,return_distances=False,return_indices=True); return a[tuple(i)]
    def normal(n,s): n=o_(n,s)*2-1; n[...,2]=np.maximum(n[...,2],.15); return n/np.linalg.norm(n,axis=2,keepdims=True)*.5+.5
    w_=lambda f,a,**q:cv2.imwrite(CH+f,(a[...,[2,1,0,3][:a.shape[2]] if a.shape[2]==4 else [2,1,0]].clip(0,1)*255+.5).astype('u1'),[cv2.IMWRITE_JPEG_QUALITY,q.get('s',90)] if f.endswith('jpg') else [cv2.IMWRITE_WEBP_QUALITY,q.get('s',90)])
    def raster(u,q): # uchburchak qiymatlari -> tekstura
        e=np.zeros((2048,2048),'f4'); [cv2.fillConvexPoly(e,np.round(x*[2048,-2048]+[0,2048]).astype('i4'),1. if q is None else float(v)) for x,v in zip(u,u[:,0,0] if q is None else q)]; return cv2.GaussianBlur(e,(0,0),1. if q is None else 6.)
    for t,f in(('kiyim','o_temur'),('zirh','o_zirh')):
        ru=R_(t,'ruh')[...,:1]; m=ru[...,0]>.004; c=toldir(R_(t,'rang'),m).clip(0,1); mt_=toldir(R_(t,'metal')[...,:1],m); ao=o_(np.load(S+f'pish/{t}_ao.npy'),len(c)).clip(0,1)[...,:1]; il=ss(.10,.35,(c[...,:1]-c[...,2:])/(c.max(-1,keepdims=True)+1e-4)); c=c*(1-mt_)+mt_*(il*c*[1.15,.92,.50]+(1-il)*c*[.40,.415,.44]); c=srgb(c*(.25+.75*ao**1.3)); rm=np.concatenate([0*ru,toldir(ru,m),mt_*(1-.35*il)],-1); nr=R_(t,'normal')
        for q,s in([('',2048)] if not K or t=='zirh' else [('',2048),('_u',4096)]): w_(f+q+'.jpg',o_(c,s),s=88); w_(f+q+'_n.jpg',normal(nr,s//2),s=88); w_(f+q+'_o.jpg',o_(rm,s//2),s=86)
    s=2048; ru=R_('yuz','ruh')[...,:1]; m=ru[...,0]>.004; c=toldir(R_('yuz','rang'),m).clip(0,1); c=o_(c,s); ao=o_(toldir(np.load(S+'pish/yuz_ao.npy')[...,:1],o_(m.astype('f4'),1024)>.5),s).reshape(s,s,1).clip(0,1); kz=raster(Y['y_koz|u'],None)[...,None]; g=c.mean(-1,keepdims=True); c=srgb((kz*(g*.45+c*.55)*np.where(g<.25,.62,.92)+(1-kz)*(g*.14+c*.86)*.90)*(.45+.55*ao)); ru=o_(toldir(ru,m),s).reshape(s,s,1); nr=normal(R_('yuz','normal'),s); aj=o_(R_('yuz','ajin'),s)[...,:1]
    # soch ildizlari yuzaga chizib qo'yiladi
    SS=4; cv=np.zeros((s,s),'f4')
    for nom,X in TK:
        if 0: pass
        q=X[:,[0,1,2,3]]; i,b,d=yaqin(q.reshape(-1,3)); uv=np.einsum('vjc,vj->vc',bu[i],b).reshape(-1,4,2); d=d.reshape(-1,4); a=.55 if nom.startswith('qosh') else .30
        for k in range(3):
            g=(np.linalg.norm(uv[:,k]-uv[:,k+1],axis=1)<.012)&(d[:,k+1]<(.0045)); e=uv[g]*[s,-s]+[0,s]; l=np.zeros((s,s),'u1'); cv2.polylines(l,[(z*16).astype(int) for z in e[:,[k,k+1]]],False,255,1,cv2.LINE_AA,4); cv=np.maximum(cv,l/255.*a*(1.15-.2*k)) if 0 else 1-(1-cv)*(1-l/255.*a)
    rf=Y['y_bosh|ref'][bt].mean(1); x_=np.abs(rf[:,0]); ms=ss(.690,.712,rf[:,2])*ss(-.068,-.050,rf[:,1])*(1-(x_>.0785)*(rf[:,2]<.765)*(rf[:,1]<.012)); sn=gaussian_filter(rn.normal(0,1,(s,s)),1.1); cv=1-(1-cv)*(1-raster(bu,ms)*np.clip(.72+.9*sn,.2,.95)) # kalta soch
    hr=srgb(np.array([.030,.013,.007])); c=c*(1-cv[...,None])+hr*cv[...,None]
    # kiprik chizig'i: ko'z soqqasiga tegib turgan qovoq cheti
    ek=cKDTree(Y['y_koz|p']); ed=ek.query(bp)[0]; e=np.zeros((s,s),'u1')
    for f_,q in zip(bt,bu):
        for a_,b_ in((0,1),(1,2),(2,0)):
            if ed[f_[a_]]<.0016 and ed[f_[b_]]<.0016 and np.linalg.norm(q[a_]-q[b_])<.03: cv2.line(e,*[tuple(int(v) for v in z*[s,-s]+[0,s]) for z in(q[a_],q[b_])],255,2,cv2.LINE_AA)
    e=cv2.GaussianBlur(e,(0,0),1.6)[...,None]/255.; c=c*(1-.75*e)
    # soch bo'lagi
    u0,v0,u1,v1=UQ; h,w=int((v1-v0)*s)+8,int((u1-u0)*s)+8; y0=int((1-v1)*s)-4; x0=int(u0*s)-4; x=gaussian_filter(rn.normal(0,1,(h,w)),(h*.05,.7),mode='wrap'); x/=x.std(); z=gaussian_filter(rn.normal(0,1,(h,w)),(h*.12,3),mode='wrap'); z/=z.std(); k=np.clip(.5+.20*x+.10*z,0,1)[...,None]; q=np.array([[.012,.005,.003],[.040,.016,.008],[.120,.055,.027]]); a=np.where(k<.5,q[0]+(q[1]-q[0])*k*2,q[1]+(q[2]-q[1])*(k*2-1)); kl_=(gaussian_filter(rn.random((h,w)),(h*.10,.5),mode='wrap')); kl_=.6*np.clip((kl_-np.quantile(kl_,.95))/(kl_.std()*1.2),0,1)[...,None]; a=a*(1-kl_)+np.array([.24,.21,.18])*kl_; c[y0:y0+h,x0:x0+w]=srgb(a); ru[y0:y0+h,x0:x0+w]=.52; aj[y0:y0+h,x0:x0+w]=0; gx=np.gradient(x,axis=1)*.30; nr[y0:y0+h,x0:x0+w]=nz(np.stack([-gx,0*gx,1+0*gx],-1))*.5+.5
    w_('o_temur_y.webp',np.concatenate([c,.5+.5*aj],-1),s=88); w_('o_temur_y_n.webp',np.concatenate([nr[...,:2],ru],-1),s=86); T('tamom',[(f,os.path.getsize(CH+f)//1024) for f in sorted(os.listdir(CH))])
