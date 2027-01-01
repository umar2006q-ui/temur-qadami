"""Uy hayvonlari Blenderda: asl (CC-BY) modellar silliqlanadi, juni va yungi bo'rtma qilib yasaladi, yengil modelga pishiriladi.
hayvon_bl.py pish <nom>...   har hayvon alohida -> pish/h_<nom>.npz
hayvon_bl.py yig             hammasini 2048 atlasga va model/*.glb ga"""
import os; ISH=os.environ.get("ISH","ish/") # vaqtinchalik ish papkasi
import sys,os,io,json,ctypes,numpy as np
SP=ISH+''; TQ=os.environ.get('TQ',SP+'tq/'); MN=SP+'hay/'; PI=SP+'bl/pish/'; sys.path.insert(0,os.path.dirname(os.path.abspath(__file__))); import glb
nz=lambda v:v/(np.linalg.norm(v,axis=-1,keepdims=True)+1e-12)
ss=lambda a,b,x:(lambda t:t*t*(3-2*t))(np.clip((x-a)/(b-a),0,1))
FL,FR,BL,BR,NECK=1,2,3,4,5
# nomi: (bo'yi, burish, darajalar, atlas x,y,en, yung: qadam m, chuqurlik m, rang kuchi, cho'zilishi)
H=dict(tuya=(2.35,90,(5600,1355,308,93),(0,0,1024),(.011,.0040,.30,.22)),sigir=(1.42,180,(4300,1200,296,110),(1024,0,1024),(.0055,.0013,.22,.10)),
 qoy=(.86,180,(1900,420,126,60),(0,1024,704),(.016,.006,.30,.9)),echki=(.98,180,(1900,418,128,58),(704,1024,704),(.0075,.0040,.45,.10)),it=(.78,0,(3500,880,178,69),(1408,1024,640),(.0070,.0030,.40,.13)),
 tovuq=(.40,90,(1400,360,37,22),(0,1728,320),(.006,.0006,.12,.25)),xoroz=(.52,180,(2200,500,113,25),(320,1728,320),(.006,.0006,.12,.25)))
TOLA=(1728,1728,320); AT=2048
def asl(nom): # asl model o'yin o'lchamida (asbob/jangchi.py hayvon() bilan bir xil joylashuv)
    import trimesh; from scipy.spatial.transform import Rotation as Rot
    s=trimesh.load(MN+nom+'.glb',process=False); r=[]
    for n in s.graph.nodes_geometry:
        T,g=s.graph[n]; m=s.geometry[g]
        if len(m.faces)<100: continue
        r.append((trimesh.transform_points(m.vertices,T),np.asarray(m.visual.uv),np.asarray(m.faces),m.visual.material))
    L=np.cumsum([0]+[len(k[0]) for k in r]); v=np.vstack([k[0] for k in r]); uv=np.vstack([k[1] for k in r]); F=np.vstack([k[2]+l for k,l in zip(r,L)]); boy,yon=H[nom][:2]; v=v-[0,v[:,1].min(),0]; v=v@Rot.from_euler('y',yon,degrees=True).as_matrix().T; v*=boy/v[:,1].max()
    if nom=='tuya': ok=~((v[:,2]<-1.2)&(v[:,1]<1.45)); F=F[ok[F].all(1)]
    z0,z1=np.percentile(v[v[:,1]<boy*.12][:,2],[2,98]); v[:,2]-=(z0+z1)/2; v[:,0]-=np.median(v[:,0]); return v,uv,F,r[0][3],(z1-z0)/2
def vazn(nom,v,h):
    boy=H[nom][0]; x,y,z=v.T; yq=boy*(.52 if nom=='tuya' else .42); o=y<yq; p=np.zeros(len(v)); w=np.zeros((len(v),4)); w[:,3]=1
    if nom in('tovuq','xoroz'): o=y<boy*.24; p[o]=np.where(x<0,FL,FR)[o]; w[o,0]=1-ss(boy*.2,boy*.27,y[o]); b=(z<0)&(y>boy*.5); p[b]=NECK; w[b,0]=ss(boy*.5,boy*.72,y)[b]
    else: p[o]=np.where(z<0,np.where(x<0,FL,FR),np.where(x<0,BL,BR))[o]; w[:,0]=np.where(o,1-ss(yq*.72,yq,y),0); w[:,1]=np.where(o,1-ss(yq*.42,yq*.56,y),0); b=(z<-h*1.05)&(y>yq); p[b]=NECK; w[b,0]=ss(h*1.05,h*1.9,-z)[b]
    return p,w
