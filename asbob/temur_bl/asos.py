import os; ISH=os.environ.get("ISH","ish/") # vaqtinchalik ish papkasi
# MakeHuman asosi: shakl, teri, ko'z, skelet. Birlik: metr, Blender o'qlari (z tepa, oldi -y)
import bpy,bmesh,json,gzip,os,re,numpy as np,math
S=ISH+'bl/'; D=S+'src/mpfb2/src/mpfb/data/'; A=S+'src/teri/f/makehuman/data/'
B3=lambda p:np.stack([p[...,0],-p[...,2],p[...,1]],-1)*.1
def obj_oqi(f):
    V,U,G,g=[],[],{},'body'
    for l in open(f):
        q=l.split()
        if not q: continue
        if q[0]=='v': V.append([float(x) for x in q[1:4]])
        elif q[0]=='vt': U.append([float(x) for x in q[1:3]])
        elif q[0]=='g': g=q[1]
        elif q[0]=='f': G.setdefault(g,[]).append([(int(x.split('/')[0])-1,int(x.split('/')[1])-1 if '/' in x and x.split('/')[1] else 0) for x in q[1:]])
    return np.array(V),np.array(U),G
V0,U0,G0=obj_oqi(D+'3dobjs/base.obj')
def nishon(V,nom,w):
    for l in gzip.open(D+'targets/'+nom+'.target.gz','rt'):
        q=l.split()
        if len(q)==4 and q[0][0]!='#': V[int(q[0])]+=w*np.array([float(x) for x in q[1:]])
SHAKL={'macrodetails/asian-male-young':.30,'macrodetails/asian-male-old':.48,'macrodetails/caucasian-male-old':.22,
 'macrodetails/universal-male-young-maxmuscle-averageweight':.33,'macrodetails/universal-male-young-averagemuscle-averageweight':.17,'macrodetails/universal-male-old-maxmuscle-averageweight':.30,'macrodetails/universal-male-old-averagemuscle-averageweight':.2,
 'head/head-rectangular':.35,'head/head-scale-vert-incr':.15,'head/head-age-incr':.5,'head/head-fat-decr':.45,
 'cheek/?-cheek-bones-incr':1.25,'cheek/?-cheek-volume-decr':.9,'cheek/?-cheek-inner-decr':.45,'cheek/?-cheek-trans-up':.2,
 'forehead/forehead-trans-backward':.1,'eyebrows/eyebrows-trans-forward':.75,'eyebrows/eyebrows-trans-down':.35,'eyebrows/eyebrows-angle-up':.35,
 'eyes/?-eye-height2-decr':.40,'eyes/?-eye-height1-decr':.15,'eyes/?-eye-corner2-up':.15,'eyes/?-eye-epicanthus-in':.45,'eyes/?-eye-bag-incr':1.3,'eyes/?-eye-scale-decr':.10,'eyes/?-eye-eyefold-down':.7,
 'nose/nose-hump-incr':.35,'nose/nose-scale-vert-incr':.25,'nose/nose-width2-incr':.45,'nose/nose-width3-incr':.45,'nose/nose-point-width-incr':.6,'nose/nose-volume-incr':.25,'nose/nose-point-down':.2,'nose/nose-flaring-incr':.4,'nose/nose-scale-depth-incr':.25,
 'mouth/mouth-angles-down':.45,'mouth/mouth-laugh-lines-in':1.1,'mouth/mouth-lowerlip-volume-incr':.35,'mouth/mouth-upperlip-volume-decr':.45,'mouth/mouth-scale-horiz-incr':.45,'mouth/mouth-trans-down':.1,
 'chin/chin-width-incr':.25,'chin/chin-prominent-incr':.25,'chin/chin-height-incr':.1,
 'expression/units/asian/eyebrows-left-down':.55,'expression/units/asian/eyebrows-right-down':.55,'expression/units/asian/eyebrows-left-extern-up':.45,'expression/units/asian/eyebrows-right-extern-up':.45}
