# odamlar.py davomi: holat, buyumlar, yengil model, pishirish, yig'ish
import mathutils,cv2,meshoptimizer,ast,re; from skimage.measure import marching_cubes; from scipy.ndimage import distance_transform_edt; import buyum as By, mimika_bl as Mi
MO=ctypes.CDLL(glob.glob(os.path.dirname(meshoptimizer.__file__)+'/_mesh*.so')[0]); MO.meshopt_simplifyWithAttributes.restype=MO.meshopt_simplifySloppy.restype=MO.meshopt_simplify.restype=ctypes.c_size_t
SU=['tos','tana','bosh','yelkaL','bilakL','qolL','yelkaR','bilakR','qolR','sonL','boldirL','oyoqL','sonR','boldirR','oyoqR','qurolR','qurolL','plash1','plash2','eOL','eOL2','eOR','eOR2','eBL','eBL2','eBR','eBR2','-']
GM=np.array([[-1,0,0],[0,0,1.],[0,1,0]]); src=open(S+'../tq/asbob/odam/rig.py').read(); rn=np.random.default_rng(5)
for f in ast.parse(src).body:
    if isinstance(f,ast.FunctionDef) and f.name in('yengil','birga','qobiq','etak','yop_og','og4','soch_qism','tangens'): exec(ast.get_source_segment(src,f).replace('ctypes.c_size_t(12),None,ctypes.c_size_t(soni*3),ctypes.c_float(1.)','ctypes.c_size_t(12),ctypes.c_size_t(soni*3),ctypes.c_float(1.)').replace('def yengil','def yengil_m').replace('=yengil(','=yengil_m('))
srgb=lambda a:np.where(a<.0031308,a*12.92,1.055*np.maximum(a,1e-9)**(1/2.4)-.055).clip(0,1)
SAQ=PD+N; QAYTA=REJ=='yigish'; HAJM=(1280,1024); YUZ=(768,1024); NAM='namuna' in sys.argv
# ---------- A. holat: yerdan o'lchangan koordinata (z tepaga)
MD=next(json.loads(l) for l in open(S+'../oy/meta.jsonl') if json.loads(l)['n']==N); AS=np.array(MD['asos']); AB=np.stack([-AS[:,0],AS[:,2],AS[:,1]],-1); boy=C_['boy']; ko=r['koz'].data; kz=np.zeros(len(ko.vertices)*3); ko.vertices.foreach_get('co',kz); kz=kz.reshape(-1,3); ZO=.0225-P[:13380,2].min() if jins else ZS; kozy0=(kz[:,2].min()+kz[:,2].max())/2+ZO; s=boy/kozy0; cx=(AB[3,0]+AB[6,0])/2
G0_=lambda p:(p+[0,0,ZO])*s+[cx,0,0]; ar,bosh,oxir,cu=skelet(P); T('olcham',s.__round__(3),'kozy',round(kozy0,3),'cx',round(cx,3))
R_={b:np.eye(3) for b in SUY}; L_={b:np.eye(3)*s for b in SUY}; Hb={b:G0_(bosh[b]) for b in SUY}; KN={}; GS={}
B3v=lambda b:B3(V[Mi.SK['joints'][Mi.SK['bones'][b]['head']]].mean(0)); WN=list(Mi.WT); WB=np.zeros((13380,len(WN)),'f4')
for i_,b_ in enumerate(WN):
    for v_,w_ in Mi.WT[b_]:
        if v_<13380: WB[v_,i_]=w_
