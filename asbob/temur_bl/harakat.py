# BVH (CMU, odamdan yozib olingan) -> Temur skeleti. Plash - Blender mato simulyatsiyasi
from soch import *
import zirh_bl as Z
from mathutils import Matrix
C3=np.array([[1,0,0],[0,0,-1],[0,1,0.]])
def bvh(f):
    J=[];P_=[];O=[];CH=[];st=[]; L=open(f).read().split('\n'); i=0
    while 'MOTION' not in L[i]:
        q=L[i].split()
        if q and q[0] in('ROOT','JOINT'): J.append(q[1]); P_.append(st[-1] if st else -1); st.append(len(J)-1); oxir=False
        elif q and q[0]=='End': st.append(-9); oxir=True
        elif q and q[0]=='OFFSET' and st[-1]!=-9: O.append([float(x) for x in q[1:]])
        elif q and q[0]=='CHANNELS': CH.append(q[2:])
        elif q and q[0]=='}': st.pop()
        i+=1
    X=np.array([[float(x) for x in l.split()] for l in L[i+3:] if l.strip()]); n=len(X); R=np.zeros((n,len(J),3,3)); T=np.zeros((n,len(J),3)); k=0
    def rot(a,g): g=np.radians(g); c,s=np.cos(g),np.sin(g); M_=np.zeros((n,3,3)); i,j={'X':(1,2),'Y':(2,0),'Z':(0,1)}[a]; M_[:,i,i]=c; M_[:,j,j]=c; M_[:,i,j]=-s; M_[:,j,i]=s; o=3-i-j; M_[:,o,o]=1; return M_
    for a in range(len(J)):
        l=np.repeat(np.eye(3)[None],n,0); t=np.repeat(np.array(O[a])[None],n,0)
        for c in CH[a]:
            if 'pos' in c: t[:,'XYZ'.index(c[0])]=X[:,k]
            else: l=l@rot(c[0],X[:,k])
            k+=1
        if P_[a]<0: R[:,a]=l; T[:,a]=t
        else: R[:,a]=R[:,P_[a]]@l; T[:,a]=T[:,P_[a]]+np.einsum('nij,nj->ni',R[:,P_[a]],t)
    return J,P_,C3@R@C3.T,T@C3.T
def burish(a,b): # a yo'nalishdan b ga eng qisqa burilish
    a,b=nz(a),nz(b); v=np.cross(a,b); c=a@b; K=np.array([[0,-v[2],v[1]],[v[2],0,-v[0]],[-v[1],v[0],0]]); return np.eye(3)+K+K@K/(1+c)
def oqburish(ax,g): ax=nz(ax); K=np.array([[0,-ax[2],ax[1]],[ax[2],0,-ax[0]],[-ax[1],ax[0],0]]); return np.eye(3)+np.sin(g)*K+(1-np.cos(g))*K@K
RJ=json.load(open(D+'rigs/standard/rig.cmu_mb.json'))
def skelet(P):
    cu={k[6:]:P[sorted({v for f in F for v,_ in f})].mean(0) for k,F in G0.items() if k.startswith('joint-')}
    def u(q): return cu[q['cube_name'][6:]] if q['strategy']=='CUBE' else P[q['vertex_indices']].mean(0)
    a=bpy.data.armatures.new('skelet'); o=bpy.data.objects.new('Temur_skelet',a); bpy.context.scene.collection.objects.link(o); bpy.context.view_layer.objects.active=o; bpy.ops.object.mode_set(mode='EDIT')
    bosh={}
    for k,q in RJ.items(): b=a.edit_bones.new(k); b.head=u(q['head']); b.tail=u(q['tail']); bosh[k]=np.array(b.head)
    for k,q in RJ.items():
        if q['parent']: a.edit_bones[k].parent=a.edit_bones[q['parent']]
    bpy.ops.object.mode_set(mode='OBJECT'); return o,bosh,{k:np.array(u(q['tail'])) for k,q in RJ.items()},cu
def bogla(o,ar,W):
    for i,k in enumerate(SUY):
        m=W[:,i]>.004
        if not m.any(): continue
        g=o.vertex_groups.new(name=k); ix=np.flatnonzero(m)
        for v in ix: g.add([int(v)],float(W[v,i]),'REPLACE')
    d=o.modifiers.new('skelet','ARMATURE'); d.object=ar; return d
def tartib(): # ota avval
    L=[]; 
    while len(L)<len(RJ): L+=[k for k,q in RJ.items() if k not in L and (not q['parent'] or q['parent'] in L)]
    return L
