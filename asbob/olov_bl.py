"""Olov (0.54): gaz harakati shu yerda hisoblanadi (bosim FFT bilan, uyurma kuchi, yonish), har kadr Blenderga hajm bo'lib beriladi (Geometry Nodes Volume Cube) va Cycles chizadi.
rasm/olov.png: 8x8 = 64 kadrli uzluksiz varaq, har kadr 128x128. O'yinda bitta kvadrat (shader/olov.gdshader).
python asbob/olov_bl.py <vaqtinchalik papka> (bpy, scipy kerak)"""
import sys,os,math,numpy as np
from scipy.ndimage import map_coordinates,gaussian_filter
V=os.path.abspath(sys.argv[1]); os.makedirs(V,exist_ok=True); N=64; Q=16; BOSH=50; X,Y,Z=72,72,88; H=2.7/Z
if not os.path.exists(f'{V}/v{N+Q-1:03d}.npy'):
    I=np.stack(np.meshgrid(*[np.arange(n,dtype='f4') for n in(X,Y,Z)],indexing='ij')); u=np.zeros((3,X,Y,Z),'f4'); T=np.zeros((X,Y,Z),'f4'); F=T.copy(); rng=np.random.default_rng(4)
    k=[2*np.pi*np.fft.fftfreq(n) for n in(X,Y)]+[2*np.pi*np.fft.rfftfreq(2*Z)]; K=np.stack(np.meshgrid(*k,indexing='ij')); K2=(K**2).sum(0); K2[0,0,0]=1
    adv=lambda a,p:map_coordinates(a,p,order=1,mode='constant')
    manba=[(X/2+r*math.cos(a),Y/2+r*math.sin(a),s) for a,r,s in[(i*math.pi/3.5+.3,15,4.2) for i in range(7)]+[(2.,6,6.5)]]
    for t in range(BOSH+N+Q):
        shov=gaussian_filter(rng.random((X,Y)),2.2); shov=((shov-shov.min())/np.ptp(shov)).astype('f4')
        for ic in range(2):
            dt=.5; p=I-u*dt*1.0; u=np.stack([adv(c,p) for c in u]); T=adv(T,p); F=adv(F,p)
            for i,(x,y,s) in enumerate(manba): # o'tinlar: har biri o'z maromida alangalanadi
                g=np.exp(-((I[0]-x)**2+(I[1]-y)**2+(I[2]-4)**2)/(2*s*s)); w=.5+.5*math.sin(t*.5+i*2.1)*math.cos(t*.23+i*1.3); g=g*(.35+1.3*shov[:,:,None]); F=np.maximum(F,g*w*1.25); T=np.maximum(T,g*w)
            yo=np.minimum(F,.05*dt*2); F=F-yo; T=T+yo*3.2; T*=.965; T=np.where(T<.004,0,T)
            u[2]+=T*.8*dt; w3=[np.gradient(c) for c in u]; W=np.stack([w3[2][1]-w3[1][2],w3[0][2]-w3[2][0],w3[1][0]-w3[0][1]]); m=np.sqrt((W**2).sum(0))+1e-5; g=np.stack(np.gradient(m)); g/=np.sqrt((g**2).sum(0))+1e-5
            u+=.75*dt*np.cross(g,W,axis=0); u[:,:,:,0]*=0; u*=.995
            # bosim: z bo'yicha ko'zgu, yon tomonlari davriy
            U=np.stack([np.fft.rfftn(np.concatenate([c,(c if i<2 else -c)[:,:,::-1]],2),axes=(2,0,1)[::1]) if 0 else np.fft.fftn(np.fft.rfft(np.concatenate([c,(c if i<2 else -c)[:,:,::-1]],2),axis=2),axes=(0,1)) for i,c in enumerate(u)])
            D=np.fft.fftn(np.fft.rfft(np.concatenate([yo,yo[:,:,::-1]],2)*1.6,axis=2),axes=(0,1)); U-=K*((K*U).sum(0)+1j*D)/K2; u=np.stack([np.fft.irfft(np.fft.ifftn(c,axes=(0,1)),axis=2)[:,:,:Z] for c in U]).astype('f4')
        j=t-BOSH
        if j>=0:
            f=np.clip(F*1.6,0,1)**.8*np.clip(T*1.3,0,1); np.save(f'{V}/v{j:03d}.npy',f.astype('f4'))
            if j%20==0: print(j,'alanga',round(float(f.max()),2),'balandligi',round(float(np.where(f.max((0,1))>.08)[0].max(initial=0)*H),2),flush=True)