def yopiq(v,F,q=.006): # ochiq skanerdan yopiq silliq shakl: nuqta buluti -> to'ldirilgan hajm -> yuza
    import trimesh; from scipy import ndimage as nd; from skimage.measure import marching_cubes
    t=trimesh.Trimesh(v,F,process=False); p=trimesh.sample.sample_surface(t,900000,seed=1)[0]; a=p.min(0)-8*q; g=np.zeros(np.ceil((p.max(0)+8*q-a)/q).astype(int),bool); g[tuple(((p-a)/q).astype(int).T)]=1
    b=nd.ball if hasattr(nd,'ball') else nd.iterate_structure(nd.generate_binary_structure(3,1),3); d=nd.binary_dilation(g,b); d=nd.binary_fill_holes(d); [d.__setitem__(s_,nd.binary_fill_holes(d[s_])) for i in range(d.shape[2]) for s_ in [(slice(None),slice(None),i)]]; d=nd.binary_erosion(d,nd.iterate_structure(nd.generate_binary_structure(3,1),2)); l,n=nd.label(d); d=l==1+np.argmax(np.bincount(l.ravel())[1:]); V,G,_,_=marching_cubes(nd.gaussian_filter(d.astype('f4'),1.1),.5); V=V*q+a+q/2; return V,G if trimesh.Trimesh(V,G,process=False).volume>0 else G[:,::-1].copy()