KT=cKDTree(P[:13380]); W13=WW[:13380]; Wk=(W13[:,[WI[k] for k in SUY if re.search('Hand|Finger|Thumb',k)]].sum(1))
UQ={'qilich':(.495,-.12,-.46),'bahodir':(.053,-.0066,-.752),'nayza':(0,0,1),'dehqon':(0,0,1),'chopon':(0,0,1),'temirchi':(.126,-.18,-.21)}; UQL={'kamon':(.25,-.023,1.2),'chavandoz':(-.39,-.062,.885),'temirchi':(-.127,-.17,-.36)}; MUSHT={'nogora':'LR','savdogar':'','qilich':'L'}
Jj={}
for sd,(a,f,h),(l,g_,t),q in(('Left',(3,4,5),(9,10,11),'l'),('Right',(6,7,8),(12,13,14),'r')):
    nsh={i:AB[i].copy() for i in(a,f,h,l,g_,t)}; own=Hb[sd+'Arm']; nsh[a][0]+=.7*(own[0]-AB[a,0]); nsh[t][2]=Hb[sd+'Foot'][2]
    for b,c,i,j in((sd+'Arm',sd+'ForeArm',a,f),(sd+'ForeArm',sd+'Hand',f,h),(sd+'UpLeg',sd+'Leg',l,g_),(sd+'Leg',sd+'Foot',g_,t)):
        d0=bosh[c]-bosh[b]; d1=nsh[j]-nsh[i]; R=burish(d0,d1); ax=nz(d0); k=np.linalg.norm(d1)/(s*np.linalg.norm(d0)); R_[b]=R; L_[b]=R@(np.eye(3)+(k-1)*np.outer(ax,ax))*s; Hb[b]=nsh[i]
    H=sd+'Hand'; kn=nz(cu[f'{q}-finger-2-1']-cu[f'{q}-finger-5-1']); f_=nz(cu[f'{q}-finger-3-4']-cu[f'{q}-finger-3-1']); th=cu[f'{q}-finger-1-4']; R=R_[sd+'ForeArm']; d=nz(nsh[h]-nsh[f]); d1=nz(d*.75+np.array([0,-.04,-.25])) if d[2]<-.6 else d; U=(UQ if q=='r' else UQL).get(N); tosh=U is not None; osil=max(0,-d[2]); y=nz(np.array(U,float)) if tosh else nz(np.array([0,-1.,0])*osil+np.array([0,0,1.])*(1-osil))
    if tosh: d1=nz(d1-y*(d1@y)) if abs(d1@y)<.92 else d1 # dasta kaftga ko'ndalang
    R1=burish(R@f_,d1)@R; k1=nz(R1@kn-d1*((R1@kn)@d1)); y1=nz(y-d1*(y@d1)); u=np.arctan2(np.cross(k1,y1)@d1,k1@y1); R_[H]=oqburish(d1,u)@R1; L_[H]=R_[H]*s; Hb[H]=nsh[h]; GS[q]=min((1,-1),key=lambda z:np.linalg.norm(oqburish(kn,z*1.2)@(cu[f'{q}-finger-3-4']-cu[f'{q}-finger-3-1'])+cu[f'{q}-finger-3-1']-th)); KN[q]=(kn,f_)
    L_[sd+'ForeArm']=oqburish(nz(nsh[h]-nsh[f]),u*.35)@L_[sd+'ForeArm']; R_[sd+'ForeArm']=oqburish(nz(nsh[h]-nsh[f]),u*.35)@R_[sd+'ForeArm']
    for b in(sd+'Foot',sd+'ToeBase'): Hb[b]=(Hb[b]-G0_(bosh[sd+'Foot']))+nsh[t]
    Jj['yelka'+q.upper()]=AB[a]; Jj['tirsak'+q.upper()]=nsh[f]; Jj['bilak'+q.upper()]=nsh[h]; Jj['son'+q.upper()]=AB[l]; Jj['tizza'+q.upper()]=AB[g_]; KN['tosh'+q]=tosh or q.upper() in MUSHT.get(N,'')
    print(N,sd,'burish',round(float(np.degrees(u))),'qo\'l',d.round(2),'tosh',KN['tosh'+q])
J=dict(Jj,boy=boy,tos=AB[0].copy(),bel=np.array([cx,.005,min(1.06*s,.66*boy)]),plash1=AB[17],plash2=AB[18],cx=cx); J['qoyin']=(J['bilakL']+J['bilakR'])/2+np.array([.02,-.005,.09])
QM=np.eye(len(SUY))
for sd in('Left','Right'):
    for b in(sd+'FingerBase',sd+'HandFinger1',sd[0]+'Thumb'): i=SUY.index(b); QM[i]=0; QM[i,SUY.index(sd+'Hand')]=1
def barmoq(p,n,q):
    k='.'+q.upper(); kn,f_=KN[q]; g=GS[q]; tosh=KN['tosh'+q]; A_=(1.12,1.50,.95) if tosh else (.34,.42,.25); d,i=KT.query(p,k=3); w=1/(d+1e-5); w=(WB[i]*w[...,None]).sum(1)/w.sum(1)[:,None]; o=np.zeros_like(p); m=np.zeros_like(n); qol=0
    for f in range(1,6):
        R=np.eye(3); t=np.zeros(3)
        for s_ in(1,2,3):
            b=f'finger{f}-{s_}{k}'; h=B3v(b)
            if f>1: r_=oqburish(kn,g*A_[s_-1]*(1+.06*(f-2)))
            else: r_=oqburish(kn,g*((.55,.35,.65) if tosh else (.10,.12,.15))[s_-1])@(oqburish(f_,-g*.55 if tosh else -g*.15) if s_==1 else np.eye(3))
            t=R@(h-r_@h)+t; R=R@r_; x=w[:,WN.index(b)]; o+=x[:,None]*(p@R.T+t); m+=x[:,None]*(n@R.T); qol=qol+x
    return o+(1-qol)[:,None]*p,nz(m+(1-qol)[:,None]*n)
