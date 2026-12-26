import sys; S0='/tmp/claude-0/s/075580576344/scratchpad/'; sys.path[:0]=[S0+'tn',S0+'od']
import bpy,numpy as np,bmesh,time; from xom import xom
t0=time.time(); bpy.ops.wm.open_mainfile(filepath=S0+'tn/temur.blend'); W=S0+'od/'
SO=('soqol','moylov','soch','pat','kiprik','bosh','koz'); O=[o for o in bpy.data.objects if o.type=='MESH']
for o in bpy.data.objects: o.select_set(False)
for o in O:
    o.location=(0,0,.841)
    if o.name in('bosh','koz'): continue # bosh alohida teksturada: temur_bosh.py
    if o.name=='patpoya' or o.name=='patsop' or o.name.split('.')[0] in SO: continue
    # qism raqami: nom bo'yicha
R=[o for o in O if not(o.name.split('.')[0] in SO)]; nomlar=[]; tt=[]
for o in R: # ko'z ustidagi shaffof parda qora bo'lib pishardi; chakka sochi rasmdagidek tojdan soqolgacha tushadi
    me=o.data
    if o.name=='koz':
        bm=bmesh.new(); bm.from_mesh(me); l=bm.loops.layers.uv.active; bmesh.ops.delete(bm,geom=[f for f in bm.faces if sum(z[l].uv.x for z in f.loops)>.8*len(f.loops) and sum(z[l].uv.y for z in f.loops)<.2*len(f.loops)],context='FACES'); bm.to_mesh(me); bm.free()
    if o.name=='bosh':
        p=np.zeros(len(me.vertices)*3); me.vertices.foreach_get('co',p); x,y,z=p.reshape(-1,3).T; x=abs(x); print('bosh',x.max(),y.min(),y.max(),z.min(),z.max(),list(me.color_attributes.keys()),flush=True)
        q=me.color_attributes.get('Col'); c=np.zeros(len(x)*4); q.data.foreach_get('color',c); c=c.reshape(-1,4); s=lambda a,b,v:np.clip((v-a)/(b-a),0,1); w=s(.060,.067,x+np.random.default_rng(1).normal(0,.0012,len(x)))*s(-.088,-.080,y)*np.where(z>.757,s(.02,.0,y),s(-.053,-.059,y))*s(.700,.725,z); c[:,:3]*=1-w[:,None]*np.array([.84,.86,.86]); q.data.foreach_set('color',c.ravel())
for i,o in enumerate(R):
    nomlar.append(o.name); a=o.data.attributes.new('qid','INT','POINT'); a.data.foreach_set('value',[i]*len(o.data.vertices))
    if o.data.uv_layers: o.data.uv_layers[0].name='UV'
    else: o.data.uv_layers.new(name='UV')
    if not o.data.color_attributes.get('Col'): o.data.color_attributes.new('Col','FLOAT_COLOR','POINT').data.foreach_set('color',np.ones(len(o.data.vertices)*4))
    o.data.uv_layers.new(name='A'); o.data.uv_layers.active=o.data.uv_layers['A']; o.select_set(True)
bpy.context.view_layer.objects.active=R[0]; bpy.ops.object.join(); o=R[0]; o.name='tana'; me=o.data; me.uv_layers.active=me.uv_layers['A']
qid=np.zeros(len(me.vertices),'i4'); me.attributes['qid'].data.foreach_get('value',qid)
bpy.ops.object.mode_set(mode='EDIT'); bpy.ops.mesh.select_all(action='SELECT'); bpy.ops.uv.smart_project(angle_limit=1.35,island_margin=.0); bpy.ops.uv.select_all(action='SELECT'); bpy.ops.uv.average_islands_scale(); bpy.ops.object.mode_set(mode='OBJECT')
# yuz va qo'l teksturada kattaroq joy oladi, ko'rinmaydigan ich tomoni kichik
u=np.zeros(len(me.loops)*2); me.uv_layers['A'].data.foreach_get('uv',u); u=u.reshape(-1,2); li=np.zeros(len(me.loops),int); me.loops.foreach_get('vertex_index',li); nm=np.array([n.split('.')[0] for n in nomlar])[qid[li]]; p=np.zeros(len(me.vertices)*3); me.vertices.foreach_get('co',p); p=p.reshape(-1,3)[li]
import collections
k=np.ones(len(li)); k[nm=='bosh']=1.6; k[(nm=='bosh')&(p[:,1]<-.06)]=4.6; k[nm=='koz']=5; k[nm=='yopinchiq']=1.25; k[nm=='qollar']=1.6; k[np.isin(nm,['chet','barg_chet','qovurga','patpoya','patsop','xanjar_chet'])]=.12; k[np.isin(nm,['yopich','ichhosh','yoqaich','taglik'])]=.35; k[nm=='ichetak']=.5; k[np.isin(nm,['gumbaz','barg','halqa','tugma','disk'])]=2.4
# har orol o'z markazi atrofida o'zgaradi
bm=bmesh.new(); bm.from_mesh(me); bm.faces.ensure_lookup_table(); ul=bm.loops.layers.uv['A']; seen=np.zeros(len(bm.faces),bool); isl=np.zeros(len(li),int); c=0
for f0 in bm.faces:
    if seen[f0.index]: continue
    st=[f0]; seen[f0.index]=True
    while st:
        f=st.pop()
        for l in f.loops:
            isl[l.index]=c
            for m in l.link_loops if hasattr(l,'link_loops') else [l.link_loop_radial_next]:
                g=m.face
                if not seen[g.index] and (l[ul].uv-m.link_loop_next[ul].uv).length<1e-6: seen[g.index]=True; st.append(g)
    c+=1
