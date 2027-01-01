# 1-bosqich: batafsil model -> yengil bo'laklar + UV atlas + pishirish. Natija: pish/*.npz va rasmlar. Ishlatish: oyin1.py <yuz|kiyim|zirh> <o'lcham>
import sys,time; sys.path.insert(0,'.'); t0=time.time(); from harakat import *; import zirh_bl as Z
TO,RES=sys.argv[1],int(sys.argv[2]); K='_4' if RES>4000 else ''; bpy.ops.wm.read_factory_settings(use_empty=True); V,P,r=odam(); matlar(); T=lambda *a:print(round(time.time()-t0,1),*a,flush=True)
sc=bpy.context.scene; C=bpy.context
def tanla(o,l=()):
    bpy.ops.object.select_all(action='DESELECT'); [x.select_set(True) for x in l]; o.select_set(True); C.view_layer.objects.active=o
def nusxa(o,nom,kes=None):
    """o ning nusxasi; kes(markazlar)->saqlanadigan yuzalar"""
    me=o.data.copy(); n=bpy.data.objects.new(nom,me); sc.collection.objects.link(n)
    if kes is not None:
        c=np.zeros(len(me.polygons)*3); me.polygons.foreach_get('center',c); k=kes(c.reshape(-1,3)); bm=bmesh.new(); bm.from_mesh(me); bm.faces.ensure_lookup_table(); bmesh.ops.delete(bm,geom=[f for f,q in zip(bm.faces,k) if not q],context='FACES'); bm.to_mesh(me); bm.free()
    return n
def yengil(o,soni):
    me=o.data; bm=bmesh.new(); bm.from_mesh(me); bmesh.ops.triangulate(bm,faces=bm.faces); bm.to_mesh(me); bm.free(); k=len(me.polygons)
    if k>soni: m=o.modifiers.new('d','DECIMATE'); m.ratio=soni/k; m.use_collapse_triangulate=True; tanla(o); bpy.ops.object.modifier_apply(modifier='d')
    o.data.polygons.foreach_set('use_smooth',[True]*len(o.data.polygons)); return o
