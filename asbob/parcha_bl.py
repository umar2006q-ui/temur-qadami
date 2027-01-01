"""Devor parchalanishi (0.54): Blenderda 14x8 m devor Voronoy bo'laklariga kesiladi, tosh urib qulatadi (Bullet), har bo'lakning yo'li malumot/parcha.json ga yoziladi.
O'yinda bitta jism, bitta chizish (shader/parcha.gdshader). Oldi (tosh kelgan tomon) +z, yer y=0. python asbob/parcha_bl.py (bpy, scipy kerak)"""
import bpy,bmesh,sys,json,struct,base64,math,numpy as np
from mathutils import Vector
sys.path.insert(0,'asbob'); rng=np.random.default_rng(11); W,H,D=13.6,7.8,3.2; N=84; K=56
bpy.ops.wm.read_factory_settings(use_empty=True); S=bpy.context.scene; S.frame_start=1; S.frame_end=K+2; S.render.fps=24; bpy.ops.rigidbody.world_add(); w=S.rigidbody_world; w.substeps_per_frame=12; w.solver_iterations=24; w.point_cache.frame_end=K+2; w.collection=bpy.data.collections.new('r')
P=np.c_[rng.uniform(-W/2,W/2,N*6),rng.uniform(-D/2,D/2,N*6),rng.uniform(0,H,N*6)]; d=np.hypot(P[:,0],P[:,2]-4); P=P[np.argsort(d*rng.uniform(.3,1.3,len(P)))[:N]] # urilgan joyda mayda, chetda yirik
L=[]
for i,p in enumerate(P):
    b=bmesh.new(); bmesh.ops.create_cube(b,size=1); bmesh.ops.scale(b,vec=(W,D,H),verts=b.verts); bmesh.ops.translate(b,vec=(0,0,H/2),verts=b.verts)
    for q in P[np.argsort(((P-p)**2).sum(1))[1:40]]:
        r=bmesh.ops.bisect_plane(b,geom=b.verts[:]+b.edges[:]+b.faces[:],plane_co=Vector((p+q)/2),plane_no=Vector(q-p),clear_outer=True,dist=1e-5); e=[x for x in r['geom_cut'] if isinstance(x,bmesh.types.BMEdge)]
        if e: bmesh.ops.contextual_create(b,geom=e)
        if not b.verts: break
    if len(b.verts)<4: b.free(); continue
    bmesh.ops.recalc_face_normals(b,faces=b.faces); c=sum((v.co for v in b.verts),Vector())/len(b.verts); bmesh.ops.translate(b,vec=-c,verts=b.verts); bmesh.ops.scale(b,vec=(.985,.985,.985),verts=b.verts); me=bpy.data.meshes.new('p'); b.to_mesh(me); hajm=b.calc_volume(); b.free()
    o=bpy.data.objects.new(f'p{i}',me); o.location=c; S.collection.objects.link(o); w.collection.objects.link(o); R=o.rigid_body; R.mass=max(.05,hajm)*1800; R.collision_shape='CONVEX_HULL'; R.friction=.75; R.restitution=.05; R.use_margin=True; R.collision_margin=0; R.linear_damping=.12; L.append((o,c.copy()))
def passiv(o): w.collection.objects.link(o); o.rigid_body.type='PASSIVE'; o.rigid_body.friction=.9
bpy.ops.mesh.primitive_cube_add(size=1,location=(0,0,-5)); bpy.context.object.scale=(90,90,10); bpy.ops.object.transform_apply(scale=True,location=False); passiv(bpy.context.object); bpy.context.object.rigid_body.collision_shape='BOX'
bpy.ops.mesh.primitive_uv_sphere_add(radius=1.2,location=(0,-6,4.2)); t=bpy.context.object; passiv(t); t.rigid_body.kinematic=True # manjaniq toshi: -y dan keladi, devorni yorib o'tadi
for k,y,z in((1,-3.,4.8),(10,.9,4.2),(22,-7,1.6)): t.location=(.3,y,z); t.keyframe_insert('location',frame=k)
for q in(t.animation_data.action.layers[0].strips[0].channelbags[0].fcurves if hasattr(t.animation_data.action,'layers') else t.animation_data.action.fcurves):
    for z in q.keyframe_points: z.interpolation='LINEAR'