def poz(p,n,W):
    W=W@QM; W=W/(W.sum(1,keepdims=True)+1e-9); o=np.zeros_like(p); m=np.zeros_like(n)
    for i,b in enumerate(SUY):
        w=W[:,i]
        if w.max()>1e-4: o+=w[:,None]*((p-bosh[b])@L_[b].T+Hb[b]); m+=w[:,None]*(n@R_[b].T)
    return o,nz(m)
KF={}
for q,sd in(('r','Right'),('l','Left')):
    dk=np.array([cu[f'{q}-finger-{f}-{j}'] for f in(3,4) for j in(1,2,3)]); dk=barmoq(dk,dk*0+[0,0,1.],q)[0]; KF[q]=((dk-bosh[sd+'Hand'])@L_[sd+'Hand'].T+Hb[sd+'Hand']).mean(0)
T('kaft',KF['r'].round(3),AB[15].round(3),KF['l'].round(3),AB[16].round(3))
XB=np.zeros((len(SUY),len(SU)))
for i,b in enumerate(SUY):
    q='L' if b[0]=='L' else 'R'; XB[i,SU.index('tos' if b=='Hips' or 'Hip' in b else 'yelka'+q if re.fullmatch('(Left|Right)Arm',b) else 'bilak'+q if 'ForeArm' in b else 'qol'+q if re.search('Hand|Finger|Thumb',b) else 'son'+q if 'UpLeg' in b else 'boldir'+q if re.search('(Left|Right)Leg',b) else 'oyoq'+q if re.search('Foot|Toe',b) else 'bosh' if re.search('Head|Neck',b) else 'tana')]=1
bir=lambda n,b:np.eye(len(SU))[[SU.index(b)]*n]
# ---------- B. buyumlar
Z.Q.clear(); SBN=By.buyum(N,KF['r'],KF['l'],UQ.get(N,(0,0,1)),UQL.get(N,(0,0,1)),J,s); BUY=[]
for o,W in Z.tugat(Z.TR_,Z.WT_): o.location=(0,6,0); BUY.append(o) # pishirishda kiyimdan uzoqda
C.view_layer.update(); T('buyum',[o.name for o in BUY]); assert {o.name.split('.')[0] for o in BUY}<=set(SBN),(SBN,[o.name for o in BUY])
# ---------- C. yengil bo'laklar
def tanla(o,l=()): bpy.ops.object.select_all(action='DESELECT'); [x.select_set(True) for x in l]; o.select_set(True); C.view_layer.objects.active=o
def nusxa(o,nom,kes=None):
    me=o.data.copy(); n=bpy.data.objects.new(nom,me); n.location=o.location; sc.collection.objects.link(n)
    if kes is not None:
        c=np.zeros(len(me.polygons)*3); me.polygons.foreach_get('center',c); k=kes(c.reshape(-1,3)); bm=bmesh.new(); bm.from_mesh(me); bm.faces.ensure_lookup_table(); bmesh.ops.delete(bm,geom=[f for f,q in zip(bm.faces,k) if not q],context='FACES'); bm.to_mesh(me); bm.free()
    return n
def yengil(o,soni):
    me=o.data; bm=bmesh.new(); bm.from_mesh(me); bmesh.ops.triangulate(bm,faces=bm.faces); bmesh.ops.remove_doubles(bm,verts=bm.verts,dist=1e-5); bm.to_mesh(me); bm.free(); k=len(me.polygons)
    if k>soni: m=o.modifiers.new('d','DECIMATE'); m.ratio=soni/k; m.use_collapse_triangulate=True; tanla(o); bpy.ops.object.modifier_apply(modifier='d')
    o.data.polygons.foreach_set('use_smooth',[True]*len(o.data.polygons)); return o