def yuzasi(nom,p,f,uv=None): return setka(nom,np.asarray(p),[tuple(map(int,q)) for q in f],None)
LAM=[]; OG=[] # (yengil, [asllari], nur masofasi, vazn(V)->og'irliklar yoki None)
def WQ(p,W0=None,P0=None,k=4): d,i=(Z.TR_ if P0 is None else cKDTree(P0)).query(p,k=k); w=1/(d+1e-4); return ((Z.WT_ if W0 is None else W0)[i]*w[...,None]).sum(1)/w.sum(1)[:,None]
def toj():
    """tinch paytdagi bosh kiyimi: Gerasimov haykalidagi qirrali gumbaz, eshilgan hoshiya, old tomonda uch bargli bezak"""
    from scipy.interpolate import PchipInterpolator as PC
    hb=np.array([0,-.026,.776]); wh=np.zeros((1,len(SUY))); wh[0,WI['Head']]=1; kg=lambda p:p*[.98,1.18,1]+hb; q=np.array([(.1005,.0),(.1045,.045),(.1035,.075),(.096,.105),(.081,.132),(.058,.152),(.034,.165),(.018,.176),(.0115,.190)]); t_=np.linspace(0,1,48); q=np.c_[PC(np.linspace(0,1,len(q)),q[:,0])(t_),PC(np.linspace(0,1,len(q)),q[:,1])(t_)]
    p,f=aylan(q,192,16,.055*ss(.045,.075,q[:,1])*ss(.185,.15,q[:,1])); Z.qosh('hoshiya',kg(p),f,np.c_[np.tile(np.arange(192)/192*5,48),np.repeat(t_*2.6,192)],1.,wh.repeat(len(p),0),True,'toj')
    def h(pr,mat,uvk=5.,n=144): p,f=aylan(pr,n); Z.qosh(mat,kg(p),f,np.c_[np.tile(np.arange(n)/n*uvk,len(pr)),np.repeat(np.linspace(0,1,len(pr)),n)],1.,wh.repeat(len(p),0),True,'toj_'+mat)
    h([(.1035,.008),(.1075,.012),(.1085,.028),(.1075,.046),(.1045,.050)],'islimiy',3); to=lambda r,z,k:[(r+k*np.cos(x),z+k*np.sin(x)) for x in np.linspace(0,2*np.pi,9)]; h(to(.1055,.051,.0032),'tilla')
    h([(.0001,.236),(.005,.233),(.0095,.222),(.0105,.212),(.0075,.202),(.0062,.196),(.0125,.190),(.0120,.184),(.016,.178)],'tilla',n=32)
    n,k=200,10; a=np.arange(n)*2*np.pi/n; c=np.linspace(0,2*np.pi,k,endpoint=False); r=.1058; kk=.0058*(1+.22*np.cos(c[:,None]*2+a[None]*64)); p=np.stack([(r+kk*np.cos(c[:,None]))*np.sin(a),-(r+kk*np.cos(c[:,None]))*np.cos(a),.003+kk*np.sin(c[:,None])],-1).reshape(-1,3); Z.qosh('tilla',kg(p),tor(k+1,n)[:-n]+[((k-1)*n+b,(k-1)*n+(b+1)%n,(b+1)%n,b) for b in range(n)],None,.9,wh.repeat(len(p),0),True,'toj_tilla')
    for x,z,rx,rz in((0,.068,.0085,.014),(.0135,.053,.0095,.0075),(-.0135,.053,.0095,.0075),(0,.045,.006,.010)):
        p,f=aylan([(.0001,.010),(.35,.0094),(.7,.0066),(.95,.0018),(1.,-.004)],20); Z.qosh('tilla',kg(np.c_[x+p[:,0]*rx,-.1085-p[:,2]+.0*p[:,0]+abs(z-.05)*.12,z+p[:,1]*rz]),f,None,1.1,wh.repeat(len(p),0),True,'toj_tilla')
    p,f=aylan([(.0001,.0155),(.5,.0145),(.9,.010),(1.,.004)],16); Z.qosh('qizil',kg(np.c_[p[:,0]*.0052,-.1085-p[:,2],.055+p[:,1]*.0062]),f,None,1.6,wh.repeat(len(p),0),True,'toj_yoqut')
def qoshimcha():
    """qilich va plash: o'yindagi suyaklar joyida (gavda holatidan mustaqil), mo'ynali yoqa"""
    ar,bosh_,oxir,cu=skelet(P); ZS=.849; qilich(P,cu,ar,(np.array([-.2993,-.0233+.004,.82535-ZS]),np.array([0,-1.,0]),np.array([0,0,-1.])))
    MAT['plash']=mato('plash',(.17,.008,.010,1),tuk=.9,ruh=.75,toq=900.)
    a=np.linspace(-1,1,61); s=np.linspace(0,1,61); kx,ky=np.meshgrid(a,s); x=kx*(.25+.075*ss(0,.3,ky)+.045*ss(.5,1,ky)); zc=.09+.168*np.maximum(ky,1e-4)**.62; y=zc-(zc-.015-.125*ky)*(np.abs(kx)+1e-4)**2.2; p=np.stack([-x,y,1.42-1.27*ky-ZS],-1).reshape(-1,3); f=tor(61,61,False); hm=lambda q:abs(kx.ravel()[q[0]]+1/60)>.915 or ky.ravel()[q[0]]>.945
    u=np.c_[kx.ravel(),ky.ravel()*1.6]; Z.qosh('plash',p,[q for q in f if not hm(q)],u,None,np.zeros((len(p),len(SUY))),True,'plash'); e=np.abs(kx).ravel()>.90; uh=np.where(e[:,None],np.c_[ky.ravel()*3.4,(1-np.abs(kx).ravel())/.085],np.c_[kx.ravel()*1.3,(ky.ravel()-.945)/.055]); Z.qosh('hoshiya',p,[q for q in f if hm(q)],uh,None,np.zeros((len(p),len(SUY))),True,'plash_h')
    m=M('moyna'); k=m.n('TexCoord').outputs['Object']; n1=m.n('TexNoise',{'Vector':m.n('Mapping',{0:k,3:(1,1,.25)}),'Scale':260.,'Detail':6.}); n2=m.n('TexNoise',{'Vector':k,'Scale':22.,'Detail':3.}); m.q(Base_Color=m.mix(m.math('MULTIPLY',n1.outputs[0],n2.outputs[0]),(.012,.006,.003,1),(.30,.16,.075,1)),Roughness=.9,Normal=m.bump(n1.outputs[0],1.,.006)); MAT['moyna']=m.m
    n=90; q=np.linspace(.085,.915,n); an=q*2*np.pi; Fb=[[v for v,_ in f] for f in G0['body'] if P[[v for v,_ in f]][:,2].min()>.25 and abs(P[[v for v,_ in f]][:,0]).max()<.23]; old=np.cos(an); mk=np.stack([0*an,0*an-.012,0*an+.500],1); d=nz(np.stack([np.sin(an)*1.25,-np.cos(an),.34*(1-old)+.52*np.sin(an)**2-.30*np.maximum(old,0)],-1)); r=nur_sirt(P,Fb,mk,d); r=gaussian_filter1d(np.where(np.isnan(r),np.nanmedian(r),r),3); o=mk+d*(r+.026)[:,None]; t=nz(np.gradient(o,axis=0)); e1=nz(np.cross(t,d)); e2=np.cross(t,e1); c=np.linspace(0,2*np.pi,14,endpoint=False); R=.030*np.minimum(1,np.minimum(np.arange(n),n-1-np.arange(n))/5+.15); pm_=np.concatenate([o+R[:,None]*(1.35*np.cos(x)*e1+.72*np.sin(x)*e2)*(1+.10*np.sin(np.arange(n)*1.7+x*3))[:,None] for x in c]); g=tor(14,n,False)+[(13*n+b,13*n+b+1,b+1,b) for b in range(n-1)]; Z.qosh('moyna',pm_,g,None,None,None,True,'moyna')