TAR=tartib()
def kochir(f,bosh,oxir,cu,kd,qilich=True,y0=0,tez=5):
    """-> D_[kadr][suyak] burilish (tinch holatdan), T_[kadr] ildiz joyi"""
    J,Pa,R,T=bvh(f); ji={k:i for i,k in enumerate(J)}; fr=np.array(kd); R0=R[0]; R_=R[fr]; T_=T[fr]; n=len(fr); par={a:(J[Pa[i]] if Pa[i]>=0 else None) for i,a in enumerate(J)}; child={'LeftArm':'LeftForeArm','LeftForeArm':'LeftHand','RightArm':'RightForeArm','RightForeArm':'RightHand','LeftUpLeg':'LeftLeg','LeftLeg':'LeftFoot','RightUpLeg':'RightLeg','RightLeg':'RightFoot'}
    def d0(a,b): return T[0][ji[b]]-T[0][ji[a]]
    kq=np.linalg.norm(bosh['LeftUpLeg']-bosh['LeftLeg'])+np.linalg.norm(bosh['LeftLeg']-bosh['LeftFoot']); kb=np.linalg.norm(d0('LeftUpLeg','LeftLeg'))+np.linalg.norm(d0('LeftLeg','LeftFoot')); k=kq/kb
    Al={b:np.eye(3) for b in SUY}
    for a,c in child.items(): Al[a]=burish(bosh[c]-bosh[a],d0(a,c))
    for s in('Left','Right'):
        for c in('Hand','FingerBase','HandFinger1'): Al[s+c]=Al[s+'ForeArm']
    Al['LThumb']=Al['LeftForeArm']; Al['RThumb']=Al['RightForeArm']; D_={}
    for b in SUY:
        i=ji.get(b)
        if i is None: i=ji['LeftHand'] if b[0]=='L' else ji['RightHand']
        D_[b]=np.einsum('nij,jk,kl->nil',R_[:,i],R0[i].T,Al[b])
    from scipy.spatial.transform import Rotation as Ro
    e=Ro.from_matrix(D_['Head']).as_euler('ZXY'); e[:,1:]*=.45; D_['Head']=Ro.from_euler('ZXY',e).as_matrix() # bosh qiyshayishi kamaytiriladi, burilishi qoladi
    qa=oqburish([1,0,0],np.radians(-3)); D_['Head']=np.einsum('nij,jk->nik',D_['Head'],qa); D_['Neck1']=np.einsum('nij,jk->nik',D_['Neck1'],oqburish([1,0,0],np.radians(-4)))
    for s,t,mu in(('Left','l',.55),('Right','r',1.0 if qilich else .55)): # barmoqlarni bukish: qilichni ushlash
        H=s+'Hand'; kn=nz(cu[f'{t}-finger-2-1']-cu[f'{t}-finger-5-1']); f_=nz(cu[f'{t}-finger-3-4']-cu[f'{t}-finger-3-1']); th=cu[f'{t}-finger-1-4']
        g=min((1,-1),key=lambda q:np.linalg.norm(oqburish(kn,q*1.2)@(cu[f'{t}-finger-3-4']-cu[f'{t}-finger-3-1'])+cu[f'{t}-finger-3-1']-th)); D_[s+'FingerBase']=D_[H]@oqburish(kn,g*1.15*mu); D_[s+'HandFinger1']=D_[H]@oqburish(kn,g*2.5*mu); nm=('L' if s=='Left' else 'R')+'Thumb'; D_[nm]=D_[H]@oqburish(f_,-g*.5*mu)
    Tt=(T_[:,0]-T_[0,0])*k; Tt[:,2]=T_[:,0,2]*k; return D_,Tt
def joylar(D_,T_,bosh): # suyak boshining kadrdagi joyi
    Q_={}; 
    for b in TAR:
        p=RJ[b]['parent']; Q_[b]=T_ if not p else Q_[p]+np.einsum('nij,j->ni',D_[p],bosh[b]-bosh[p])
    return Q_
def yerga(P,D_,T_,bosh): # oyoq yerga tegib tursin
    iv=np.flatnonzero((P[:13380,2]<-.72)); iv=iv[::5]; Q_=joylar(D_,T_,bosh); mn=[]
    Y=sum(WW[iv][:,WI[b]][None,:,None]*(np.einsum('nij,vj->nvi',D_[b],P[iv]-bosh[b])+Q_[b][:,None]) for b in('LeftFoot','RightFoot','LeftToeBase','RightToeBase','LeftLeg','RightLeg')); w=sum(WW[iv][:,WI[b]] for b in('LeftFoot','RightFoot','LeftToeBase','RightToeBase','LeftLeg','RightLeg')); ok=w>.95; z=Y[:,ok,2].min(1); T_=T_.copy(); T_[:,2]-=gaussian_filter1d(z,1.5,mode='nearest')-.022; return T_