MUL=dict(dubulga=2.2,dubulga_h=1.7,dubulga_b=1.5,salla=2.4,salla_k=1.2,telpak=2.4,telpak_t=1.8,doppi=1.8,shlyapa=2.,futou=2.,futou_q=1.5,romol=1.9,jiga=1.5,pat=1.8,shim=.45,etik=1.,koylak2=1.1,ton=1.3,ust=1.3,ust_e=1.1,etak=1.1,plash=.9,belbog_t=2.4,oyna=1.6,oyna_t=1.7,sash=1.3,qin_t=1.1,qin_d=1.3,moyna=1.9,bilak=.9,bilak_h=.7,boldir=.8,boldir_h=.6,tugma=1.3,soch_q=1.,tasbeh=2.,qozi=2.2,qozi_b=2.,nayza_u=1.6,qalqon=1.6,qalqon_t=1.6,kamon=1.8,tig=3.,dasta=1.4,dasta_t=1.6,oqlar=1.2,nogora=1.2,koza=1.4,kitob=1.,aventail=1.2,zanjir_k=1.,zanjir_e=.9)
if not QAYTA:
    O3=[]; A_y=lambda o:sum(p.area for p in o.data.polygons)
    lam=[k for k in Kc if k[:3]=='lam']; LM=[]
    def qator(G_,S_,A,wf,chiq=(.0035,.0085),pas=.62):
        a=np.linspace(*A[:3]); h=S_[1]-S_[0]
        for s_0 in S_:
            lv=[];w=[]
            for s_,q in((s_0-h*pas,chiq[0]),(s_0+h*pas,chiq[1]),(s_0+h*(pas+.02),chiq[0]-.003)):
                k=a if len(A)<4 else .5+(a-.5)*(1-A[3]*max(0,min(1,s_))); x=G_(np.full(len(a),s_),k); u=G_(np.full(len(a),s_),k+3e-3)-G_(np.full(len(a),s_),k-3e-3); v=G_(np.full(len(a),max(0,s_-.03)),k)-G_(np.full(len(a),min(1,s_+.03)),k); lv.append(x+nz(np.cross(v,-u))*q); w+=[wf(s_,kk,c) for kk,c in zip(k,x)]
            LM.append((np.concatenate(lv),[q[::-1] for q in tor(3,len(a),False)],np.array(w)))
    E_=Z.EK; G=Ky.B['G']; va=lambda s,a,c:Z.WT_[Z.TR_.query(c,k=4)[1]].mean(0)
    if 'lam_gavda' in Kc: qator(lambda s,a:G(.482-.342*np.clip(s,-.05,1.05),a,.007),np.arange(16)/15,(0,1,37),va,chiq=(.0045,.0075))
    if 'lam_etak' in Kc: [qator(E_['Ge'],np.arange(10)/9,(a0,a1,19,.05),E_['etv']) for a0,a1 in((.022,.485),(.515,.978))]
    for L in('Left','Right'):
        if 'lam_yelka'+L[0] in Kc: qator(E_['Gk'+L],np.arange(8)/7,(-.41,.41,11),E_['vk'+L])
    nl=0
    if LM:
        fl=[];n=0
        for p,f,w in LM: fl+=[tuple(j+n for j in q) for q in f]; n+=len(p)
        lp=siljit(np.concatenate([p for p,*_ in LM])); lw=np.concatenate([w for *_,w in LM]); y=setka('y_lamellar',lp,fl); y=yengil(y,10**9); nl=len(y.data.polygons); O3.append((y,[Kc[k][0] for k in lam],.012,('w',lw,lp)))
    KB=[(k,o,W,co) for k,(o,W,co) in Kc.items() if k[:3]!='lam']+[(o.name,o,None,None) for o in BUY]; yu=np.array([A_y(o) for _,o,*_ in KB]); mu=np.array([MUL.get(k.split('.')[0],1.) for k,*_ in KB]); wt=yu**.55*mu; BUD=12500-nl if not jins else 10500; sn=np.maximum(28,BUD*wt/wt.sum())
    for (k,o,W,co),n in zip(KB,sn): y=yengil(nusxa(o,'y_'+k),int(n)); y.data.materials.clear(); O3.append((y,[o],.0035 if W is not None and A_y(o)>.02 else .0015,('b',SBN[k.split('.')[0]]) if W is None else ('p',) if k[:5]=='plash' else ('w',W,co)))
    # hech qayerdan ko'rinmaydigan yuzalar olib tashlanadi; qolganlarining tekstura ulushi ko'rinishiga qarab
    def xyz(o): me=o.data; p=np.zeros(len(me.vertices)*3); me.vertices.foreach_get('co',p); return p.reshape(-1,3)+np.array(o.location),[tuple(f.vertices) for f in me.polygons]
    vp=[];vf=[];nn_=0
    for p_,f_ in [xyz(o) for o,*_ in O3]+[(P[:13380],[tuple(v[0] if isinstance(v,tuple) else v for v in f) for f in G0['body']])]: vp.append(p_); vf+=[tuple(i+nn_ for i in f) for f in f_]; nn_+=len(p_)
    bv_=BVHTree.FromPolygons(np.concatenate(vp).tolist(),vf); ga=np.pi*(3-5**.5); ki=np.arange(40); zz=1-(ki+.5)/20; DR=np.c_[np.sqrt(1-zz**2)*np.cos(ga*ki),np.sqrt(1-zz**2)*np.sin(ga*ki),zz]; DRt=[mathutils.Vector(d) for d in DR]; KOR={}; old_=sum(len(o.data.polygons) for o,*_ in O3)
    for o,*_ in O3:
        me=o.data; L_o=o.location; OCH=np.array([[bv_.ray_cast(f.center+L_o+d*.0015,d)[0] is None for d in DRt] for f in me.polygons]); fv=OCH.mean(1)
        # yuzasi ichkariga qaragan bo'laklar ag'dariladi: aks holda pishirish nuri ichkaridan chiqib, qora tushadi
        from scipy.sparse import coo_matrix; from scipy.sparse.csgraph import connected_components
        T_=np.array([list(f.vertices) for f in me.polygons]); nv_=len(me.vertices); kl_=connected_components(coo_matrix((np.ones(2*len(T_)),(np.r_[T_[:,0],T_[:,0]],np.r_[T_[:,1],T_[:,2]])),(nv_,nv_)),False)[1][T_[:,0]]; nf=np.array([f.normal for f in me.polygons]); ar_=np.array([f.area for f in me.polygons]); ov=np.bincount(kl_,ar_*((OCH@DR)*nf).sum(1)); ag=ov[kl_]<0
        if ag.any(): bm=bmesh.new(); bm.from_mesh(me); bm.faces.ensure_lookup_table(); bmesh.ops.reverse_faces(bm,faces=[f for f,q in zip(bm.faces,ag) if q]); bm.to_mesh(me); bm.free(); print('agdarildi',o.name,int(ag.sum()),len(ag))
        mx_=np.zeros(len(me.vertices)); F_=[list(f.vertices) for f in me.polygons]
        for f,x in zip(F_,fv): mx_[f]=np.maximum(mx_[f],x)
        yo_=np.array([mx_[f].max() for f in F_])<=0
        if yo_.any() and not yo_.all(): bm=bmesh.new(); bm.from_mesh(me); bm.faces.ensure_lookup_table(); bmesh.ops.delete(bm,geom=[f for f,q in zip(bm.faces,yo_) if q],context='FACES'); bm.to_mesh(me); bm.free()
        KOR[o.name]=fv[~yo_] if not yo_.all() else fv
    T('ko\'rinadigan',old_,sum(len(o.data.polygons) for o,*_ in O3)); nkiy=len(O3)
    # yuz
    bosh_=haykal_ob(r['tana']); DM,QMm=Mi.kanallar(V[:len(V)],G0,lambda v,f,o=None:(mhclo(v,f),None,None),ASL=S+'asl/')
    def mim_(o,d): [o.data.attributes.new('m%02d'%k,'FLOAT_VECTOR','POINT').data.foreach_set('vector',B3(d[k])[:len(o.data.vertices)].astype('f4').ravel()) for k in range(28)]
    o1=setka('past',P[:13380],G0['body'],U0); mim_(o1,DM); mim_(r['koz'],QMm['koz'][3]); haykal_ob(o1,1); rf=np.zeros(len(o1.data.vertices)*3,'f4'); o1.data.attributes['ref'].data.foreach_get('vector',rf); rf=rf.reshape(-1,3); ft=[tuple(q.vertices) for q in o1.data.polygons]; rc=np.array([rf[list(q)].mean(0) for q in ft])
    tepa={'romol':.80,'telpak':.815,'salla':.812,'doppi':.825,'futou':.812,'shlyapa':.82,'dubulga':.80,'rumolcha':.815}; tz=next((v for k,v in tepa.items() if k in Kc),.9); yo=.50 if N in('dehqon','temirchi') else .565
    def boz(c): return (rc[:,2]>yo)&(rc[:,2]<tz)&(np.abs(rc[:,0])<(.125 if yo>.55 else .10))
    bl=('y_bosh',lambda c:boz(c)); O3.append((yengil(nusxa(o1,'y_bosh',boz),5000 if not jins else 4200),[bosh_],.004,None))
    ua=.20 if N=='temirchi' else .335
    for s_ in(1,-1): O3.append((yengil(nusxa(o1,'y_qol'+'LR'[s_<0],lambda c,s_=s_:(rc[:,0]*s_>ua)&(rc[:,2]<(.262 if ua>.3 else .47))),820 if ua>.3 else 1000),[bosh_],.004,None))
    bm=bmesh.new(); bm.from_mesh(r['koz'].data); ul=bm.loops.layers.uv.active; im=bpy.data.images.load(A+'eyes/materials/brown_eye.png'); ax=np.zeros(im.size[0]*im.size[1]*4,'f4'); im.pixels.foreach_get(ax); ax=ax.reshape(im.size[1],im.size[0],4)[...,3]; bor=set(); och=[]
    for f0 in bm.faces:
        if f0 in bor: continue
        q=[f0]; bor.add(f0)
        for f in q:
            for e in f.edges:
                for g in e.link_faces:
                    if g not in bor: bor.add(g); q.append(g)
        if np.mean([ax[min(int(l[ul].uv.y*ax.shape[0]),ax.shape[0]-1),min(int(l[ul].uv.x*ax.shape[1]),ax.shape[1]-1)] for f in q for l in f.loops])<.5: och+=q
    bmesh.ops.delete(bm,geom=och,context='FACES'); bm.to_mesh(r['koz'].data); bm.free(); O3.append((yengil(nusxa(r['koz'],'y_koz'),420),[r['koz']],.001,None))
    for nom,pap,n in(('tish','teeth/teeth_base/teeth_base',360),('til','tongue/tongue01/tongue01',90)):
        m=M(nom); m.q(Base_Color=(.42,.36,.27,1) if nom=='tish' else (.30,.07,.06,1),Roughness=.3); _,u,g=obj_oqi(A+pap+'.obj'); q=setka(nom,B3(mhclo(V,A+pap+'.mhclo')),sum(g.values(),[]),u,m.m); mim_(q,QMm[nom][3]); O3.append((yengil(nusxa(q,'y_'+nom),n),[q],.001,None))
    T('yengil',sum(len(o.data.polygons) for o,*_ in O3[:nkiy]),sum(len(o.data.polygons) for o,*_ in O3[nkiy:]))
    # ---------- D. UV: kiyim va yuz alohida rasm
    for o,*_ in O3: me=o.data; me.materials.clear(); u=me.uv_layers.get('atlas') or me.uv_layers.new(name='atlas'); u.active=True; u.active_render=True
    guv=lambda o:(lambda d,u:(d.foreach_get('uv',u),u.reshape(-1,2))[1])(o.data.uv_layers['atlas'].data,np.zeros(len(o.data.loops)*2)); suv=lambda o,u:o.data.uv_layers['atlas'].data.foreach_set('uv',u.ravel())
    def ed(L,*a):
        tanla(L[0],L); bpy.ops.object.mode_set(mode='EDIT'); bpy.ops.mesh.select_all(action='SELECT'); bpy.ops.uv.select_all(action='SELECT'); [f() for f in a]; bpy.ops.object.mode_set(mode='OBJECT')
    LK=[o for o,*_ in O3[:nkiy]]; LY=[o for o,*_ in O3[nkiy:]]
    ed(LK,lambda:bpy.ops.uv.smart_project(angle_limit=math.radians(66),island_margin=.001,area_weight=.3)); UM=dict(shim=.3,etik=.7,plash=.5,zanjir_e=.9,dubulga=1.35,dubulga_h=1.6,salla=1.1,telpak=.9,romol=.9,lamellar=1.15,etak_h=1.25,hoshiya=1.,ust_h=1.2,ust_e_h=1.2,ton_h=1.2,nishon=1.6,qalqon=1.,qalqon_t=.7,tig=.8,dasta_t=.7,belbog=1.3,belbog_t=1.4,jiga=1.6,pat=1.2,soch_q=.8,kitob=1.4,doppi=1.5,xanjar=1.3,oyna=1.5,oyna_t=.9,oyna_g=1.2)
    def orol(o,u): # UV orollari raqami (har burchakka)
        from scipy.sparse import coo_matrix; from scipy.sparse.csgraph import connected_components
        li=np.zeros(len(u),int); o.data.loops.foreach_get('vertex_index',li); _,i=np.unique(np.c_[li,np.round(u*1e4)],axis=0,return_inverse=True); i=i.ravel(); t=i.reshape(-1,3); n=i.max()+1; return connected_components(coo_matrix((np.ones(2*len(t)),(np.r_[t[:,0],t[:,0]],np.r_[t[:,1],t[:,2]])),(n,n)),False)[1][i]
    for o in LK:
        u=guv(o); k=orol(o,u); n=k.max()+1; w=np.bincount(k,minlength=n); c=np.stack([np.bincount(k,u[:,j],n)/w for j in(0,1)],1); q=np.sqrt((np.bincount(k,KOR[o.name].repeat(3),n)/w/.40)).clip(.30,1.); suv(o,c[k]+(u-c[k])*q[k][:,None])
    for o in LK: suv(o,guv(o)*UM.get(o.name[2:].split('.')[0],1.)*[HAJM[1]/HAJM[0],1])
    ed(LK,lambda:bpy.ops.uv.pack_islands(margin=.002,rotate=False)); YOL=.065 # pastki yo'lak: uzoq modellar ranglari
    for o in LK: suv(o,guv(o)*[1,1-YOL]+[0,YOL])
    for o in LY: u=np.zeros(len(o.data.loops)*2); o.data.uv_layers[0].data.foreach_get('uv',u); suv(o,u)
    ed(LY,lambda:bpy.ops.uv.average_islands_scale())
    for o in LY:
        u=guv(o)
        if o.name=='y_bosh':
            b2=bmesh.new(); b2.from_mesh(o.data); b2.faces.ensure_lookup_table(); ul=b2.loops.layers.uv['atlas']; bor=set(); G_=[]
            for f0 in b2.faces:
                if f0.index in bor: continue
                q=[f0]; bor.add(f0.index)
                for f in q:
                    for l in f.loops:
                        for g in l.edge.link_faces:
                            if g.index in bor: continue
                            a_={tuple(round(x,4) for x in m[ul].uv) for m in g.loops}
                            if tuple(round(x,4) for x in l[ul].uv) in a_ and tuple(round(x,4) for x in l.link_loop_next[ul].uv) in a_: bor.add(g.index); q.append(g)
                G_.append([l.index for f in q for l in f.loops])
            mx=max(map(len,G_))
            for li in G_: c=u[li].mean(0); u[li]=c+(u[li]-c)*(1. if len(li)>mx*.3 else .30)
            b2.free()
        suv(o,u*{'y_bosh':1.,'y_koz':1.15,'y_tish':.35,'y_til':.3}.get(o.name,.40 if ua>.3 else .6)*[YUZ[1]/YUZ[0],1])
    ed(LY,lambda:bpy.ops.uv.pack_islands(margin=.004,rotate=False))
    for o in LY: suv(o,guv(o)*[1,.865])
    T('uv')
    # ---------- E. pishirish
    def manba(mat,tur):
        t=mat.node_tree; p=next((n for n in t.nodes if n.type=='BSDF_PRINCIPLED'),None); o=next(n for n in t.nodes if n.type=='OUTPUT_MATERIAL'); e=t.nodes.get('pish') or t.nodes.new('ShaderNodeEmission'); e.name='pish'
        if tur=='normal': t.links.new(p.outputs[0],o.inputs[0]); return
        for l in list(e.inputs[0].links): t.links.remove(l)
        if tur=='rmj': # r g'adirlik, g metall, b jamoa: bitta o'tishda
            k=t.nodes.get('rmj') or t.nodes.new('ShaderNodeCombineColor'); k.name='rmj'
            for j,nm in((0,'Roughness'),(1,'Metallic')):
                i=p.inputs[nm]
                if i.links: t.links.new(i.links[0].from_socket,k.inputs[j])
                else: k.inputs[j].default_value=i.default_value
            v=float(mat.get('jamoa',0)); q=t.nodes.get('naqsh'); k.inputs[2].default_value=v
            if v and q: z=t.nodes.get('teskari') or t.nodes.new('ShaderNodeMath'); z.name='teskari'; z.operation='SUBTRACT'; z.inputs[0].default_value=1.; t.links.new(q.outputs[0],z.inputs[1]); t.links.new(z.outputs[0],k.inputs[2])
            t.links.new(k.outputs[0],e.inputs[0])
        else:
            i=p.inputs['Base Color']
            if i.links: t.links.new(i.links[0].from_socket,e.inputs[0])
            else: v=i.default_value; e.inputs[0].default_value=tuple(v) if hasattr(v,'__len__') else (v,v,v,1)
        t.links.new(e.outputs[0],o.inputs[0])
    sc.render.engine='CYCLES'; sc.cycles.device='CPU'; sc.cycles.use_denoising=False; sc.render.bake.margin=0; sc.render.bake.use_selected_to_active=True; sc.render.bake.normal_g='POS_Y'; sc.world=sc.world or bpy.data.worlds.new('w'); sc.world.light_settings.distance=.035
    
    for o in LK+LY: o.visible_shadow=False # yengil qobiq manbaga soya solmaydi (AO)
    def joyla(o,w,h): # orollarni kichik rasmga butun piksel surib teradi: pishirish vaqti rasm kattaligiga bog'liq
        u=guv(o)*[w,h]; k=orol(o,u/[w,h]); n=k.max()+1; lo=np.full((n,2),1e9); hi=np.full((n,2),-1e9); np.minimum.at(lo,k,u); np.maximum.at(hi,k,u); lo=(np.floor(lo)-2).astype(int); hi=(np.ceil(hi)+2).astype(int); d=hi-lo; W_=int(max(d[:,0].max(),(d.prod(1).sum()*1.25)**.5)); x=y=q=0; yj=np.zeros((n,2),int)
        for i in np.argsort(-d[:,1]):
            if x+d[i,0]>W_: x=0; y+=q; q=0
            yj[i]=x,y; x+=d[i,0]; q=max(q,d[i,1])
        H_=y+q; me=o.data; v=me.uv_layers.get('vaq') or me.uv_layers.new(name='vaq'); v.data.foreach_set('uv',((u-lo[k]+yj[k])/[W_,H_]).ravel()); v.active=True; v.active_render=True; return W_,H_,lo,d,yj
    pm=M('past'); tn=pm.n('TexImage'); pm.t.nodes.active=tn; [o.data.materials.append(pm.m) for o in LK+LY]; kn=1 if NAM else 2
    for TO,GR,(w_,h_) in(('kiyim',O3[:nkiy],HAJM),('yuz',O3[nkiy:],YUZ)):
        for tur in('rang','rmj','normal','ao'):
            KAT=np.zeros((h_*kn,w_*kn,3),'f2'); sc.cycles.samples={'ao':4}.get(tur,1) if kn==2 else 6
            for m in bpy.data.materials:
                if m.name!='past' and m.node_tree and any(n.type=='BSDF_PRINCIPLED' for n in m.node_tree.nodes): manba(m,'normal' if tur=='ao' else tur)
            kor={h.name for _,H,*_ in GR for h in H}
            for o,H,ms,_ in GR:
                W_,H_,lo,d_,yj=joyla(o,w_*kn,h_*kn); im=bpy.data.images.new('p',W_,H_,alpha=True,float_buffer=True); im.colorspace_settings.name='Non-Color'; im.generated_color=(0,0,0,0); tn.image=im; tanla(o,H); sc.render.bake.cage_extrusion=ms; sc.render.bake.max_ray_distance=ms*(2.5 if ms>.0016 else 2.)+(.02 if 'moyna' in o.name or 'telpak' in o.name else 0)
                if tur=='ao':
                    for l_ in LK+LY: l_.hide_render=l_ is not o
                    for b in bpy.data.objects:
                        if b.type=='MESH' and b.name[:2]!='y_': b.hide_render=b.name not in kor or (b.name[:5]=='plash')!=(o.name[2:7]=='plash')
                else:
                    HN={h.name for h in H}|{o.name}
                    for b in bpy.data.objects: b.hide_render=b.name not in HN # sahna har gal qayta quriladi
                bpy.ops.object.bake(type={'normal':'NORMAL','ao':'AO'}.get(tur,'EMIT'),use_clear=False)
                a=np.zeros(W_*H_*4,'f4'); im.pixels.foreach_get(a); a=a.reshape(H_,W_,4); bpy.data.images.remove(im)
                for (x0,y0),(dx,dy),(x1,y1) in zip(lo,d_,yj):
                    X0,Y0=max(0,-x0),max(0,-y0); X1,Y1=min(dx,w_*kn-x0),min(dy,h_*kn-y0); t=a[y1+Y0:y1+Y1,x1+X0:x1+X1]; m_=t[...,3]>0; KAT[y0+Y0:y0+Y1,x0+X0:x0+X1][m_]=t[...,:3][m_]
            a=KAT[::-1]; [np.save(f'{SAQ}_{TO}_{k_}.npy',a[...,i_:i_+1].repeat(3,-1)) for i_,k_ in enumerate(('ruh','metal','jamoa'))] if tur=='rmj' else np.save(f'{SAQ}_{TO}_{tur}.npy',a); T(TO,tur)
    # ---------- geometriya
    D={}
    for ix,(o,H,ms,wf) in enumerate(O3):
        me=o.data; n=len(me.vertices); k=len(me.loops); p=np.zeros(n*3); me.vertices.foreach_get('co',p); p=p.reshape(-1,3); li=np.zeros(k,int); me.loops.foreach_get('vertex_index',li); u=guv(o); nr_=np.zeros(k*3); me.corner_normals.foreach_get('vector',nr_); nm=o.name; D[nm+'|p']=p; D[nm+'|t']=li.reshape(-1,3); D[nm+'|u']=u.reshape(-1,3,2); D[nm+'|n']=nr_.reshape(-1,3,3); D[nm+'|k']=np.array('kiyim' if ix<nkiy else 'yuz')
        if wf and wf[0]=='w': d,i=cKDTree(wf[2]).query(p,k=min(4,len(wf[2]))); w=1/(d+1e-4); D[nm+'|w']=(wf[1][i]*w[...,None]).sum(1)/w.sum(1)[:,None]
        elif wf: D[nm+'|b']=np.array(wf[1] if wf[0]=='b' else 'plash')
        if me.attributes.get('m00'): mm=np.zeros((28,n*3),'f4'); [me.attributes['m%02d'%q].data.foreach_get('vector',mm[q]) for q in range(28)]; D[nm+'|m']=mm.reshape(28,n,3)
        if me.attributes.get('ref'): q=np.zeros(n*3,'f4'); me.attributes['ref'].data.foreach_get('vector',q); D[nm+'|ref']=q.reshape(-1,3)
    np.savez(SAQ+'.npz',**D); T('pishdi')
exec(open('odamlar3.py').read())