G=Z.zirh(P); toj(); TO=='kiyim' and qoshimcha(); O=dict((o.name,(o,W)) for o,W in tugat(Z.TR_,Z.WT_)); T('model',list(O))
for k_ in('tilla','toj_tilla','toj_yoqut','dasta_t','girih','d_tilla'): # bezaklarning yuzi tashqariga qarasin
    if k_ in O: bm=bmesh.new(); bm.from_mesh(O[k_][0].data); bmesh.ops.recalc_face_normals(bm,faces=bm.faces); bm.to_mesh(O[k_][0].data); bm.free()
def ol(nom): return O[nom]
def qism(nom,soni,kes=None,masofa=.004,asl=None,wk=4):
    o,W=ol(nom); co=np.zeros(len(o.data.vertices)*3); o.data.vertices.foreach_get('co',co); co=co.reshape(-1,3); y=yengil(nusxa(o,'y_'+nom,kes),soni); y.data.materials.clear(); OG.append((y,[o] if asl is None else asl,masofa,lambda p:WQ(p,W,co,wk))); return y
def qator(nom,G_,S,A,asl,wf,masofa=.012,chiq=(.0035,.0085),pas=.62,yop=False):
    """lamellar qatorlari: har qator alohida tasma, pasti bo'rtib turadi"""
    p=[];f=[];w=[];n=0; a=np.linspace(*A[:3])
    for i,s in enumerate(S):
        h=(S[1]-S[0]); lv=[]
        for s_,q in((s-h*pas,chiq[0]),(s+h*pas,chiq[1]),(s+h*(pas+.02),chiq[0]-.003)):
            k=a if len(A)<4 else .5+(a-.5)*(1-A[3]*max(0,min(1,s_)))*1.; x=G_(np.full(len(a),s_),k); u=G_(np.full(len(a),s_),k+3e-3)-G_(np.full(len(a),s_),k-3e-3); v=G_(np.full(len(a),max(0,s_-.03)),k)-G_(np.full(len(a),min(1,s_+.03)),k); lv.append(x+nz(np.cross(v,-u))*q); w+=[wf(s_,kk,c) for kk,c in zip(k,x)]
        g=tor(3,len(a),yop); f+=[tuple(j+n for j in q[::-1]) for q in g]; p.append(np.concatenate(lv)); n+=3*len(a)
    p=np.concatenate(p); LAM.append((p,f,np.array(w)))