dg=bpy.context.evaluated_depsgraph_get(); A=np.zeros((2*K,len(L),4),'f4')
for f in range(K):
    S.frame_set(f+1); dg.update()
    for i,(o,c) in enumerate(L): m=o.evaluated_get(dg).matrix_world; l=m.to_translation(); q=m.to_quaternion(); A[2*f,i]=(l.x,l.z,-l.y,0); A[2*f+1,i]=(q.x,q.z,-q.y,q.w)
for i in range(len(L)):
    for f in range(1,K): 
        if A[2*f+1,i]@A[2*f-1,i]<0: A[2*f+1,i]*=-1
V=[];Nn=[];U2=[];Q=[]
for i,(o,c) in enumerate(L):
    me=o.data; me.calc_loop_triangles()
    for tr in me.loop_triangles:
        n=tr.normal; g=me.polygons[tr.polygon_index].center+c; tash=max(abs(g.x)*0,abs(g.y)-D/2+.02,g.z-H+.02)>0 # tashqi yuzami
        for v in tr.vertices: p=me.vertices[v].co; V.append((p.x,p.z,-p.y)); Nn.append((n.x,n.z,-n.y)); U2.append(((i+.5)/len(L),1. if tash else 0.)); Q.append((p.x+c.x,p.z+c.z,-(p.y+c.y),1)) 
V,Nn,U2,Q=(np.array(x,'<f4') for x in(V,Nn,U2,Q)); F=np.arange(len(V),dtype='<u4')
Q[:,:3]=Q[:,:3]/20+.5 # rangda devordagi dastlabki o'rni: tekstura o'shandan olinadi
ch=[(V,'VEC3','POSITION'),(Nn,'VEC3','NORMAL'),(Q,'VEC4','COLOR_0'),(U2,'VEC2','TEXCOORD_0')]; b=b'';vw=[];ac=[];at={}
for d,t_,k in ch:
    a={'bufferView':len(vw),'componentType':5126,'count':len(d),'type':t_}
    if k=='POSITION': a.update(min=d.min(0).tolist(),max=d.max(0).tolist())
    at[k]=len(ac);ac.append(a);r=d.tobytes();vw.append({'buffer':0,'byteOffset':len(b),'byteLength':len(r)});b+=r
r=F.tobytes();ac.append({'bufferView':len(vw),'componentType':5125,'count':len(F),'type':'SCALAR'});vw.append({'buffer':0,'byteOffset':len(b),'byteLength':len(r)});b+=r
j=json.dumps({'asset':{'version':'2.0'},'scene':0,'scenes':[{'nodes':[0]}],'nodes':[{'mesh':0,'name':'parcha'}],'meshes':[{'name':'parcha','primitives':[{'attributes':at,'indices':len(ac)-1}]}],'buffers':[{'byteLength':len(b)}],'bufferViews':vw,'accessors':ac}).encode(); j+=b' '*(-len(j)%4)
open('model/parcha.glb','wb').write(struct.pack('<4sIIII',b'glTF',2,28+len(j)+len(b),len(j),0x4E4F534A)+j+struct.pack('<II',len(b),0x004E4942)+b)
json.dump({'bolak':len(L),'kadr':K,'m':base64.b64encode(A.astype('<f2').tobytes()).decode()},open('malumot/parcha.json','w'))
print(len(L),'bolak',len(F)//3,'uchburchak; oxirida eng baland',A[2*K-2,:,1].max().round(2),'eng uzoq',np.abs(A[2*K-2,:,2]).max().round(1),'siljigan',int((np.linalg.norm(A[2*K-2,:,:3]-A[0,:,:3],axis=1)>.5).sum()))