SHAKL0={'macrodetails/asian-male-young':.22,'macrodetails/asian-male-old':.30,'macrodetails/caucasian-male-young':.18,'macrodetails/caucasian-male-old':.30,
 'macrodetails/universal-male-young-maxmuscle-averageweight':.33,'macrodetails/universal-male-young-averagemuscle-averageweight':.22,'macrodetails/universal-male-old-maxmuscle-averageweight':.25,'macrodetails/universal-male-old-averagemuscle-averageweight':.2,
 'head/head-rectangular':.25,'head/head-square':.15,'head/head-scale-vert-incr':.12,'head/head-age-incr':.45,
 'cheek/?-cheek-bones-incr':.75,'cheek/?-cheek-volume-decr':.7,'cheek/?-cheek-inner-decr':.25,
 'forehead/forehead-trans-backward':.15,'eyebrows/eyebrows-trans-forward':.55,'eyebrows/eyebrows-trans-down':.35,'eyebrows/eyebrows-angle-down':.35,
 'eyes/?-eye-height2-decr':.28,'eyes/?-eye-corner2-up':.35,'eyes/?-eye-epicanthus-in':.25,'eyes/?-eye-bag-incr':.8,'eyes/?-eye-scale-decr':.12,'eyes/?-eye-eyefold-down':.5,
 'nose/nose-hump-incr':.6,'nose/nose-scale-vert-incr':.25,'nose/nose-width1-decr':.1,'nose/nose-point-down':.25,'nose/nose-flaring-incr':.25,'nose/nose-scale-depth-incr':.25,
 'mouth/mouth-angles-down':.35,'mouth/mouth-laugh-lines-in':.8,'mouth/mouth-upperlip-volume-decr':.35,'mouth/mouth-lowerlip-volume-decr':.1,'mouth/mouth-scale-horiz-incr':.15,
 'chin/chin-width-incr':.3,'chin/chin-prominent-incr':.25,'chin/chin-height-incr':.2}
def _yig(d):
    V=V0.copy()
    for k,w in d.items():
        for q in (['l','r'] if '?' in k else ['']): nishon(V,k.replace('?',q),w)
    return V
VR=_yig(SHAKL0) # zirh, soqol niqobi shu shaklda o'lchangan: gavda shuniki, faqat bosh yangi
KOZ=sorted({v for k in('joint-l-eye','joint-r-eye') for f in G0[k] for v,_ in f})
def shakl():
    N=_yig(SHAKL); N+=VR[KOZ].mean(0)-N[KOZ].mean(0); t=np.clip((VR[:,1]-5.75)/.75,0,1); w=(t*t*(3-2*t))[:,None]; w[13380:]=np.where(VR[13380:,1:2]>6.3,1,w[13380:]); return haykal(VR*(1-w)+N*w)
def haykal(V): return V
def mhclo(V,f):
    """kiyim nuqtalarini tanaga joylaydi"""
    sc={}; R=[]; on=False
    for l in open(f):
        q=l.split()
        if not q or q[0]=='#': continue
        if q[0] in('x_scale','y_scale','z_scale'): a=int(q[1]);b=int(q[2]); i='xyz'.index(q[0][0]); sc[i]=abs(V[a,i]-V[b,i])/float(q[3])
        elif q[0]=='verts': on=True
        elif on:
            try: R.append([float(x) for x in q])
            except ValueError: break
    P=[]
    for r in R:
        if len(r)==1: P.append(V[int(r[0])])
        else: P.append(sum(V[int(r[i])]*r[3+i] for i in range(3))+np.array([r[6+i]*sc.get(i,1) for i in range(3)]))
    return np.array(P)
def setka(nom,P,F,U=None,mat=None,sil=True):
    me=bpy.data.meshes.new(nom); me.from_pydata([tuple(p) for p in P],[],[[v for v,_ in f] if U is not None else f for f in F])
    if U is not None: me.uv_layers.new().data.foreach_set('uv',np.array([U[t] for f in F for _,t in f]).ravel())
    o=bpy.data.objects.new(nom,me); bpy.context.scene.collection.objects.link(o)
    if mat: me.materials.append(mat)
    me.polygons.foreach_set('use_smooth',[sil]*len(me.polygons)); return o
def rasm(f,rang=True):
    i=bpy.data.images.load(f,check_existing=True)
    if not rang: i.colorspace_settings.name='Non-Color'
    return i
