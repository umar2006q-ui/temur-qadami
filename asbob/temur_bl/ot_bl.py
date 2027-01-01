"""O't va qush Blenderda: uzoq tuplarning surati (rasm/ot.png) haqiqiy barg, boshoq va chalovdan chiziladi; yaqin tup (model/ot*.glb) va qarg'a (model/qush.glb).
ot_bl.py rasm | model | qush"""
import os; ISH=os.environ.get("ISH","ish/") # vaqtinchalik ish papkasi
import sys,os,math,numpy as np; sys.path.insert(0,os.path.dirname(os.path.abspath(__file__))); import glb
SP=ISH+''; TQ=os.environ.get('TQ',SP+'tq/'); nz=lambda v:v/(np.linalg.norm(v,axis=-1,keepdims=True)+1e-12)
def rasm():
    import bpy; r=np.random.default_rng(11); P=[];F=[];C=[]; n=0
    def qosh(p,f,c):
        nonlocal n
        P.append(p); F.extend([tuple(i+n for i in q) for q in f]); C.append(np.broadcast_to(c,(len(p),3))); n+=len(p)
    def barg(x0,z0,h,ol,en,c,k=9,novsimon=True): # o'q: y yuqori, x yon, z chuqurlik; ol - uchining yon siljishi
        t=np.linspace(0,1,k); ox=ol; oz=r.normal(0,.10); x=np.c_[x0+ox*t**2.2,h*(t-.13*abs(ox)/max(h,.1)*t**3),z0+oz*t**2]; T=nz(np.gradient(x,axis=0)); a=r.uniform(-1.1,1.1); s=nz(np.cross(T,[np.sin(a)*.8,0,np.cos(a)])); w=(en/2*np.minimum(1,(1-t)*2.6)**.8*(.75+.25*np.sin(np.pi*t)))[:,None]; f=nz(np.cross(s,T)); p=np.concatenate([x-s*w+f*w*.45,x,x+s*w+f*w*.45]); g=np.r_[np.full(k,.86),np.full(k,1.18),np.full(k,.98)][:,None]*(.62+.5*np.tile(t,3))[:,None]; qosh(p,[(j*k+i,j*k+i+1,(j+1)*k+i+1,(j+1)*k+i) for j in(0,1) for i in range(k-1)],np.array(c)*g*r.uniform(.8,1.2)); return x
    def don(o,d,L,en,c): d=nz(d); s=nz(np.cross(d,[0,0,1.])); u=np.cross(s,d); qosh(np.array([o,o+d*L*.45+s*en/2,o+d*L*.45-s*en/2,o+d*L*.45+u*en/2,o+d*L]),[(0,1,3),(0,3,2),(1,4,3),(3,4,2),(0,2,1),(1,2,4)],np.array(c)*r.uniform(.8,1.25))
    YA=[(.080,.135,.030),(.105,.150,.038),(.065,.115,.034),(.14,.165,.055)]; QU=[(.30,.24,.11),(.36,.29,.14),(.24,.18,.08),(.22,.21,.09)]
    for k in range(4):
        pal=QU if k==3 else YA; m=7 if k!=3 else 6
        for i in range(m): # bir necha to'da, har biridan yelpig'ich bo'lib
            cx=k+.5+(i-(m-1)/2)*.128+r.normal(0,.02); q=r.uniform(.75,1.05)
            for j in range(26 if k!=3 else 20):
                h=r.uniform(.34,.80)*q; ol=r.normal(0,.13); x0=cx+r.normal(0,.022); x1=np.clip(x0+ol,k+.02,k+.98); barg(x0,r.normal(0,.1),h,x1-x0,r.uniform(.009,.017)*(1 if k!=3 else .8),pal[r.integers(4)])
            for j in range((1,2,2,2)[k]+(r.random()<.5)): # poya va gulto'plam
                h=r.uniform(.78,.965); x0=cx+r.normal(0,.02); x1=np.clip(x0+r.normal(0,.09),k+.04,k+.96); ps=(.20,.20,.07) if k!=3 else (.36,.28,.13); X=barg(x0,0,h,x1-x0,.005,ps); u=X[-1]; d=nz(X[-1]-X[-2])
                if k in(0,2): # chalov va ajriqbosh: yumshoq uzun boshoq
                    for g in range(34): t=g/33; o=X[-3]+(u-X[-3])*t; a=(-1)**g*r.uniform(.2,.6); don(o,[d[0]*np.cos(a)+np.sin(a),d[1],r.normal(0,.3)],.030*(1.1-t*.5),.0075,(.34,.30,.15) if k==0 else (.27,.20,.12))
                elif k==1: # qo'ng'irbosh: yoyiq ro'vak
                    for g in range(13):
                        t=g/13; o=X[-4]+(u-X[-4])*t; a=(-1)**g*r.uniform(.7,1.15); l=.085*(1-t*.7); e=o+np.array([np.sin(a)*l,np.cos(a)*l,0]); don(o,e-o,l,.0025,ps)
                        for z in range(5): don(o+(e-o)*(.35+.16*z),[np.sin(a+.4*(-1)**z),np.cos(a),0],.015,.006,(.28,.24,.12))
                else: # yovvoyi arpa: qiltiqli boshoq
                    for g in range(22): t=g/21; o=X[-2]+(u-X[-2])*t; s=(-1)**g; don(o,[s*.45+d[0],d[1],0],.024,.009,(.42,.32,.14)); don(o,[s*.28+d[0],d[1],r.normal(0,.1)],.075,.0016,(.45,.36,.18))
    P,C=np.concatenate(P),np.concatenate(C); bpy.ops.wm.read_factory_settings(use_empty=True); s=bpy.context.scene; me=bpy.data.meshes.new('ot'); me.from_pydata(P.tolist(),[],F); a=me.color_attributes.new('rang','FLOAT_COLOR','POINT'); a.data.foreach_set('color',np.c_[C,np.ones(len(C))].astype('f4').ravel()); o=bpy.data.objects.new('ot',me); s.collection.objects.link(o)
    m=bpy.data.materials.new('b'); m.use_nodes=True; t=m.node_tree; t.nodes.clear(); nd=t.nodes.new; a=nd('ShaderNodeAttribute'); a.attribute_name='rang'; d=nd('ShaderNodeBsdfDiffuse'); tr=nd('ShaderNodeBsdfTranslucent'); mx=nd('ShaderNodeMixShader'); ou=nd('ShaderNodeOutputMaterial'); mx.inputs[0].default_value=.4; L=t.links.new; L(a.outputs[0],d.inputs[0]); L(a.outputs[0],tr.inputs[0]); L(d.outputs[0],mx.inputs[1]); L(tr.outputs[0],mx.inputs[2]); L(mx.outputs[0],ou.inputs[0]); me.materials.append(m)
    w=bpy.data.worlds.new('w'); s.world=w; w.use_nodes=True; w.node_tree.nodes['Background'].inputs[0].default_value=(1,1,1,1); w.node_tree.nodes['Background'].inputs[1].default_value=.9; l=bpy.data.lights.new('q','SUN'); l.energy=1.8; l.angle=.3; lo=bpy.data.objects.new('q',l); lo.rotation_euler=(-.7,.5,0); s.collection.objects.link(lo); c=bpy.data.cameras.new('k'); c.type='ORTHO'; c.ortho_scale=4; co=bpy.data.objects.new('k',c); co.location=(2,.5,5); s.collection.objects.link(co); s.camera=co
    s.render.engine='CYCLES'; s.cycles.samples=32; s.cycles.use_denoising=False; s.render.film_transparent=True; s.render.resolution_x,s.render.resolution_y=2048,512; s.view_settings.view_transform='Standard'; s.render.image_settings.file_format='PNG'; s.render.image_settings.color_mode='RGBA'; s.render.filepath=TQ+'rasm/ot.png'; bpy.ops.render.render(write_still=True); print('## ot.png',len(F))