def pish(nom):
    import bpy; from scipy.spatial import cKDTree
    v,uv,F,mat,h=asl(nom); boy,_,LOD,(_,_,RES),(Q,CH,RK,CZ)=H[nom]; bpy.ops.wm.read_factory_settings(use_empty=True); S=bpy.context.scene; B=lambda p:np.c_[p[:,0],-p[:,2],p[:,1]]; oy=lambda p:np.c_[p[:,0],p[:,2],-p[:,1]] # o'yin <-> Blender
    def mesh(n,P,F,U=None):
        me=bpy.data.meshes.new(n); me.from_pydata(B(P).tolist(),[],F.tolist())
        if U is not None: me.uv_layers.new(name='asl').data.foreach_set('uv',U[F].astype('f4').ravel())
        me.validate(); me.polygons.foreach_set('use_smooth',[True]*len(me.polygons)); o=bpy.data.objects.new(n,me); S.collection.objects.link(o); return o
    def akt(*o): bpy.ops.object.select_all(action='DESELECT'); [q.select_set(True) for q in o]; bpy.context.view_layer.objects.active=o[-1]
    def mod(o,t,**k):
        m=o.modifiers.new('m',t); [setattr(m,a,b) for a,b in k.items()]; akt(o); bpy.ops.object.modifier_apply(modifier='m')
    def olchov(o): q=np.zeros(len(o.data.vertices)*3,'f4'); o.data.vertices.foreach_get('co',q); return oy(q.reshape(-1,3))
    def nor(o): q=np.zeros(len(o.data.vertices)*3,'f4'); o.data.vertices.foreach_get('normal',q); return oy(q.reshape(-1,3))
    yp=yopiq(v,F) if nom=='it' else None # it: shakl ham, bo'rtma ham yopiq yuzadan
    Y=mesh('yuqori',v,F,uv) if nom!='it' else mesh('yuqori',*yp,np.zeros((len(yp[0]),2))); mod(Y,'WELD',merge_threshold=boy*2e-4)
    if nom in('qoy','echki','sigir'): mod(Y,'SUBSURF',levels=2 if nom!='qoy' else 3)
    if nom=='tuya': mod(Y,'SUBSURF',levels=1)
    P=olchov(Y); N=nor(Y); yq=boy*(.52 if nom=='tuya' else .42); x,y,z=P.T; oyoq=1-ss(yq*.75,yq*1.05,y); bosh=ss(h*1.35,h*1.75,-z)*ss(yq,yq*1.5,y) if nom not in('tovuq','xoroz') else ss(boy*.6,boy*.75,y)
    if nom=='qoy': # junning dumaloq bo'laklari: shaklning o'zi
        from scipy.spatial import cKDTree as K; r=np.random.default_rng(3); jun=(1-ss(.10,.24,-(y-yq*.95)/boy+.10))*(1-bosh*.9); jun=np.clip(jun*ss(yq*.75,yq*1.05,y),0,1)*(1-ss(h*1.5,h*1.75,-z)); q=P[r.choice(len(P),2600,replace=False)]; d,_=K(q).query(P,k=2); P2=P+N*(jun*(.004+.016*(1-np.clip(d[:,0]/.021,0,1)**2)))[:,None]; Y.data.vertices.foreach_set('co',B(P2).astype('f4').ravel()); Y.data.update()
    def dirs(d): d=nz(np.array(d,float)); a=nz(np.cross(d,[1,0,0.])); return np.stack([d*CZ,a,np.cross(d,a)])/Q # tola bo'ylab cho'zilgan o'lchov
    def att(n,a,t): at=Y.data.attributes.new(n,t,'POINT'); at.data.foreach_set('vector' if t=='FLOAT_VECTOR' else 'value',np.asarray(a,'f4').ravel())
    att('fa',P@dirs((0,-.55,1)).T,'FLOAT_VECTOR'); att('fb',P@dirs((0,-1,.15)).T,'FLOAT_VECTOR'); att('oy',np.clip(oyoq,0,1),'FLOAT'); att('kam',np.clip(1-.65*oyoq-.75*bosh,0.12,1),'FLOAT')
    if nom=='it': # skaner rasmi yaroqsiz: cho'pon iti tusi - tumshug'i, qulog'i va beli to'q, qorni och; asosiy tusni shader beradi
        q=.34-.16*ss(.62,.72,y)*(z>-.42)-.10*ss(.42,.56,y)*ss(-.30,-.1,z)+.06*ss(.34,.22,y)-.24*ss(-.50,-.56,z); att('tus',np.repeat(np.clip(q,.05,1)[:,None],3,1),'FLOAT_VECTOR')
    # past model
    L=mesh('past',v,F); mod(L,'WELD',merge_threshold=boy*2e-4)
    if nom in('it','tovuq'): bpy.data.objects.remove(L); L=mesh('past',*(yp if nom=='it' else yopiq(v,F,.0028))); mod(L,'SMOOTH',factor=.5,iterations=3)
    elif nom=='qoy': bpy.data.objects.remove(L); L=Y.copy(); L.data=Y.data.copy(); L.name='past'; S.collection.objects.link(L); mod(L,'SMOOTH',factor=.5,iterations=3)
    elif nom not in('tuya','xoroz'): mod(L,'SUBSURF',levels=1)
    n0=sum(len(p.vertices)-2 for p in L.data.polygons); mod(L,'DECIMATE',ratio=min(1,LOD[0]/n0),use_collapse_triangulate=True)
    while L.data.uv_layers: L.data.uv_layers.remove(L.data.uv_layers[0])
    L.data.materials.clear(); L.data.uv_layers.new(name='yangi'); akt(L); bpy.ops.object.mode_set(mode='EDIT'); bpy.ops.mesh.select_all(action='SELECT'); bpy.ops.mesh.normals_make_consistent(inside=False) if nom in('it',) else None; bpy.ops.uv.smart_project(angle_limit=1.22,island_margin=.006,area_weight=.3); bpy.ops.uv.pack_islands(margin=.006); bpy.ops.object.mode_set(mode='OBJECT'); L.data.polygons.foreach_set('use_smooth',[True]*len(L.data.polygons))
    # material: asl rasm x yung, bo'rtma
    def img(pil,n,cs): pil.convert('RGB').save(f'{PI}h_{nom}_{n}.png'); i=bpy.data.images.load(f'{PI}h_{nom}_{n}.png'); i.colorspace_settings.name=cs; return i
    m=bpy.data.materials.new('yu'); m.use_nodes=True; t=m.node_tree; t.nodes.clear(); nd=t.nodes.new; ln=t.links.new; ou=nd('ShaderNodeOutputMaterial'); bs=nd('ShaderNodeBsdfDiffuse'); em=nd('ShaderNodeEmission'); u=nd('ShaderNodeUVMap'); u.uv_map='asl'; ti=nd('ShaderNodeTexImage'); ti.image=img(mat.baseColorTexture,'r','sRGB'); ln(u.outputs[0],ti.inputs[0])
    def mth(op,a,b,c=None):
        q=nd('ShaderNodeMath'); q.operation=op
        for i,e in enumerate((a,b,c)):
            if e is None: continue
            if isinstance(e,(int,float)): q.inputs[i].default_value=e
            else: ln(e,q.inputs[i])
        return q.outputs[0]
    def shv(a,s,det,tur='NOISE'):
        at=nd('ShaderNodeAttribute'); at.attribute_name=a; q=nd('ShaderNodeTexNoise' if tur=='NOISE' else 'ShaderNodeTexVoronoi'); q.inputs['Scale'].default_value=s; ln(at.outputs['Vector'],q.inputs['Vector'])
        if tur=='NOISE': q.inputs['Detail'].default_value=det; q.inputs['Distortion'].default_value=.6
        return q.outputs[0]
    sf_r=lambda n:(lambda a:(setattr(a,'attribute_name',n),a.outputs['Color'])[1])(nd('ShaderNodeAttribute'))
    sf=lambda n:(lambda a:(setattr(a,'attribute_name',n),a.outputs['Fac'])[1])(nd('ShaderNodeAttribute')); oyq=sf('oy'); kam=sf('kam')
    ara=lambda a,b,k:mth('ADD',mth('MULTIPLY',a,mth('SUBTRACT',1.,k)),mth('MULTIPLY',b,k))
    yu=ara(shv('fa',1.,4),shv('fb',1.,4),oyq); yi=ara(shv('fa',.28,2),shv('fb',.28,2),oyq)
    if nom=='qoy': yu=mth('ADD',mth('MULTIPLY',yu,.45),mth('SUBTRACT',.6,mth('MULTIPLY',shv('fa',.8,0,'VOR'),.55)))
    bal=mth('ADD',mth('MULTIPLY',yu,.75),mth('MULTIPLY',yi,.45)); mas=mth('MULTIPLY',kam,CH); bu=nd('ShaderNodeBump'); bu.inputs['Strength'].default_value=1; ln(mas,bu.inputs['Distance']); ln(bal,bu.inputs['Height'])
    if mat.normalTexture and nom!='qoy': nm=nd('ShaderNodeNormalMap'); nm.uv_map='asl'; nm.inputs[0].default_value=.8; tn=nd('ShaderNodeTexImage'); tn.image=img(mat.normalTexture,'n','Non-Color'); ln(u.outputs[0],tn.inputs[0]); ln(tn.outputs[0],nm.inputs['Color']); ln(nm.outputs[0],bu.inputs['Normal'])
    ln(bu.outputs[0],bs.inputs['Normal']); kr=mth('ADD',1.,mth('MULTIPLY',mth('SUBTRACT',bal,.60),mth('MULTIPLY',kam,RK*6))); vm=nd('ShaderNodeVectorMath'); vm.operation='SCALE'; ln(ti.outputs[0] if nom!='it' else sf_r('tus'),vm.inputs[0]); ln(mth('MAXIMUM',kr,.25),vm.inputs['Scale']); ln(vm.outputs[0],em.inputs[0]); Y.data.materials.clear(); Y.data.materials.append(m)
    lm=bpy.data.materials.new('pa'); lm.use_nodes=True; L.data.materials.append(lm); tx=lm.node_tree.nodes.new('ShaderNodeTexImage'); lm.node_tree.nodes.active=tx
    S.render.engine='CYCLES'; S.cycles.device='CPU'; S.render.bake.use_selected_to_active=True; S.render.bake.cage_extrusion=boy*(.018 if nom!='it' else .03); S.render.bake.max_ray_distance=boy*.06; S.render.bake.margin=10; S.world=bpy.data.worlds.new('w')
    R={}
    for k,tp,n in(('rang','EMIT',6),('nor','NORMAL',16),('ao','AO',32)):
        im=bpy.data.images.new(k,RES,RES,float_buffer=True,alpha=False); im.colorspace_settings.name='Non-Color'; tx.image=im; S.cycles.samples=n; ln((em if k=='rang' else bs).outputs[0],ou.inputs[0]); akt(Y,L)
        if k=='ao': Y.hide_render=True; S.render.bake.use_selected_to_active=False; akt(L)
        bpy.ops.object.bake(type=tp); q=np.zeros(RES*RES*4,'f4'); im.pixels.foreach_get(q); R[k]=q.reshape(RES,RES,4)[::-1,:,:3].copy()
    # chiqarish: burchaklar -> UV chokida bo'lingan nuqtalar
    me=L.data; me.calc_loop_triangles(); tr=np.zeros(len(me.loop_triangles)*3,'i4'); me.loop_triangles.foreach_get('loops',tr); lv=np.zeros(len(me.loops),'i4'); me.loops.foreach_get('vertex_index',lv); lu=np.zeros(len(me.loops)*2,'f4'); me.uv_layers[0].data.foreach_get('uv',lu); lu=lu.reshape(-1,2); ln_=np.zeros(len(me.loops)*3,'f4'); me.corner_normals.foreach_get('vector',ln_); ln_=oy(ln_.reshape(-1,3)); P=olchov(L); kl=np.c_[lv,np.round(lu*65536)].astype('i8'); _,i,inv=np.unique(kl,axis=0,return_index=True,return_inverse=True); inv=inv.ravel(); Pv=P[lv[i]]; p,w=vazn(nom,Pv,h); np.savez(f'{PI}h_{nom}.npz',P=Pv,N=ln_[i],U=lu[i]*[1,-1]+[0,1],F=inv[tr].reshape(-1,3),p=p,w=w,**R); print('##',nom,'uch',len(tr)//3,'nuqta',len(i),'yuqori',len(Y.data.polygons),{k:np.round(a.mean((0,1)),2).tolist() for k,a in R.items()})
def yig():
    from PIL import Image; import meshoptimizer as mo
    srgb=lambda c:np.where(c<=.0031308,c*12.92,1.055*np.clip(c,1e-6,None)**(1/2.4)-.055)
    A=np.full((AT,AT,3),.3); Nm=np.zeros((AT,AT,3)); Nm[:]=(.5,.5,1); O=np.zeros((AT,AT,3)); O[:]=(0,.85,0)
    import subprocess; eski=Image.open(io.BytesIO(subprocess.run(['git','-C',TQ,'show','HEAD:rasm/jangchi.png'],capture_output=True).stdout)).convert('RGB'); x,y,n=TOLA; A[y:y+n,x:x+n]=np.asarray(eski.crop((2560,1024,3072,1536)).resize((n,n),Image.LANCZOS))/255
    for nom,(boy,_,LOD,(x,y,n),_) in H.items():
        D=np.load(f'{PI}h_{nom}.npz'); ao=np.clip(D['ao'][...,:1],0,1); A[y:y+n,x:x+n]=srgb(np.clip(D['rang']*(.45+.55*ao),0,1)); Nm[y:y+n,x:x+n]=D['nor']; O[y:y+n,x:x+n,1]=.86 if nom not in('tovuq','xoroz') else .68
        P,N,F=D['P'],D['N'],D['F'].astype('u4'); U=(np.array([x,y])+np.clip(D['U'],0,1)*n)/AT; C=D['w']; T=np.c_[D['p'],np.zeros(len(P))]; V=P.astype('f4').copy(); a=np.c_[N*.5,U*4].astype('f4'); s=[]
        for u,nch in enumerate(LOD):
            G=F
            if u:
                o=np.zeros(F.size,'u4'); e=ctypes.c_float(); q=lambda a:np.ascontiguousarray(a).ctypes.data_as(ctypes.c_void_p); n_=ctypes.c_size_t; F_=np.ascontiguousarray(F,'u4').ravel(); aw=np.ones(5,'f4')*.3; MO=ctypes.CDLL(__import__('glob').glob(os.path.dirname(mo.__file__)+'/_mesh*.so')[0]); MO.meshopt_simplifyWithAttributes.restype=MO.meshopt_simplifySloppy.restype=ctypes.c_size_t
                k=MO.meshopt_simplifyWithAttributes(q(o),q(F_),n_(F.size),q(V),n_(len(V)),n_(12),q(a),n_(20),q(aw),n_(5),None,n_(nch*3),ctypes.c_float(1.),ctypes.c_uint(0),ctypes.byref(e))
                if k>nch*3*1.15: k=MO.meshopt_simplifySloppy(q(o),q(F_),n_(F.size),q(V),n_(len(V)),n_(12),n_(nch*3),ctypes.c_float(1.),ctypes.byref(e))
                G=o[:k].reshape(-1,3)
            i,j=np.unique(G,return_inverse=True); glb.yoz(TQ+f"model/{nom}{['','_orta','_uzoq','_olis'][u]}.glb",dict(POSITION=P[i],NORMAL=nz(N[i]),COLOR_0=C[i],TEXCOORD_0=U[i],TEXCOORD_1=T[i]),j.reshape(-1,3)); s.append((len(G),len(i)))
        print(nom,s)
    for a,f in((A,'jangchi'),(Nm,'jangchi_n'),(O,'jangchi_o')): Image.fromarray((np.clip(a,0,1)*255+.5).astype('u1')).save(TQ+f'rasm/{f}.png')
if sys.argv[1]=='pish': [pish(k) for k in sys.argv[2:]]
else: yig()