if TO=='yuz':
    b=haykal_ob(r['tana']); MV=np.zeros((13380,2)); 
    for f in G0['body']:
        for v,t in f: MV[v]=U0[t]
    bo=lambda c:(c[:,2]>.565)&(np.abs(c[:,0])<.125); ql=lambda s:(lambda c:(c[:,0]*s>.34)&(c[:,2]<.262))
    # past: bir marta bo'lingan to'r, haykal bilan
    import mimika_bl as Mi; DM,QM=Mi.kanallar(V[:len(V)],G0,lambda v,f,o=None:(mhclo(v,f),None,None),ASL=S+'asl/')
    def mim_(o,d): # mimika siljishlari nuqta ustuni bo'lib bo'lish va soddalashtirishdan o'tadi
        for k in range(28): o.data.attributes.new('m%02d'%k,'FLOAT_VECTOR','POINT').data.foreach_set('vector',B3(d[k])[:len(o.data.vertices)].astype('f4').ravel())
    o1=setka('past',P[:13380],G0['body'],U0); mim_(o1,DM); mim_(r['koz'],QM['koz'][3]); haykal_ob(o1,1)
    y=yengil(nusxa(o1,'y_bosh',bo),8600); OG.append((y,[b],.004,None))
    for s in(1,-1): OG.append((yengil(nusxa(o1,'y_qol'+'LR'[s<0],ql(s)),1100),[b],.004,None))
    bm=bmesh.new(); bm.from_mesh(r['koz'].data); ul=bm.loops.layers.uv.active; im=bpy.data.images.load(A+'eyes/materials/brown_eye.png'); ax=np.zeros(im.size[0]*im.size[1]*4,'f4'); im.pixels.foreach_get(ax); ax=ax.reshape(im.size[1],im.size[0],4)[...,3]; bor=set(); och=[]
    for f0 in bm.faces: # shox pardaning shaffof qobig'i tashlanadi
        if f0 in bor: continue
        q=[f0]; bor.add(f0)
        for f in q:
            for e in f.edges:
                for g in e.link_faces:
                    if g not in bor: bor.add(g); q.append(g)
        a=np.mean([ax[min(int(l[ul].uv.y*ax.shape[0]),ax.shape[0]-1),min(int(l[ul].uv.x*ax.shape[1]),ax.shape[1]-1)] for f in q for l in f.loops]); T('koz qismi',len(q),round(float(a),2)); och+=q if a<.5 else []
    bmesh.ops.delete(bm,geom=och,context='FACES'); bm.to_mesh(r['koz'].data); bm.free()
    OG.append((yengil(nusxa(r['koz'],'y_koz'),700),[r['koz']],.001,None))
    for nom,pap,ts,n in(('tish','teeth/teeth_base/teeth_base','teeth/teeth_base/teeth.png',700),('til','tongue/tongue01/tongue01','tongue/tongue01/tongue01_diffuse.png',130)):
        m=M(nom); m.q(Base_Color=(.42,.35,.25,1) if nom=='tish' else (.30,.07,.06,1),Roughness=.3); _,u,g=obj_oqi(A+pap+'.obj'); q=setka(nom,B3(mhclo(V,A+pap+'.mhclo')),sum(g.values(),[]),u,m.m); mim_(q,QM[nom][3]); OG.append((yengil(nusxa(q,'y_'+nom),n),[q],.001,None))
elif TO=='kiyim':
    qism('koylak',2900,lambda c:c[:,2]>.09); qism('shim',700,lambda c:c[:,2]<.06); qism('etak',2000); qism('etak_h',1100); qism('yoqa',420); qism('etik',1300)
    for nom,n in(('toj',1100),('toj_islimiy',260),('toj_tilla',1100),('toj_yoqut',40),('tig',260),('dasta',200),('dasta_t',520),('plash',900),('plash_h',420),('moyna',900)): qism(nom,n)
    for nom in('charm','tilla'): # belbog' va uning to'g'asi zirhsiz ham ko'rinadi
        o,W=ol(nom); z=np.zeros(len(o.data.vertices)*3); o.data.vertices.foreach_get('co',z); qism(nom,420 if nom=='charm' else 950,lambda c:(c[:,2]>.075)&(c[:,2]<.18)&(np.abs(c[:,0])<.26)&(c[:,1]>-.22))