def model(): # yaqin tup: bir necha ildizdan yoy bo'lib egilgan barglar va boshoqli poyalar; gul qismi eski modeldan
    for f,n3,n1,en in(('ot',13,13,.0086),('ot_uzoq',0,20,.0185)):
        r=np.random.default_rng(5); A,F=glb.oqi(TQ+f'model/{f}.glb'); gul=A['TEXCOORD_0'][:,0]>=1.5; gi=np.flatnonzero(gul); yn=np.full(len(gul),-1); yn[gi]=np.arange(len(gi)); GF=yn[F[gul[F].all(1)]]; W=[];N=[];U=[];C=[];T=[]; il=[np.array([np.cos(a)*q,0,np.sin(a)*q]) for a,q in zip(np.arange(5)*2.4,(.05,.20,.28,.33,.16))]
        for i in range(n3+n1):
            o=il[i%5]+np.r_[r.normal(0,.030),0,r.normal(0,.030)]; b=r.random()*6.283; y=np.array([np.cos(b),0,np.sin(b)]); bosh=False; h=r.uniform(.30,.60) if not bosh else r.uniform(.56,.70); e=h*(r.uniform(.25,.85) if i<n3 else r.uniform(.08,.35)); d=np.cross(y,[0,1,0]); g=r.normal(0,.5); d=nz(d*np.cos(g)+y*np.sin(g)); q=len(W); x=r.random(); c=r.uniform(.45,1.)*np.array([1,1,.92]); m=np.cross(d,[0,1,0])
            for s,z in(((0,.8),(.55,1.),(1.,0)) if i<n3 else ((0,.62),(1.,0))):
                p=o+y*e*s**1.9+np.array([0,h*(s-.30*(e/h)**2*s**3),0])
                for k in((-1,1) if z else (0,)): W.append(p+d*k*en*z); N.append(m); U.append([x,s*(1 if not bosh else .9)]); C.append([*c,0])
            if i<n3: T+=[[q,q+1,q+3],[q,q+3,q+2],[q+2,q+3,q+4]]
            else: T.append([q,q+1,q+2])
            if bosh: # boshoq: uchidagi cho'zinchoq romb
                u=W[q+2]; k=len(W); t=nz(u-o); W+=[u-t*.02-d*.011,u-t*.02+d*.011,u+t*.085]; N+=[m]*3; U+=[[x,.97],[x,.97],[x,1.]]; C+=[[1,.95,.8,0]]*3; T.append([k,k+1,k+2])
        W,N,U,C,T=map(np.array,(W,N,U,C,T)); k=len(W); D=dict(POSITION=np.r_[W,A['POSITION'][gi]],NORMAL=np.r_[N,A['NORMAL'][gi]],COLOR_0=np.r_[C,A['COLOR_0'][gi]],TEXCOORD_0=np.r_[U,A['TEXCOORD_0'][gi]],TEXCOORD_1=np.r_[np.zeros((k,2)),A['TEXCOORD_1'][gi]]); T=np.r_[T,GF+k]; print('##',f,'eski',len(F),'yangi',len(T)); glb.yoz(TQ+f'model/{f}.glb',D,T)