def kalit(ar,D_,T_,bosh,f0):
    import bpy; from mathutils import Matrix
    Rs={b:np.array(ar.data.bones[b].matrix_local) for b in TAR}; n=len(T_); Q_=joylar(D_,T_,bosh)
    for b in TAR: ar.pose.bones[b].rotation_mode='QUATERNION'
    old={}
    for i in range(n):
        G={}
        for b in TAR:
            g=np.eye(4); g[:3,:3]=D_[b][i]@Rs[b][:3,:3]; g[:3,3]=Q_[b][i]; G[b]=g; p=RJ[b]['parent']; B=np.linalg.inv(Rs[b])@(Rs[p]@np.linalg.inv(G[p]) if p else np.eye(4))@g; l,q,s=Matrix(B.tolist()).decompose(); pb=ar.pose.bones[b]
            if b in old and old[b].dot(q)<0: q=-q
            old[b]=q.copy(); pb.rotation_quaternion=q; pb.keyframe_insert('rotation_quaternion',frame=f0+i)
            if not p: pb.location=l; pb.keyframe_insert('location',frame=f0+i)
def qilich(P,cu,ar,joy=None):
    """o'ng qo'ldagi egri qilich va chap yondagi qin"""
    t='r'; kn=nz(cu[f'{t}-finger-2-1']-cu[f'{t}-finger-5-1']); f_=nz(cu[f'{t}-finger-3-4']-cu[f'{t}-finger-3-1']); pn=np.cross(kn,f_); pn*=np.sign(pn@(cu[f'{t}-finger-1-4']-cu[f'{t}-finger-3-1'])); m=(cu[f'{t}-finger-3-1']*.62+cu[f'{t}-hand' if f'{t}-hand' in cu else f'{t}-finger-3-1']*.38)+pn*.030+f_*.004; u=nz(kn+f_*.60); w=np.zeros((1,len(SUY))); w[0,WI['RightHand']]=1
    if joy: m,u=joy[:2]
    def sop(c,u,b,mat,L,w,nom,en=(.016,.0045),egri=.10,bosh_=.0): # egri tig': u bo'yi, b egilish tomoni
        n=60; s=np.linspace(0,1,n); yo=c+ (s*L)[:,None]*u - (egri*L*s**2)[:,None]*b; d=nz(np.gradient(yo,axis=0)); q=nz(np.cross(d,np.cross(b,d))*1.); y=np.cross(d,q); W_=en[0]*(1-.25*s)*np.sqrt(np.clip((1-s)/.10,0,1)); W_=np.maximum(W_,.0006); pr=[(1,0),(.35,.8),(-.3,1.),(-.9,.75),(-1,0),(-.9,-.75),(-.3,-1.),(.35,-.8)]; p=np.concatenate([yo+q*(a*W_)[:,None]+y*(b_*en[1]*np.clip(W_/en[0]*2,0,1))[:,None] for a,b_ in pr]); k=len(pr); f=[(j*n+i,j*n+i+1,((j+1)%k)*n+i+1,((j+1)%k)*n+i) for j in range(k) for i in range(n-1)]; qosh(mat,p,f,None,1.1,w.repeat(len(p),0),True,nom)
    b=-f_ if not joy else joy[2]; b=nz(b-(b@u)*u); g0=m+u*.055
    sop(g0,u,b,'polat',.80,w,'tig',(.0175,.0036),.13)
    def sil(c,u,pr,mat,nom,w,n=24): p,f=aylan(pr,n); e=nz(np.cross(u,b if abs(u@b)<.9 else [0,0,1.])); qosh(mat,c+p[:,:1]*e+p[:,1:2]*np.cross(u,e)+p[:,2:]*u,f,None,1.,w.repeat(len(p),0),True,nom)
    sil(m,u,[(.0001,-.062),(.012,-.060),(.0125,-.050),(.0135,-.03),(.0118,0),(.013,.03),(.0135,.046)],'charm','dasta',w); sil(m-u*.060,u,[(.0001,-.014),(.010,-.012),(.016,-.004),(.0155,.004),(.012,.008),(.0001,.009)],'tilla','dasta_t',w)
    for s in(1,-1): sil(g0,b*s,[(.0075,0),(.0065,.04),(.006,.062),(.010,.070),(.0095,.078),(.0001,.082)],'tilla','dasta_t',w,16)
    sil(g0,u,[(.0001,-.012),(.015,-.010),(.017,0),(.014,.010),(.0001,.011)],'tilla','dasta_t',w)
    if joy: return
    # qin: chap son yonida
    wq=np.zeros((1,len(SUY))); wq[0,WI['Hips']]=.75; wq[0,WI['LeftUpLeg']]=.25; c=np.array([.235,-.06,.045]); u2=nz(np.array([.30,.50,-.80])); b2=nz(np.array([0,-.8,-.5])); b2=nz(b2-(b2@u2)*u2); sop(c,u2,b2,'qizil',.74,wq,'qin',(.023,.010),.12)
    sil(c,u2,[(.0001,-.006),(.020,-.005),(.023,.004),(.0225,.05),(.0235,.055),(.021,.058)],'tilla','qin_t',wq); sil(c+u2*.20-b2*.12*.74*(.2/.74)**2,u2,[(.0235,-.008),(.0255,0),(.0235,.008)],'tilla','qin_t',wq)