class M:
    """material tugunlari uchun qisqa yozuv"""
    def __init__(s,nom):
        s.m=bpy.data.materials.new(nom); s.m.use_nodes=True; s.t=s.m.node_tree; s.p=next(n for n in s.t.nodes if n.type=='BSDF_PRINCIPLED'); s.o=next(n for n in s.t.nodes if n.type=='OUTPUT_MATERIAL')
    def n(s,tur,inp={},**k):
        x=s.t.nodes.new('ShaderNode'+tur)
        for a,b in k.items(): setattr(x,a,b)
        for a,b in inp.items(): s.u(x.inputs[a],b)
        return x
    def u(s,i,b):
        if isinstance(b,bpy.types.NodeSocket): s.t.links.new(b,i)
        elif isinstance(b,bpy.types.Node): s.t.links.new(b.outputs[0],i)
        else: i.default_value=b
    def q(s,**k):
        for a,b in k.items(): s.u(s.p.inputs[a.replace('_',' ')],b)
    def ramp(s,f,*c):
        r=s.n('ValToRGB',{0:f}); e=r.color_ramp.elements
        while len(e)<len(c): e.new(.5)
        for x,(p,q) in zip(e,c): x.position=p; x.color=q if len(q)==4 else (*q,1)
        return r
    def mix(s,f,a,b,t='MIX'):
        x=s.n('MixRGB',{0:f,1:a,2:b}); x.blend_type=t; return x
    def math(s,op,a,b=0): return s.n('Math',{0:a,1:b},operation=op)
    def bump(s,h,k,d=.001,n=None):
        x=s.n('Bump',{'Height':h,'Strength':k,'Distance':d})
        if n: s.u(x.inputs['Normal'],n)
        return x
def teri_mat():
    m=M('teri'); T=A+'skins/textures/'; a=m.n('TexImage',image=rasm(T+'old_lightskinned_male_diffuse2.png')); b=m.n('TexImage',image=rasm(T+'middleage_lightskinned_male_diffuse2.png'))
    c=m.mix(.12,a.outputs[0],b.outputs[0]); k=m.n('TexCoord'); z=m.n('TexNoise',{'Vector':k.outputs['Object'],'Scale':38.,'Detail':5.})
    c=m.mix(.75,c,(.60,.565,.52,1),'MULTIPLY'); c=m.mix(m.ramp(z.outputs[0],(.45,(0,0,0)),(.75,(.28,)*3)),c,(.36,.12,.07,1)); z2=m.n('TexNoise',{'Vector':k.outputs['Object'],'Scale':420.,'Detail':3.}); c=m.mix(m.ramp(z2.outputs[0],(.58,(0,0,0)),(.72,(.22,)*3)),c,(.22,.10,.06,1))
    vo=m.n('TexVoronoi',{'Vector':k.outputs['Object'],'Scale':950.}); mn=m.n('TexNoise',{'Vector':k.outputs['Object'],'Scale':260.,'Detail':6.}); g=m.n('RGBToBW',{0:m.mix(.0,a.outputs[0],b.outputs[0])})
    h=m.math('ADD',m.math('MULTIPLY',vo.outputs[0],.55),m.math('MULTIPLY',mn.outputs[0],.9)); h=m.math('ADD',h,m.math('MULTIPLY',g,8.))
    m.q(Base_Color=c,Roughness=m.ramp(mn.outputs[0],(.3,(.36,)*3),(.7,(.56,)*3)),Normal=m.bump(h,.55,.0009),Subsurface_Weight=.16,Subsurface_Scale=.012,Specular_IOR_Level=.42); m.p.inputs['Subsurface Radius'].default_value=(1,.36,.18)
    return m.m
def koz_mat():
    m=M('koz'); t=m.n('TexImage',image=rasm(A+'eyes/materials/brown_eye.png')); m.q(Base_Color=m.mix(1.,t.outputs[0],(.95,.90,.85,1),'MULTIPLY'),Roughness=.06,Coat_Weight=1.,Coat_Roughness=.02,Alpha=t.outputs[1]); return m.m
def kiprik_mat():
    m=M('kiprik'); t=m.n('TexImage',image=rasm(A+'eyelashes/eyelashes01/eyelashes01.png')); m.q(Base_Color=(.01,.008,.006,1),Alpha=t.outputs[1],Roughness=.6); return m.m