import bpy
bpy.ops.wm.read_factory_settings(use_empty=True); S=bpy.context.scene
mt=bpy.data.materials.new('o'); mt.use_nodes=True; n=mt.node_tree; n.nodes.clear(); L=n.links.new
out=n.nodes.new('ShaderNodeOutputMaterial'); pv=n.nodes.new('ShaderNodeVolumePrincipled'); at=n.nodes.new('ShaderNodeAttribute'); at.attribute_name='density'
cr=n.nodes.new('ShaderNodeValToRGB'); e=cr.color_ramp.elements; e[0].position=.03; e[0].color=(.35,.02,0,1); e[1].position=.9; e[1].color=(1,.62,.16,1)
for p,c in((.2,(.85,.07,.003,1)),(.5,(1,.27,.02,1))): x=e.new(p); x.color=c
mu=n.nodes.new('ShaderNodeMath'); mu.operation='MULTIPLY'; mu.inputs[1].default_value=5.5; de=n.nodes.new('ShaderNodeMath'); de.operation='MULTIPLY'; de.inputs[1].default_value=7
L(at.outputs['Fac'],cr.inputs[0]); L(at.outputs['Fac'],mu.inputs[0]); L(at.outputs['Fac'],de.inputs[0]); L(cr.outputs[0],pv.inputs['Emission Color']); L(mu.outputs[0],pv.inputs['Emission Strength']); L(de.outputs[0],pv.inputs['Density']); pv.inputs['Density Attribute'].default_value=''; pv.inputs['Color'].default_value=(.02,.015,.01,1); L(pv.outputs[0],out.inputs['Volume'])
c=bpy.data.cameras.new('c'); c.type='ORTHO'; c.ortho_scale=2.7; co=bpy.data.objects.new('c',c); S.collection.objects.link(co); co.location=(X*H/2,-6,1.33); co.rotation_euler=(math.pi/2,0,0); S.camera=co
S.render.engine='CYCLES'; S.cycles.device='CPU'; S.cycles.samples=40; S.cycles.use_denoising=False; S.render.film_transparent=True; S.render.resolution_x=S.render.resolution_y=128; S.render.threads_mode='FIXED'; S.render.threads=1; S.view_settings.view_transform='Standard'; S.render.image_settings.file_format='PNG'; S.render.image_settings.color_mode='RGBA'
me=bpy.data.meshes.new('v'); me.vertices.add(X*Y*Z); q=me.attributes.new('f','FLOAT','POINT'); o=bpy.data.objects.new('v',me); S.collection.objects.link(o)
g=bpy.data.node_groups.new('g','GeometryNodeTree'); g.interface.new_socket('G',in_out='INPUT',socket_type='NodeSocketGeometry'); g.interface.new_socket('G',in_out='OUTPUT',socket_type='NodeSocketGeometry'); n=g.nodes; L=g.links.new
gi,go,vc,si,na,po,sm=[n.new(t) for t in('NodeGroupInput','NodeGroupOutput','GeometryNodeVolumeCube','GeometryNodeSampleIndex','GeometryNodeInputNamedAttribute','GeometryNodeInputPosition','GeometryNodeSetMaterial')]
na.data_type='FLOAT'; na.inputs['Name'].default_value='f'; si.data_type='FLOAT'; si.domain='POINT'; si.clamp=True
ko=n.new('ShaderNodeVectorMath'); ko.operation='SCALE'; ko.inputs['Scale'].default_value=1/H; L(po.outputs[0],ko.inputs[0]); ya=n.new('ShaderNodeVectorMath'); ya.operation='FLOOR'; L(ko.outputs[0],ya.inputs[0]); do=n.new('ShaderNodeVectorMath'); do.operation='DOT_PRODUCT'; do.inputs[1].default_value=(Y*Z,Z,1); L(ya.outputs[0],do.inputs[0])
L(gi.outputs[0],si.inputs['Geometry']); L(na.outputs[0],si.inputs['Value']); L(do.outputs['Value'],si.inputs['Index']); L(si.outputs[0],vc.inputs['Density'])
vc.inputs['Min'].default_value=(.5*H,.5*H,.5*H); vc.inputs['Max'].default_value=((X-.5)*H,(Y-.5)*H,(Z-.5)*H)
for a,r in zip(('X','Y','Z'),(X,Y,Z)): vc.inputs['Resolution '+a].default_value=r
sm.inputs['Material'].default_value=mt; L(vc.outputs[0],sm.inputs[0]); L(sm.outputs[0],go.inputs[0]); o.modifiers.new('g','NODES').node_group=g
for k in range(*map(int,(sys.argv[2:4] or (0,N+Q)))):
    q.data.foreach_set('value',np.load(f'{V}/v{k:03d}.npy').ravel()); me.update(); S.render.filepath=f'{V}/k{k:03d}.png'; bpy.ops.render.render(write_still=True)
if len(sys.argv)==4: sys.exit() # kadrlar bo'lib chizilsa, oxirida "80 80 yig"
from PIL import Image
A=np.stack([np.asarray(Image.open(f'{V}/k{k:03d}.png').convert('RGBA'),dtype='f4') for k in range(N+Q)])/255; A[...,:3]*=A[...,3:] # oldindan ko'paytirilgan alfa
w=np.linspace(0,1,Q)[:,None,None,None]; B=A[:N].copy(); B[:Q]=A[:Q]*w+A[N:N+Q]*(1-w) # oxiri boshiga silliq ulanadi
B[:,:3]=0; B[:,-4:]*=np.array([.5,.2,0,0])[:,None,None]; B[:,:,:2]=0; B[:,:,-2:]=0
Image.fromarray((np.vstack([np.hstack(B[r*8:r*8+8]) for r in range(8)]).clip(0,1)*255+.5).astype('u1'),'RGBA').save('rasm/olov.png',optimize=True); print('tayyor',os.path.getsize('rasm/olov.png'))