def plash(P,ar,gav,n=(74,66)):
    """orqa plash: yelkadan, tinch holatda to'g'ri tushadi"""
    a=np.linspace(-1,1,n[0]); s=np.linspace(0,1,n[1]); p=[]; L=1.24
    for q in s:
        x=a*(.215+.25*q); y=.118+.10*q+ .012*np.cos(a*19)*q -.055*(np.abs(a)**3)*(1-q)**2; z=.560-.035*np.abs(a)**2-L*q; z=z+0*a; p.append(np.stack([x,y,z],-1))
    p=np.concatenate(p); f=tor(n[1],n[0],False); u=np.c_[np.tile(a,n[1])*.5+.5,np.repeat(s,n[0])]; A_=np.abs(np.tile(a,n[1])); S_=np.repeat(s,n[0]); hm=lambda q:A_[q[0]]>.955 or S_[q[0]]>.965
    o=setka('plash',p,f,None,MAT['plash']); me=o.data; me.materials.append(MAT['hoshiya']); me.polygons.foreach_set('material_index',[1 if hm(q) else 0 for q in f]); li=np.zeros(len(me.loops),int); me.loops.foreach_get('vertex_index',li); nh=np.repeat([hm(q) for q in f],4); uv=u[li]*[1.2,1.6]; eb=S_[li]>.96; uv=np.where(nh[:,None],np.where(eb[:,None],np.c_[u[li,0]*2.4,(S_[li]-.965)/.035],np.c_[S_[li]*3.4,(1-A_[li])/.045]),uv); me.uv_layers.new().data.foreach_set('uv',uv.ravel())
    W=np.zeros((len(p),len(SUY))); W[:,WI['Spine1']]=1; x=p[:,0]; l=ss(.07,.19,x)*.45; r_=ss(.07,.19,-x)*.45; W[:,WI['LeftShoulder']]=l; W[:,WI['RightShoulder']]=r_; W[:,WI['Spine1']]-=l+r_; bogla(o,ar,W); g=o.vertex_groups.new(name='qadoq')
    for i in np.flatnonzero(S_<.018): g.add([int(i)],1.,'REPLACE')
    c=o.modifiers.new('mato','CLOTH'); t=c.settings; t.quality=8; t.mass=1.1; t.air_damping=.55; t.tension_stiffness=40; t.compression_stiffness=40; t.shear_stiffness=25; t.bending_stiffness=2.5; t.tension_damping=6; t.compression_damping=6; t.shear_damping=6; t.bending_damping=1; t.vertex_group_mass='qadoq'; c.collision_settings.use_collision=True; c.collision_settings.distance_min=.012; c.collision_settings.collision_quality=3; c.collision_settings.use_self_collision=False
    d=o.modifiers.new('silliq','SUBSURF'); d.levels=0; d.render_levels=1; q=o.modifiers.new('qalin','SOLIDIFY'); q.thickness=.004; return o
def toqnash(P,ar,gav): # plash urilib turadigan oddiy tana
    f=[q for q in G0['body']]; o=setka('tosiq',P[:13380],f,U0); W=WW[:13380]; bogla(o,ar,W); 
    me=o.data; d=o.modifiers.new('k','DISPLACE'); d.strength=.045; d.mid_level=0; m=o.modifiers.new('c','COLLISION'); o.collision.thickness_outer=.012; o.collision.cloth_friction=6; o.hide_render=True; return o