elif TO=='zirh':
    pl=[ol(k)[0] for k in('polat','ip','tilla')]; lam=[ol('polat')[0],ol('ip')[0]]
    E_=Z.EK # zirh() ichidagi funksiyalar
    va=lambda s,a,c:WQ(c[None])[0]
    qator('gavda',lambda s,a:G(.482-.342*np.clip(s,-.05,1.05),a,.007),np.arange(16)/15,(0,1,49),pl,va,chiq=(.0045,.0075),yop=False)
    for k,(a0,a1) in enumerate(((.022,.485),(.515,.978))): qator('etak%d'%k,E_['Ge'],np.arange(10)/9,(a0,a1,27,.05),pl,E_['etv'])
    for L in('Left','Right'): qator('yelka'+L[0],E_['Gk'+L],np.arange(8)/7,(-.41,.41,17),pl,E_['vk'+L])
    n=0; fl=[]
    for p,f,w in LAM: fl+=[tuple(j+n for j in q) for q in f]; n+=len(p)
    lp=np.concatenate([p for p,_,_ in LAM]); lw=np.concatenate([w for *_,w in LAM]); OG.append((yuzasi('y_lamellar',lp,fl),pl,.012,lambda q:WQ(q,lw,lp,3))) # plastinkalar faqat bir marta pishiriladi
    for nom,n in(('yelka',240),('bilak',560),('bilak_h',300),('boldir',300),('boldir_h',120),('dubulga',1900),('d_girih',380),('d_tilla',900),('girih',160),('zanjir_ust',700),('aventail',900)): qism(nom,n)
    o,W=ol('polat'); co=np.zeros(len(o.data.vertices)*3); o.data.vertices.foreach_get('co',co); qism('polat',900,lambda c:(np.hypot(c[:,0],c[:,2]-.345)<.0588)&(np.abs(c[:,1])>.0)&E_['oyna'](c),masofa=.003)
    qism('tilla',700,lambda c:E_['oyna'](c)&(np.hypot(c[:,0],c[:,2]-.345)>.0765),masofa=.003)
T('yengil',sum(len(o.data.polygons) for o,*_ in OG))
# ---------- UV atlas
for o,*_ in OG:
    me=o.data; me.materials.clear(); u=me.uv_layers.get('atlas') or me.uv_layers.new(name='atlas'); u.active=True; u.active_render=True
L=[o for o,*_ in OG]; tanla(L[0],L)
if TO=='yuz':
    for o in L: # MakeHuman orolchalari saqlanadi: yuzda chok bo'lmasin
        u=np.zeros(len(o.data.loops)*2); o.data.uv_layers[0].data.foreach_get('uv',u); o.data.uv_layers['atlas'].data.foreach_set('uv',u)
    bpy.ops.object.mode_set(mode='EDIT'); bpy.ops.mesh.select_all(action='SELECT'); bpy.ops.uv.select_all(action='SELECT'); bpy.ops.uv.average_islands_scale(); bpy.ops.object.mode_set(mode='OBJECT')
    for o in L:
        k={'y_bosh':1.,'y_qolL':.55,'y_qolR':.55,'y_koz':1.25,'y_tish':.45,'y_til':.4}[o.name]; d=o.data.uv_layers['atlas'].data; u=np.zeros(len(o.data.loops)*2); d.foreach_get('uv',u); u=u.reshape(-1,2)
        if o.name=='y_bosh': # og'iz bo'shlig'i va ko'z kosasi: deyarli ko'rinmaydi, kichraytiriladi
            b2=bmesh.new(); b2.from_mesh(o.data); b2.faces.ensure_lookup_table(); ul=b2.loops.layers.uv['atlas']; bor=set()
            for f0 in b2.faces:
                if f0.index in bor: continue
                q=[f0]; bor.add(f0.index)
                for f in q:
                    for l in f.loops:
                        for g in l.edge.link_faces:
                            if g.index in bor: continue
                            ua={tuple(round(x,4) for x in m[ul].uv) for m in g.loops}
                            if tuple(round(x,4) for x in l[ul].uv) in ua and tuple(round(x,4) for x in l.link_loop_next[ul].uv) in ua: bor.add(g.index); q.append(g)
                li=[l.index for f in q for l in f.loops]; c=u[li].mean(0); s_=1. if len(q)>2500 else .32; T('orol',len(q)); u[li]=c+(u[li]-c)*s_
            b2.free()
        d.foreach_set('uv',(u*k).ravel())
