import bpy,numpy as np,os
def xom(yol,**k): # sahnadagi hamma mesh: nuqta, normal, uchburchak burchaklari (nuqta, uv, rang)
    os.makedirs(os.path.dirname(yol),exist_ok=True); D={}
    for o in bpy.data.objects:
        if o.type!='MESH': continue
        me=o.data; me.calc_loop_triangles(); n=len(me.vertices); p=np.zeros(n*3,'f'); me.vertices.foreach_get('co',p); M=np.array(o.matrix_world); p=p.reshape(-1,3)@M[:3,:3].T+M[:3,3]; N=np.zeros(n*3,'f'); me.vertices.foreach_get('normal',N); li=np.zeros(len(me.loops),'i4'); me.loops.foreach_get('vertex_index',li); t=np.zeros(len(me.loop_triangles)*3,'i4'); me.loop_triangles.foreach_get('loops',t); a=o.name
        D[a+'|p']=p.astype('f'); D[a+'|n']=N.reshape(-1,3); D[a+'|t']=li[t].reshape(-1,3); D[a+'|m']=np.array(me.materials[0].name)
        if me.uv_layers: u=np.zeros(len(me.loops)*2,'f'); me.uv_layers[0].data.foreach_get('uv',u); D[a+'|u']=u.reshape(-1,2)[t].reshape(-1,3,2)
        c=me.color_attributes.get('Col')
        if c: q=np.zeros(n*4,'f'); c.data.foreach_get('color',q); D[a+'|c']=q.reshape(-1,4)[:,:3]
    np.savez(yol,**D,**k)