def odam():
    V=shakl(); P=B3(V); F=[f for f in G0['body']]; o=setka('tana',P[:13380],F,U0,teri_mat()); r={'tana':o}
    for nom,pap,mt in(('koz','eyes/high-poly/high-poly',koz_mat()),('kiprik','eyelashes/eyelashes01/eyelashes01',kiprik_mat())):
        _,u,g=obj_oqi(A+pap+'.obj'); p=B3(mhclo(V,A+pap+'.mhclo')); r[nom]=setka(nom,p,sum(g.values(),[]),u,mt)
    return V,P,r
def _chiziq(x,z,nuq,en):
    """siniq chiziqgacha masofadan silliq iz; nuq [(x,z,kuch),..]"""
    R=np.zeros(len(x))
    for (x0,z0,k0),(x1,z1,k1) in zip(nuq[:-1],nuq[1:]):
        dx,dz=x1-x0,z1-z0; t=np.clip(((x-x0)*dx+(z-z0)*dz)/(dx*dx+dz*dz),0,1); d=np.hypot(x-x0-t*dx,z-z0-t*dz); R=np.maximum(R,(k0+(k1-k0)*t)*np.exp(-(d/en)**2))
    return R
def _dog(x,z,x0,z0,rx,rz,b=0.):
    c,s_=np.cos(b),np.sin(b); u=(x-x0)*c+(z-z0)*s_; v=-(x-x0)*s_+(z-z0)*c; return np.exp(-(u/rx)**2-(v/rz)**2)
def ajin_d(Q):
    """Q - o'lchov shaklidagi nuqta (m). Normal bo'ylab siljish, mm: Gerasimov tiklagan qiyofadagi suyak va burmalar"""
    x=np.abs(Q[:,0]); z=Q[:,2]; old=np.clip((-Q[:,1]-.055)/.03,0,1); a=Q[:,0]; C=_chiziq; G=_dog
    d=3.6*G(x,z,.055,.722,.016,.009,.35)-3.4*C(x,z,[(.064,.700,.5),(.052,.692,1),(.042,.676,.8)],.0085) # yonoq suyagi va uning osti
    d+=-2.0*C(x,z,[(.0155,.703,.6),(.0215,.692,1),(.029,.678,1),(.0345,.664,.5)],.0026)+1.5*C(x,z,[(.022,.702,.7),(.030,.690,1),(.038,.675,.8)],.005) # burun-lab burmasi
    d+=-1.9*C(a,z,[(.0062,.751,.5),(.0066,.762,1),(.0090,.775,.3)],.0018)-1.5*C(a,z,[(-.0050,.752,.5),(-.0060,.762,1),(-.0074,.773,.3)],.0018)+1.1*G(x,z,.0,.760,.0042,.008) # qosh orasi
    d+=2.4*C(x,z,[(.011,.7535,1),(.030,.7615,1),(.050,.7665,.7)],.0050)-1.0*C(x,z,[(.014,.7485,1),(.030,.7545,1),(.050,.7555,1),(.058,.749,.5)],.0022) # qosh suyagi, qovoq
    d+=-1.1*C(x,z,[(.013,.738,.6),(.022,.7305,1),(.036,.7285,1),(.046,.733,.5)],.0015)-.7*C(x,z,[(.016,.731,.4),(.026,.7235,1),(.040,.7225,.7),(.048,.727,.2)],.0014)+.9*C(x,z,[(.018,.7345,1),(.032,.7325,1),(.042,.735,.6)],.0026) # ko'z osti xaltasi
    for z1 in(.750,.7435,.737): d+=-.45*C(x,z,[(.0505,.7435,1),(.0625,z1,.3)],.0010)
    for z1,k in((.784,.9),(.794,.8),(.805,.6)): d+=-.75*k*C(x,z+.0016*np.sin(a*95+z1*300),[(.0,z1,1),(.040,z1+.003,.6),(.055,z1+.002,.0)],.0015)
    d+=-1.1*C(x,z,[(.0265,.6655,1),(.031,.657,.8),(.032,.648,.2)],.0026)-1.2*C(x,z,[(.0,.6535,1),(.014,.654,.5)],.0035) # lab burchagi, iyak usti
    return d*old