else:
    bpy.ops.object.mode_set(mode='EDIT'); bpy.ops.mesh.select_all(action='SELECT'); bpy.ops.uv.smart_project(angle_limit=math.radians(66),island_margin=.0015,area_weight=.3); bpy.ops.object.mode_set(mode='OBJECT')
    for o in L:
        k={'y_shim':.35,'y_etik':.8,'y_toj':1.7,'y_toj_islimiy':1.9,'y_toj_tilla':1.25,'y_toj_yoqut':2.,'y_yoqa':1.5,'y_etak_h':1.15,'y_tilla':.8,'y_charm':.8,'y_dubulga':1.5,'y_d_girih':1.8,'y_girih':1.5,'y_aventail':1.,'y_zanjir_ust':.9,'y_tig':1.6,'y_dasta':1.2,'y_dasta_t':1.2,'y_plash':.45,'y_plash_h':.9,'y_moyna':.8}.get(o.name,1.); d=o.data.uv_layers['atlas'].data; u=np.zeros(len(o.data.loops)*2); d.foreach_get('uv',u); d.foreach_set('uv',u*k)
bpy.ops.object.mode_set(mode='EDIT'); bpy.ops.mesh.select_all(action='SELECT'); bpy.ops.uv.select_all(action='SELECT'); bpy.ops.uv.pack_islands(margin=.0025,rotate=TO!='yuz'); bpy.ops.object.mode_set(mode='OBJECT')
if TO=='yuz': # o'ng yuqori burchak soch tolalari uchun bo'sh qoladi
    for o in L: d=o.data.uv_layers['atlas'].data; u=np.zeros(len(o.data.loops)*2); d.foreach_get('uv',u); d.foreach_set('uv',u*[.0+.0,1][0]+u*.94)
T('uv')
# ---------- pishirish
def manba(mat,tur):
    """materialning rang / g'adir-budir / metall kirishini nurlanishga ulaydi"""
    t=mat.node_tree; p=next((n for n in t.nodes if n.type=='BSDF_PRINCIPLED'),None); o=next(n for n in t.nodes if n.type=='OUTPUT_MATERIAL'); e=t.nodes.get('pish') or t.nodes.new('ShaderNodeEmission'); e.name='pish'
    if tur=='normal': t.links.new(p.outputs[0],o.inputs[0]); return
    i=p.inputs[{'rang':'Base Color','ruh':'Roughness','metal':'Metallic'}[tur]] if tur!='ajin' else None
    for l in list(e.inputs[0].links): t.links.remove(l)
    if tur=='ajin': a=t.nodes.get('aj') or t.nodes.new('ShaderNodeAttribute'); a.name='aj'; a.attribute_name='ajin'; t.links.new(a.outputs['Fac'],e.inputs[0])
    elif i.links: t.links.new(i.links[0].from_socket,e.inputs[0])
    else: v=i.default_value; e.inputs[0].default_value=tuple(v) if hasattr(v,'__len__') else (v,v,v,1)
    t.links.new(e.outputs[0],o.inputs[0])
sc.render.engine='CYCLES'; sc.cycles.device='CPU'; sc.cycles.use_denoising=False; sc.render.bake.margin=int(RES/256); sc.render.bake.use_selected_to_active=True; sc.render.bake.normal_g='POS_Y'
pm=M('past'); tn=pm.n('TexImage'); pm.t.nodes.active=tn; [o.data.materials.append(pm.m) for o in L]
if TO=='yuz':
    me=r['tana'].data; Q_=np.zeros(len(me.vertices)*3,'f4'); me.attributes['ref'].data.foreach_get('vector',Q_); d=np.zeros(len(me.vertices)); Q_=Q_.reshape(-1,3).astype(float); h=Q_[:,2]>.6; d[h]=np.clip(-ajin_d(Q_[h])/1.6,0,1); me.attributes.new('ajin','FLOAT','POINT').data.foreach_set('value',d.astype('f4'))
    for o in(x for x in bpy.data.objects if x.name in('koz','tish','til')): o.data.attributes.new('ajin','FLOAT','POINT')