def qush(): # qarg'a: tana, bosh, tumshuq, dum patlari, oyoq; qanoti tekis yoyilgan (shader bukadi). uv.x = qanotda yelkadan uzoqlik
    import bpy
    H=[(-.245,.040,.016,.017),(-.215,.043,.028,.030),(-.185,.040,.030,.031),(-.150,.026,.033,.034),(-.09,.010,.048,.050),(-.01,.0,.053,.056),(.07,.006,.040,.041),(.14,.014,.020,.020)]; K=8; V=[];F=[]
    for z,y,a,b in H:
        for j in range(K): g=2*np.pi*j/K; V.append((a*np.cos(g),y+b*np.sin(g),z))
    for i in range(len(H)-1):
        for j in range(K): F.append((i*K+j,i*K+(j+1)%K,(i+1)*K+(j+1)%K,(i+1)*K+j))
    F+=[tuple(range(K))[::-1],tuple((len(H)-1)*K+j for j in range(K))]; me=bpy.data.meshes.new('t'); bpy.ops.wm.read_factory_settings(use_empty=True); me=bpy.data.meshes.new('t'); me.from_pydata(V,[],F); ob=bpy.data.objects.new('t',me); bpy.context.scene.collection.objects.link(ob); bpy.context.view_layer.objects.active=ob; ob.select_set(True)
    for t,k in(('SUBSURF',dict(levels=1)),('DECIMATE',dict(ratio=.34,use_collapse_triangulate=True))):
        q=ob.modifiers.new('m',t); [setattr(q,*i) for i in k.items()]; bpy.ops.object.modifier_apply(modifier='m')
    me=ob.data; P=np.array([v.co[:] for v in me.vertices]); N=np.array([v.normal[:] for v in me.vertices]); T=[list(p.vertices) for p in me.polygons]; C=np.repeat((.75+.55*np.clip(N[:,1:2],-.6,1)),3,1); U=np.zeros(len(P)); B=[P,N,U,C,T]
    def q_(p,f,u,c,n=None):
        p=np.array(p,float); f=np.array(f); k=len(B[0]); nn=np.tile(nz(np.cross(p[f[0][1]]-p[f[0][0]],p[f[0][2]]-p[f[0][0]])),(len(p),1)) if n is None else np.tile(n,(len(p),1)); B[0]=np.r_[B[0],p]; B[1]=np.r_[B[1],nn]; B[2]=np.r_[B[2],np.full(len(p),0.) if u is None else u]; B[3]=np.r_[B[3],np.broadcast_to(np.array(c,float).reshape(-1,1) if np.ndim(c)==1 and len(c)==len(p) else np.array(c,float),(len(p),3))]; B[4]+=(f+k).tolist()
    bz=-.238; q_([(0,.052,bz),(.011,.036,bz),(-.011,.036,bz),(0,.029,bz),(0,.032,bz-.062)],[(0,1,4),(1,3,4),(3,2,4),(2,0,4)],None,[1.5,1.4,1.35]) # tumshuq
    for i,a in enumerate(np.linspace(-.38,.38,5)): d=np.array([np.sin(a),0,np.cos(a)]); s=np.array([d[2],0,-d[0]])*.019; o=np.array([0,.018+.002*(i%2),.12]); e=o+d*(.185-.10*a*a); q_([o-s*.5,o+s*.5,e+s,e-s],[(0,2,1),(0,3,2)],None,[1.,1.,.72,.72],[0,1,0])
    for s in(1,-1): q_([(.018*s-.004,-.045,.01),(.018*s+.004,-.045,.01),(.018*s+.004,-.115,.0),(.018*s-.004,-.115,.0),(.018*s,-.115,-.035)],[(0,1,2),(0,2,3),(3,2,4)],None,[.9,.85,.8],[0,0,-1.])
    for s in(1,-1): # qanot: ichki qismi yaxlit, uchida alohida qoqish patlari
        X=[(.03,-.10,.085),(.13,-.118,.082),(.235,-.118,.07),(.30,-.10,.055)]; p=[(x*s,.02+.010*np.sin(x*9),z) for x,a,b in X for z in(a,(a+b)/2-.02,b)]; f=[]
        for i in range(3):
            for j in range(2): a=i*3+j; f+=[(a,a+1,a+4),(a,a+4,a+3)]
        c=[g for _ in X for g in(1.15,.95,.68)]; q_(p,f if s>0 else [g[::-1] for g in f],[abs(x[0]) for x in p],c,[0,1,0])
        for i in range(6): t=i/5; o=np.array([.285-.03*t,0,-.095+.135*t]); g=-.18+1.05*t; l=.195-.065*t; d=np.array([np.cos(g),0,np.sin(g)]); w=np.array([-d[2],0,d[0]])*.0135; e=o+d*l; m=o+d*l*.6; pp=[o-w*.8,o+w*.8,m+w,m-w,e]; q_([(a[0]*s,.022+.0015*i,a[2]) for a in pp],[(0,1,2),(0,2,3),(3,2,4)] if s>0 else [(2,1,0),(3,2,0),(4,2,3)],[abs(a[0]) for a in pp],[.95,.8,.72,1.,.8],[0,1,0])
    P,N,U,C,T=B; glb.yoz(TQ+'model/qush.glb',dict(POSITION=P,NORMAL=N,COLOR_0=np.c_[C/2,np.ones(len(C))],TEXCOORD_0=np.c_[U,0*U]),np.array(T)); print('## qush uch',len(T),'nuqta',len(P))
{'rasm':rasm,'model':model,'qush':qush}[sys.argv[1]]()