def haykal_ob(o,daraja=2):
    """zich to'r + haykal"""
    me=o.data; at=me.attributes.new('ref','FLOAT_VECTOR','POINT'); at.data.foreach_set('vector',B3(VR)[:len(me.vertices)].astype('f4').ravel()); m=o.modifiers.new('s','SUBSURF'); m.levels=m.render_levels=daraja
    dg=bpy.context.evaluated_depsgraph_get(); n=bpy.data.meshes.new_from_object(o.evaluated_get(dg),preserve_all_data_layers=True,depsgraph=dg); o.modifiers.clear(); o.data=n; k=len(n.vertices); f=lambda b,a,q:(b.foreach_get(a,q),q.reshape(-1,3))[1]
    p=f(n.vertices,'co',np.zeros(k*3,'f4')); Q=f(n.attributes['ref'].data,'vector',np.zeros(k*3,'f4')); N=f(n.vertex_normals,'vector',np.zeros(k*3,'f4')); h=Q[:,2]>.60; d=np.zeros(k); d[h]=ajin_d(Q[h].astype(float)); n.vertices.foreach_set('co',(p+N*(d*.001)[:,None]).astype('f4').ravel()); n.update(); n.polygons.foreach_set('use_smooth',[True]*len(n.polygons)); return o
def yorug(hdri,kuch=1.,bur=0.,fon=None):
    w=bpy.context.scene.world or bpy.data.worlds.new('w'); bpy.context.scene.world=w; w.use_nodes=True; t=w.node_tree; t.nodes.clear(); e=t.nodes.new('ShaderNodeTexEnvironment'); e.image=bpy.data.images.load(hdri); c=t.nodes.new('ShaderNodeTexCoord'); mp=t.nodes.new('ShaderNodeMapping'); mp.inputs['Rotation'].default_value[2]=math.radians(bur)
    b=t.nodes.new('ShaderNodeBackground'); b.inputs[1].default_value=kuch; o=t.nodes.new('ShaderNodeOutputWorld'); l=t.links; l.new(c.outputs['Generated'],mp.inputs[0]); l.new(mp.outputs[0],e.inputs[0]); l.new(e.outputs[0],b.inputs[0]); l.new(b.outputs[0],o.inputs[0])
def chiroq(joy,nish,quvvat,olcham,rang=(1,1,1)):
    from mathutils import Vector
    l=bpy.data.lights.new('l','AREA'); l.energy=quvvat; l.size=olcham; l.color=rang; o=bpy.data.objects.new('l',l); o.location=joy; o.rotation_euler=(Vector(nish)-Vector(joy)).to_track_quat('-Z','Y').to_euler(); bpy.context.scene.collection.objects.link(o); return o
def kamera(joy,nish,mm,f=0):
    from mathutils import Vector
    c=bpy.data.cameras.new('k'); c.lens=mm; o=bpy.data.objects.new('k',c); o.location=joy; o.rotation_euler=(Vector(nish)-Vector(joy)).to_track_quat('-Z','Y').to_euler(); bpy.context.scene.collection.objects.link(o); bpy.context.scene.camera=o
    if f: c.dof.use_dof=True; c.dof.aperture_fstop=f; c.dof.focus_distance=(Vector(nish)-Vector(joy)).length
    return o
def chiz(f,w,h,sp):
    s=bpy.context.scene; s.render.engine='CYCLES'; s.cycles.device='CPU'; s.cycles.samples=sp; s.cycles.use_adaptive_sampling=True; s.cycles.adaptive_threshold=.02; s.cycles.use_denoising=True; s.cycles.denoiser='OPENIMAGEDENOISE'; s.cycles.max_bounces=6; s.cycles.transparent_max_bounces=12
    s.render.resolution_x=w; s.render.resolution_y=h; s.render.resolution_percentage=100; s.render.image_settings.file_format='JPEG' if f.endswith('jpg') else 'PNG'; s.render.image_settings.quality=93; s.render.filepath=f; s.view_settings.view_transform='AgX'; s.render.threads_mode='AUTO'
    try: s.view_settings.look='AgX - Medium High Contrast'
    except Exception as e: print(e)
    bpy.ops.render.render(write_still=True)