sc.world=sc.world or bpy.data.worlds.new('w'); sc.world.light_settings.distance=.035
FAQ=sys.argv[3].split(',') if len(sys.argv)>3 else None # faqat shu qavatlar
for tur in('rang','ruh','metal','normal')+(('ajin',) if TO=='yuz' else ())+(('ao',) if not K else ()):
    if FAQ and tur not in FAQ: continue
    if tur=='ao': # faqat shu to'plamning o'zi soya tashlaydi
        kor={h.name for _,H,*_ in OG for h in H}
        for o in bpy.data.objects: o.hide_render=o.name not in kor and o.name[:2]!='y_'
    im=bpy.data.images.new(tur,RES,RES,alpha=False,float_buffer=tur!='rang' or True); im.colorspace_settings.name='Non-Color'; im.generated_color=(.5,.5,1,1) if tur=='normal' else (0,0,0,1); tn.image=im; sc.cycles.samples=({'rang':6,'normal':4,'ao':10}.get(tur,2) if RES<4000 else {'rang':3,'normal':2}.get(tur,1))
    for m in bpy.data.materials:
        if m.name!='past' and m.node_tree and any(n.type=='BSDF_PRINCIPLED' for n in m.node_tree.nodes): manba(m,'normal' if tur=='ao' else tur)
    for o,H,ms,_ in OG:
        tanla(o,H); sc.render.bake.cage_extrusion=ms; sc.render.bake.max_ray_distance=ms*2.5
        if tur=='ao':
            for l_ in L: l_.hide_render=l_ is not o
            if TO=='kiyim':
                for n_ in kor: bpy.data.objects[n_].hide_render=o.name[:7]=='y_plash' and n_[:5]!='plash' or o.name[:7]!='y_plash' and n_[:5]=='plash' # plash alohida, hilpiraydi
        bpy.ops.object.bake(type={'normal':'NORMAL','ao':'AO'}.get(tur,'EMIT'),use_clear=False)
    a=np.zeros(RES*RES*4,'f4'); im.pixels.foreach_get(a); np.save(S+f'pish/{TO}_{tur}{K}.npy',a.reshape(RES,RES,4)[::-1,:,:3].astype('f2')); T(tur)
# ---------- geometriya
D={}
for o,H,ms,wf in OG:
    me=o.data; n=len(me.vertices); k=len(me.loops); p=np.zeros(n*3); me.vertices.foreach_get('co',p); p=p.reshape(-1,3); li=np.zeros(k,int); me.loops.foreach_get('vertex_index',li); u=np.zeros(k*2); me.uv_layers['atlas'].data.foreach_get('uv',u); nr_=np.zeros(k*3); me.corner_normals.foreach_get('vector',nr_); ls=np.zeros(len(me.polygons),int); me.polygons.foreach_get('loop_total',ls)
    if ls.max()>3: me.calc_loop_triangles(); t=np.zeros(len(me.loop_triangles)*3,int); me.loop_triangles.foreach_get('loops',t)
    else: t=np.arange(k)
    nm=o.name; D[nm+'|p']=p; D[nm+'|t']=li[t].reshape(-1,3); D[nm+'|u']=u.reshape(-1,2)[t].reshape(-1,3,2); D[nm+'|n']=nr_.reshape(-1,3)[t].reshape(-1,3,3)
    if wf: D[nm+'|w']=wf(p)
    if me.attributes.get('m00'):
        mm=np.zeros((28,n*3),'f4'); [me.attributes['m%02d'%q].data.foreach_get('vector',mm[q]) for q in range(28)]; D[nm+'|m']=mm.reshape(28,n,3)
    if me.attributes.get('ref'): q=np.zeros(n*3,'f4'); me.attributes['ref'].data.foreach_get('vector',q); D[nm+'|ref']=q.reshape(-1,3)
FAQ or np.savez(S+f'pish/{TO}.npz',**D); T('tamom',{k[:-2]:len(v) for k,v in D.items() if k.endswith('|t')})