bm.free(); n=np.bincount(isl); cu=np.stack([np.bincount(isl,u[:,i])/n for i in(0,1)],1); km=np.maximum.reduceat(k[np.argsort(isl,kind='stable')],np.r_[0,np.cumsum(n)[:-1]]); u=cu[isl]+(u-cu[isl])*km[isl][:,None]; me.uv_layers['A'].data.foreach_set('uv',u.ravel()); print('orol',c,time.time()-t0)
bpy.ops.object.mode_set(mode='EDIT'); bpy.ops.mesh.select_all(action='SELECT'); bpy.ops.uv.select_all(action='SELECT'); bpy.ops.uv.pack_islands(rotate=False,margin=.0012,shape_method='AABB',scale=True); bpy.ops.object.mode_set(mode='OBJECT'); print('joylandi',time.time()-t0)
sc=bpy.context.scene; sc.render.engine='CYCLES'; sc.cycles.samples=1; sc.cycles.use_denoising=False; sc.render.bake.margin=8; sc.render.bake.use_clear=True
def pishir(nom,tur,ulash=None):
    im=bpy.data.images.new(nom,4096,4096); im.colorspace_settings.name='sRGB' if nom=='r' else 'Non-Color'; q=[]
    for m in {s.material for s in o.material_slots}:
        t=m.node_tree; x=t.nodes.new('ShaderNodeTexImage'); x.image=im; t.nodes.active=x
        b=next(z for z in t.nodes if z.type=='BSDF_PRINCIPLED'); ou=next(z for z in t.nodes if z.type=='OUTPUT_MATERIAL')
        for un in t.nodes:
            if un.type=='UVMAP': pass
        if ulash:
            e=t.nodes.new('ShaderNodeEmission'); ulash(t,b,e); t.links.new(e.outputs[0],ou.inputs[0])
        else: t.links.new(b.outputs[0],ou.inputs[0])
        q.append(x)
    bpy.ops.object.bake(type=tur,normal_space='TANGENT',uv_layer='A') if tur=='NORMAL' else bpy.ops.object.bake(type='EMIT',uv_layer='A'); im.filepath_raw=W+'t/temur_'+nom+'.png'; im.file_format='PNG'; im.save(); print(nom,time.time()-t0)
# tasvir tugunlari eski UV bilan ishlaydi
for s in o.material_slots:
    t=s.material.node_tree
    for z in list(t.nodes):
        if z.type=='TEX_IMAGE' and not z.inputs[0].is_linked: w=t.nodes.new('ShaderNodeUVMap'); w.uv_map='UV'; t.links.new(w.outputs[0],z.inputs[0])
        if z.type=='NORMAL_MAP': z.uv_map='UV'
def ko(t,i,e):
    if i.is_linked: t.links.new(i.links[0].from_socket,e)
    else:
        v=i.default_value; e.default_value=tuple(v) if hasattr(v,'__len__') else (v,v,v,1)
pishir('r','EMIT',lambda t,b,e:ko(t,b.inputs['Base Color'],e.inputs[0])); 
def orm(t,b,e):
    c=t.nodes.new('ShaderNodeCombineColor'); c.inputs[0].default_value=1
    for i,n in((1,'Roughness'),(2,'Metallic')):
        s=b.inputs[n]
        if s.is_linked: t.links.new(s.links[0].from_socket,c.inputs[i])
        else: c.inputs[i].default_value=s.default_value
    t.links.new(c.outputs[0],e.inputs[0])
pishir('o','EMIT',orm); pishir('n','NORMAL')
me.uv_layers.remove(me.uv_layers['UV']); xom(W+'x/temur.npz',qid=qid,nm=np.array(nomlar)); print('tugadi',time.time()-t0)
