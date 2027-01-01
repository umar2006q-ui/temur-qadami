# Boshqa personajlar kiyimi: hammasi Temur gavdasi o'lchovida yasaladi, keyin odamning o'z gavdasiga ko'chiriladi (odamlar.py)
from zirh_bl import *
import zirh_bl as Z
B={} # zirh() dan keyin: gavda sirti va yordamchilar
bosh_w=lambda n:np.eye(len(SUY))[[WI['Head']]*n]
bir_w=lambda n,**k:np.tile(sum(np.eye(len(SUY))[WI[a]]*v for a,v in k.items()),(n,1))
def gazlama(nom,rang,gul=None,tilla=(.55,.36,.13,1),kat=(1,1),ruh=.8,metal=.35,tuk=.35,yol=None,paxta=0,jamoa=0,eski=.25,tosh=1.):
    """mato: gul - naqsh rasmi, yol [(ulush, rang)] - chiziqli mato, paxta - qavilgan, jamoa - saf rangiga bo'yaladi"""
    m=M(nom); k=m.n('TexCoord'); ob=k.outputs['Object']; uv=m.n('Mapping',{0:k.outputs['UV'],3:(*kat,1)}).outputs[0]; rang=(*rang[:3],1); a=m.n('TexNoise',{'Vector':ob,'Scale':7.,'Detail':6.}); c=m.mix(m.ramp(a.outputs[0],(.32,(0,0,0)),(.72,(eski*1.6,)*3)),rang,tuple(x*.5 for x in rang[:3])+(1,)); h=m.math('MULTIPLY',m.n('TexNoise',{'Vector':ob,'Scale':420.,'Detail':2.}).outputs[0],.25*tosh); mm=0.; r=ruh; nq=None
    if yol:
        f=m.math('FRACT',m.n('SeparateXYZ',{0:uv}).outputs[0],0); R=m.n('ValToRGB',{0:f}); R.color_ramp.interpolation='CONSTANT'; e=R.color_ramp.elements; x=0.
        while len(e)<len(yol): e.new(.5)
        for q,(u,g) in zip(e,yol): q.position=x; q.color=(*g[:3],1); x+=u
        c=m.mix(m.ramp(a.outputs[0],(.32,(0,0,0)),(.72,(eski*1.6,)*3)),R.outputs[0],m.mix(1.,R.outputs[0],(.5,.5,.5,1),'MULTIPLY'))
    if gul:
        t=m.n('TexImage',{0:uv},image=rasm(S+'naqsh/'+gul,False)); ey=m.ramp(m.n('TexNoise',{'Vector':ob,'Scale':40.,'Detail':4.}).outputs[0],(.28,(.45,)*3),(.52,(1,1,1))); nq=m.math('MULTIPLY',t.outputs[0],ey); c=m.mix(nq,c,(*tilla[:3],1)); mm=m.math('MULTIPLY',nq,metal); r=m.math('SUBTRACT',ruh,m.math('MULTIPLY',nq,.25)); h=m.math('ADD',h,m.math('MULTIPLY',t.outputs[0],.6))
    if paxta: # qavilgan choklar
        w=m.n('SeparateXYZ',{0:m.n('Mapping',{0:k.outputs['UV'],3:(paxta,paxta,1)}).outputs[0]}).outputs[0]; f=m.math('ABSOLUTE',m.math('SUBTRACT',m.math('FRACT',w,0),.5),0); ch=m.ramp(f,(.34,(1,1,1)),(.5,(0,0,0))); h=m.math('ADD',m.math('MULTIPLY',ch.outputs[0],3.2),h); c=m.mix(m.ramp(f,(.42,(0,0,0)),(.5,(.55,)*3)),c,(.01,.008,.006,1))
    ao=m.n('AmbientOcclusion',{'Distance':.03},samples=4); c=m.mix(m.ramp(ao.outputs['AO'],(.2,(.6,)*3),(.8,(0,0,0))),c,(.010,.008,.006,1))
    m.q(Base_Color=c,Metallic=mm,Roughness=r,Sheen_Weight=tuk,Sheen_Roughness=.5,Normal=m.bump(h,.5,.0016)); m.m['jamoa']=float(jamoa)
    if nq and jamoa: nq.label=nq.name='naqsh'
    return m.m
def moyna(nom,a,b,jamoa=0):
    m=M(nom); k=m.n('TexCoord').outputs['Object']; n1=m.n('TexNoise',{'Vector':m.n('Mapping',{0:k,3:(1,1,.35)}),'Scale':150.,'Detail':7.}); n2=m.n('TexNoise',{'Vector':k,'Scale':18.,'Detail':3.}); m.q(Base_Color=m.mix(m.ramp(m.math('MULTIPLY',n1.outputs[0],n2.outputs[0]),(.16,(0,0,0)),(.40,(1,1,1))),(*a,1),(*b,1)),Roughness=.92,Normal=m.bump(n1.outputs[0],1.,.008)); return m.m
def yogoch(nom,a,b,bol=.5):
    m=M(nom); k=m.n('TexCoord').outputs['Object']; n=m.n('TexNoise',{'Vector':m.n('Mapping',{0:k,3:(1,1,.08)}),'Scale':120.,'Detail':6.}); m.q(Base_Color=m.mix(n.outputs[0],(*a,1),(*b,1)),Roughness=.55,Normal=m.bump(n.outputs[0],bol,.0012)); return m.m
def soch_shell(nom,a,b):
    m=M(nom); k=m.n('TexCoord').outputs['Object']; n=m.n('TexNoise',{'Vector':m.n('Mapping',{0:k,3:(1,.35,.25)}),'Scale':260.,'Detail':5.}); m.q(Base_Color=m.mix(m.ramp(n.outputs[0],(.35,(0,0,0)),(.7,(1,1,1))),(*a,1),(*b,1)),Roughness=.5,Normal=m.bump(n.outputs[0],1.,.004)); return m.m
# ---------- kesishgan umumiy qismlar
def asosiy(P,olib=()):
    """zirh() hammasini yasaydi; keraksizlari tashlanadi. olib: qoldiriladigan guruhlar"""
    nom=iter(('lam_gavda','lam_etak','lam_yelkaL','lam_yelkaR')); asl_l,asl_q=Z.lamellar,Z.qosh; joriy=[None]; n=[0]
    def q_(mat,p,f,uv=None,rang=None,w=None,sil=False,guruh=None):
        g=joriy[0] or guruh
        if g is None: g={'charm':'belbog','tilla':'oyna_t','polat':'oyna','girih':'oyna_g'}.get(mat,mat)
        if mat=='tilla' and guruh is None and joriy[0] is None and p[:,2].max()<.19: g='belbog_t'
        if g[:3]=='lam': mat={'polat':'plastina','ip':'plastina_ip','tilla':'plastina_t'}[mat]; g=g+{'plastina_ip':'_i','plastina_t':'_t'}.get(mat,'')
        if g=='shim': f=[t for t in f if p[list(t)][:,2].mean()>-.50]
        if g in olib or g[:-2] in olib: asl_q(mat,p,f,uv,rang,w,sil,g)
    def l_(*a,**k):
        joriy[0]=next(nom); n[0]+=1
        if joriy[0] in olib: asl_l(*a,**k)
        joriy[0]=None
    Z.lamellar,Z.qosh=l_,q_; G=Z.zirh(P); Z.lamellar,Z.qosh=asl_l,asl_q
    ft=G0['helper-tights']; iv=sorted({v for f in ft for v,_ in f}); mp={v:i for i,v in enumerate(iv)}; B.update(G=G,P=P,Tp=P[iv].copy(),Tf=[[mp[v] for v,_ in f] for f in ft],Tw=WW[iv],Tt=cKDTree(P[iv]),bv=BVHTree.FromPolygons([tuple(x) for x in P[:13380]],[[v for v,_ in f] for f in G0['body']])); return G
QB=[np.array(x) for x in((.172,-.01,.525),(.337,-.015,.338),(.458,-.185,.224))]
def qol_uv(p):
    """-> u (0 yelka,1 tirsak,2 bilak), burchak, o'q nuqtasi"""
    s=np.sign(p[:,0]); q=p*[1,1,1]; q[:,0]=abs(q[:,0]); R=None
    for i in(0,1):
        a,b=QB[i],QB[i+1]; d=b-a; L=d@d; t=((q-a)@d)/L; t=t.clip(-.4 if i==0 else 0,1 if i==0 else 1.3); c=a+t[:,None]*d; r=np.linalg.norm(q-c,axis=1)
        if R is None: R=[t+i,r,c]
        else: m=r<R[1]; R=[np.where(m,t+i,R[0]),np.where(m,r,R[1]),np.where(m[:,None],c,R[2])]
    v=q-R[2]; an=np.arctan2(v[:,1],v[:,2]*.7+v[:,0]*.7); c=R[2].copy(); c[:,0]*=s; return R[0],an,c
def tw(p): d,i=B['Tt'].query(p,k=4); w=1/(d+1e-4); return (B['Tw'][i]*w[...,None]).sum(1)/w.sum(1)[:,None]
def obj_ol(o,daraja=0):
    if daraja: m=o.modifiers.new('s','SUBSURF'); m.levels=m.render_levels=daraja
    dg=bpy.context.evaluated_depsgraph_get(); e=o.evaluated_get(dg); me=e.to_mesh(); n=len(me.vertices); p=np.zeros(n*3); me.vertices.foreach_get('co',p); N=np.zeros(n*3); me.vertex_normals.foreach_get('vector',N); f=[tuple(q.vertices) for q in me.polygons]; e.to_mesh_clear(); bpy.data.objects.remove(o); return p.reshape(-1,3),N.reshape(-1,3),f
def ton(mat,guruh,chiqish=.008,yeng=2.,keng=.0,ochiq=0.,past=.10,bur=1.,silliq=14,hosh=None,uvk=(1,1),yengsiz=False,bilak_keng=0.):
    """gavda va yeng bitta kiyim: silliqlangan tana ustidan, burmalari bilan. yeng 0..2 uzunligi; ochiq: old tomoni ochilishi (m)"""
    p=B['Tp'].copy(); arm=ss(.10,.9,B['Tw'][:,[WI[k] for k in('LeftArm','RightArm','LeftForeArm','RightForeArm')]].sum(1)); u,_,_=qol_uv(p); F=[f for f in B['Tf'] if p[f][:,2].mean()>past-.02 and (arm[f].mean()<.5 or u[f].mean()<yeng) and (not yengsiz or u[f].mean()<.10 or arm[f].mean()<.5)]
    bm=bmesh.new(); vs=[bm.verts.new(x) for x in p]; [bm.faces.new([vs[i] for i in f]) for f in F]; bmesh.ops.delete(bm,geom=[v for v in bm.verts if not v.link_faces],context='VERTS'); bm.verts.index_update(); ich=[v for v in bm.verts if not v.is_boundary]
    for _ in range(silliq): bmesh.ops.smooth_vert(bm,verts=ich,factor=.5,use_axis_x=True,use_axis_y=True,use_axis_z=True)
    bm.normal_update()
    for v in bm.verts:
        h=B['bv'].find_nearest(v.co); d=(v.co-h[0])@h[1]; t=chiqish+.010*min(1,max(0,(.5-abs(v.co.z-.3))*2)); v.co+=v.normal*max(0,t-d) if d<t else Vector((0,0,0))
    if ochiq:
        for s in(1,-1): g=bm.verts[:]+bm.edges[:]+bm.faces[:]; bmesh.ops.bisect_plane(bm,geom=g,plane_co=(s*ochiq,0,0),plane_no=(1,0,0))
        bmesh.ops.delete(bm,geom=[f for f in bm.faces if abs(f.calc_center_median().x)<ochiq and f.calc_center_median().y<-.02],context='FACES')
    me=bpy.data.meshes.new('x'); bm.to_mesh(me); bm.free(); o=bpy.data.objects.new('x',me); bpy.context.scene.collection.objects.link(o); p,N,f=obj_ol(o,2)
    u,an,c=qol_uv(p); a_=ss(.16,.24,abs(p[:,0])); th=np.arctan2(p[:,0],-p[:,1]-.01); z=p[:,2]; x=p[:,0]
    d=a_*(keng*ss(.1,1.,u)+bilak_keng*ss(.9,2.,u)**1.3) # yeng kengligi
    r=lambda v:1-np.abs(np.sin(v))**.7; eg=np.exp(-((u-1.02)/.30)**2); be=np.exp(-((u-1.85)/.28)**2); yl=np.exp(-((u-.15)/.3)**2)
    d+=bur*a_*(.0062*(eg*.9+be*1.1+.30)*(r(u*13+1.1*np.sin(an+.8)+.5*np.sin(an*2+x*8))-.45)+.0035*yl*(r(u*9+an*1.3)-.45))
    g=1-a_; d+=bur*g*(.0068*np.exp(-((z-.175)/.075)**2)*(r(th*11+1.4*np.sin(z*26+th*2))-.4)+.0042*ss(.50,.30,z)*(r(th*4.5+z*17*np.sign(x)+.8*np.sin(z*30))-.4)+.0035*np.exp(-((z-.44)/.06)**2)*(r(abs(x)*52+z*38)-.4))
    nn=nz(p-c); nn=nz(nn*a_[:,None]+N*(1-a_)[:,None]); p=p+nn*d[:,None]
    if bilak_keng: p[:,2]-=a_*ss(1.,2.,u)*bilak_keng*.9
    a_=a_*(not yengsiz); uv=np.c_[np.where(a_>.5,an*.16,th*.45/1.2)*3*uvk[0],np.where(a_>.5,u*.28,z-.8*np.maximum(0,abs(x)-.06)*ss(.42,.52,z))*4*uvk[1]]; W=tw(p); H=set()
    if hosh: m=(u>yeng-.20*(.6 if yeng<1.5 else 1))&(a_>.6); H={i for i,q in enumerate(f) if m[list(q)].all()}
    if H: hu=np.c_[an/np.pi*2,(u-yeng+.2)/.2]; qosh(hosh,p,[q for i,q in enumerate(f) if i in H],hu,None,W,True,guruh+'_h')
    qosh(mat,p,[q for i,q in enumerate(f) if i not in H],uv,None,W,True,guruh); return p,f
def gavda_r(z,a): # silliqlangan gavda radiusi (kiyim ustida)
    p=B['G'](np.asarray(z,float),np.asarray(a,float),0.); return p
def etak(mat,guruh,z0=.13,z1=-.50,rx=.285,ry=.258,qo=.006,burma=11,kuch=.085,ochiq=(.010,.035),hosh=None,hk=.075,uvk=(1,1),n=(56,230),orqa_=0.):
    """beldan etakkacha: burmali; ochiq (tepada, pastda) - old ochilishi, burchak ulushi; None - yopiq"""
    ns,na=n; s,a=np.meshgrid(np.linspace(0,1,ns),np.linspace(0,1,na,endpoint=ochiq is not None),indexing='ij'); s,a=s.ravel(),a.ravel()
    if ochiq: w=ochiq[0]+(ochiq[1]-ochiq[0])*s; a=w+(1-2*w)*a
    t=B['G'](np.full(len(s),min(z0,.53)),a,qo); an=a*2*np.pi; r=lambda v:1-np.abs(np.sin(v))**.75; k=1+kuch*s**.8*(np.cos(an*burma+1.3*np.sin(an*2)+.6*np.sin(s*4))*.75+.25*np.cos(an*(burma*2+1)+s*3)); q=np.stack([np.sin(an)*rx*k,-np.cos(an)*ry*k+.0,0*s],-1); m=(s**.72)[:,None]; o=t*(1-m)+q*m; o[:,2]=z0+(z1-z0)*s+orqa_*s*(np.cos(an)*.5+.5)
    o[:,:2]*=(1+.022*np.exp(-((s-.05)/.07)**2)*(r(an*13+.7*np.sin(an*5))-.5))[:,None]
    sz=np.clip((.115-o[:,2])/.475,0,1); W=np.array([B_etv(x,y,c) for x,y,c in zip(sz,a,o)]); f=tor(ns,na,ochiq is None); uv=np.c_[a*5*uvk[0],s*abs(z1-z0)*3.6*uvk[1]]; H=set()
    if hosh:
        ed=.022*.28/rx; A=a.reshape(ns,na); Sx=s.reshape(ns,na); cheti=np.zeros((ns,na),bool)
        if ochiq: wz=(ochiq[0]+(ochiq[1]-ochiq[0])*Sx); cheti=(np.minimum(A-wz,1-wz-A)<ed)
        past_=Sx>1-hk; M_=(cheti|past_).ravel(); H={i for i,q in enumerate(f) if M_[list(q)].all()}; c_=cheti.ravel(); hu=np.where(c_[:,None]&~past_.ravel()[:,None],np.c_[s*abs(z1-z0)*9,np.minimum(a,1-a)/ed],np.c_[a*9,(s-1+hk)/hk]); qosh(hosh,o,[q for i,q in enumerate(f) if i in H],hu,None,W,True,guruh+'_h')
    qosh(mat,o,[q for i,q in enumerate(f) if i not in H],uv,None,W,True,guruh); return o
def B_etv(s,a,c): w=np.zeros(len(SUY)); d=ss(0,.62,s)*.86; l=ss(-.11,.11,c[0]); w[WI['LeftUpLeg']]=d*l; w[WI['RightUpLeg']]=d*(1-l); w[WI['Hips']]=1-d; return w
def tasma(mat,guruh,Z_,A_,en=.022,qo=.014,qal=.004,uvk=8.,w=None):
    """gavda yuzasidagi tasma: markaz chizig'i (z, burchak) nuqtalar bo'ylab"""
    n=70; t=np.linspace(0,1,n); z=np.interp(t,np.linspace(0,1,len(Z_)),Z_); a=np.interp(t,np.linspace(0,1,len(A_)),A_); z=gaussian_filter1d(z,3,mode='nearest'); a=gaussian_filter1d(a,3,mode='nearest'); G=B['G']; c=G(z,a,qo); u=nz(np.gradient(c,axis=0)); nr=nz(np.stack([np.sin(a*2*np.pi),-np.cos(a*2*np.pi),0*a],-1)); y=nz(np.cross(u,nr)); nr=np.cross(y,u); P_=[]; pr=[(-1,-1.),(-1,.6),(-.85,1),(.85,1),(1,.6),(1,-1.)]
    for b,h in pr: P_.append(c+y*(b*en/2)+nr*(h*qal))
    p=np.concatenate(P_); qosh(mat,p,[q[::-1] for q in tor(len(pr),n,False)],np.c_[np.tile(t*uvk*np.linalg.norm(np.diff(c,axis=0),axis=1).sum()*1.,len(pr)),np.repeat([0,.05,.1,.9,.95,1],n)],None,w(p) if w else None,True,guruh)
def yoqa(mat,guruh,bal=.030,qal=.012,oldi=0.,kat=1.,keng=1.,orqa=0.):
    """bo'yin atrofidagi tik yoqa; oldi - old ochilishi (burchak ulushi)"""
    nk=100; a=np.linspace(oldi,1-oldi,nk,endpoint=oldi>0); qn=a*2*np.pi; kol=WW[:,[WI[k] for k in SUY if re.search('Arm|Hand|Finger|Thumb',k)]].sum(1); P=B['P']; bo=[f for f in ([v for v,_ in f] for f in G0['body']) if P[f][:,2].min()>.50 and kol[f].max()<.3]; pk=[]; pr=((bal,.002),(bal+.002,qal*.6),(bal-.004,qal),(0,qal+.004),(-.03,qal+.008),(-.050,qal+.006),(-.058,0))
    for dz,k in pr:
        z=.582+.026*(1-np.cos(qn))*.5+dz; r=nur_sirt(P,bo,np.stack([0*qn,0*qn-.018,z],1),nz(np.stack([np.sin(qn),-np.cos(qn),0*qn],-1))); r=gaussian_filter1d(np.where(np.isnan(r),np.nanmedian(r),np.minimum(r,.105)),3,mode='nearest' if oldi else 'wrap'); pk.append(np.stack([np.sin(qn)*(r*keng+k),-np.cos(qn)*(r*keng+k)-.018+orqa*(1-np.cos(qn)),z],-1))
    p=np.concatenate(pk); qosh(mat,p,tor(len(pr),nk,not oldi),np.c_[np.tile(a*4*kat,len(pr)),np.repeat(np.linspace(0,1,len(pr)),nk)*kat],None,None,True,guruh)
def belbog(mat,guruh,zb=.125,qo=.020,en=.034,tugun=True,osma=.26):
    """o'ralgan mato belbog', oldida tuguni va ikki uchi"""
    n,k=220,22; a=np.arange(n)/n; c=np.linspace(0,2*np.pi,k,endpoint=False); P_=[]
    for x in c: y=np.cos(x); z=np.sin(x); b=.0032*np.cos(x*5+a*2*np.pi*3+np.sin(a*40)*.5); P_.append(B['G'](np.full(n,zb),a,qo+(y*.014+b))+np.stack([0*a,0*a,z*en+.006*np.sin(a*2*np.pi+1)],-1))
    p=np.concatenate(P_); w=bir_w(len(p),Hips=.55,LowerBack=.45); f=tor(k,n)+[((k-1)*n+b,(k-1)*n+(b+1)%n,(b+1)%n,b) for b in range(n)]; qosh(mat,p,f,np.c_[np.tile(a*9,k),np.repeat(c/6.28,n)],None,w,True,guruh)
    if not tugun: return
    o=B['G'](np.array([zb]),np.array([.045]),qo+.018)[0]; p,f=aylan([(.0001,.021),(.014,.019),(.024,.008),(.025,-.006),(.016,-.016),(.0001,-.018)],20,5,.18); p=orna(p*[1,1.15,1],o,np.array([.25,-1,0]),np.array([0,0,1.])); qosh(mat,p,f,p[:,[0,2]]*9,None,bir_w(len(p),Hips=1),True,guruh)
    for dx,L,eg in((.012,osma,.03),(-.014,osma*.78,-.045)):
        m=26; s=np.linspace(0,1,m); x=np.linspace(-1,1,13); X_,S_=np.meshgrid(x,s); en_=.012+.024*ss(0,.5,S_); g=o+[dx,-.006,-.01]; e=B['Et'] if 'Et' in B else None; q=np.stack([g[0]+eg*S_+X_*en_,g[1]-.022*S_**.8-.040*S_-.005*np.cos(X_*9+S_*3),g[2]-L*S_],-1).reshape(-1,3); ff=tor(m,13,False); qs=q+[0,.004,0]; W=np.array([B_etv(np.clip((.115-c[2])/.475,0,1),0,c) for c in q]); qosh(mat,np.r_[q,qs],ff+[tuple(i+len(q) for i in t[::-1]) for t in ff],np.tile(np.c_[X_.ravel()*.35,S_.ravel()*1.6],(2,1)),None,np.r_[W,W],True,guruh)
def halqa(R,c,ax,e1,mat,guruh,w,r=.005,n=40,k=10,yassi=1.): # halqa: markaz c, o'q ax
    ax=nz(np.array(ax,float)); e1=nz(np.cross(ax,np.cross(e1,ax))); e2=np.cross(ax,e1); a=np.arange(n)*2*np.pi/n; p=np.concatenate([np.array(c)+(R+r*np.cos(x))*(np.cos(a)[:,None]*e1+np.sin(a)[:,None]*e2)+ax*r*yassi*np.sin(x) for x in np.linspace(0,2*np.pi,k,endpoint=False)]); f=tor(k,n)+[((k-1)*n+b,(k-1)*n+(b+1)%n,(b+1)%n,b) for b in range(n)]; qosh(mat,p,[q[::-1] for q in f],np.c_[np.tile(a,k),np.repeat(np.arange(k)/k,n)],None,w(len(p)) if callable(w) else w,True,guruh)
# ---------- bosh kiyimlar
HB=np.array([0,-.026,.781]); kg=lambda p,a=.103,b=.126:p*[a/.11,b/.11,1]+HB
def silliq_pr(pr,n=56):
    from scipy.interpolate import PchipInterpolator as PC; q=np.array(pr,float); t=np.linspace(0,1,len(q)); d=np.r_[0,np.cumsum(np.hypot(*np.diff(q,axis=0).T))]; d/=d[-1]; x=np.linspace(0,1,n); return np.c_[PC(d,q[:,0])(x),PC(d,q[:,1])(x)],x
def bosh_jism(mat,guruh,pr,n=160,yiv=0,yk=0.,bur=0.,uvk=(4,3),shov=0.,surish=(0,0,0),o=(.103,.126)):
    q,x=silliq_pr(pr); a=np.arange(n)*2*np.pi/n; X=[]
    for (r,z),t in zip(q,x):
        kk=1+(yk*ss(0,.12,t)*ss(1,.8,t)*(np.abs(np.cos((a+bur*t)*yiv/2))**.7-1) if yiv else 0); rr=r*kk
        if shov: rr=rr+shov*(np.sin(a*9+z*90)+np.sin(a*17-z*140+2)+np.sin(a*31+z*60))/3*min(1,r/.03)
        X.append(np.stack([rr*np.sin(a),-rr*np.cos(a),np.full(n,z)],-1))
    p=kg(np.concatenate(X),*o)+np.array(surish); qosh(mat,p,tor(len(q),n),np.c_[np.tile(a/6.2832*uvk[0],len(q)),np.repeat(x*uvk[1],n)],None,bosh_w(len(p)),True,guruh)
def salla(mat,kulox=None,r=.118,bal=.085,qalin=.030,orama=9,z0=.000,bur_=.16,gumbaz=.155,jiga=False,dum=False,seed=1):
    """salla: har o'rama alohida burmali tasma, oldida kesishadi"""
    g=np.random.default_rng(seed); bosh_jism(kulox or mat,'salla_k',[(.100,.0),(.108,.03),(.104,.07),(.090,.110),(.062,gumbaz*.90),(.030,gumbaz),(.0005,gumbaz+.003)],96,12 if kulox else 0,.05,uvk=(6,2)); n,k=200,18; a=np.arange(n)*2*np.pi/n
    for i in range(orama):
        t=i/(orama-1); s=1 if i%2 else -1; R=r+qalin*.55*np.sin(np.pi*min(1,.18+t*.82))-.012*t**2; zc=z0+bal*t; eg=s*bur_*(.55+.45*np.sin(t*3)); h=bal/orama*1.25+.007; w_=qalin*.62; c=np.linspace(0,2*np.pi,k,endpoint=False); f0=g.uniform(0,6); X=[]
        for x in c: e=1+.11*np.cos(x*6+a*2+f0)+.06*np.cos(x*9-a*3); rr=R+w_*np.cos(x)*e+.0025*np.sin(a*7+f0); X.append(np.stack([rr*np.sin(a),-rr*np.cos(a),zc+h*np.sin(x)*e+eg*.095*np.sin(a+.25*s)+.010*np.cos(a)*(1-t)],-1))
        p=kg(np.concatenate(X)); qosh(mat,p,tor(k,n)+[((k-1)*n+b,(k-1)*n+(b+1)%n,(b+1)%n,b) for b in range(n)],np.c_[np.tile(a*1.2,k),np.repeat(c*.3,n)],None,bosh_w(len(p)),True,'salla')
    if dum: # orqaga osilgan uchi
        m=30; s=np.linspace(0,1,m); x=np.linspace(-1,1,13); X_,S_=np.meshgrid(x,s); o=kg(np.array([[0,r+qalin*.3,z0+.02]]))[0]; q=np.stack([o[0]+X_*(.020+.020*S_)+.02*S_,o[1]+.014+.052*np.sin(S_*2.2)+.004*np.cos(X_*8),o[2]-.27*S_],-1).reshape(-1,3); ff=tor(m,13,False); W=bosh_w(len(q))*(1-S_.ravel()**.8)[:,None]+bir_w(len(q),Spine1=1)*(S_.ravel()**.8)[:,None]; qosh(mat,np.r_[q,q+[0,-.004,0]],[t[::-1] for t in ff]+[tuple(i+len(q) for i in t) for t in ff],None,None,np.r_[W,W],True,'salla')
    if jiga: jigha(kg(np.array([[0,-(r+qalin*.95),z0+bal*.55]]))[0])
def jigha(o,bal=.15,pat='pat'):
    """jig'a: tilla qadoq va patlar"""
    p,f=aylan([(.0001,.010),(.010,.009),(.016,.004),(.018,0)],24); qosh('tilla',orna(p*[1,1.35,1],o,np.array([0,-1,.15]),np.array([0,0,1.])),f,None,1.,bosh_w(len(p)),True,'jiga'); p,f=aylan([(.0001,.008),(.006,.006),(.008,0)],16); qosh('yoqut',orna(p*[1,1.3,1],o+[0,-.008,0],np.array([0,-1,.15]),np.array([0,0,1.])),f,None,1.,bosh_w(len(p)),True,'jiga')
    for j,(x,L,e) in enumerate(((0,1.,.0),(.16,.86,.3),(-.16,.86,-.3),(.3,.7,.6),(-.3,.7,-.6))): # pat: egilgan yassi barg, ikki yuzi
        m=24; s=np.linspace(0,1,m); w=.013*np.sin(np.pi*s**.6)**.7+.0012; y=np.stack([o[0]+x*bal*L*s*.55,o[1]-.004+.055*s**2.2,o[2]+.008+bal*L*(s-.18*s**2)],-1); y[:,2]-=.03*L*s**4; q=[]
        for b in(-1,-.4,.4,1): q.append(y+np.c_[w*b,-.002-.005*(1-abs(b))*np.ones(m)+.0012*np.sin(s*40)*abs(b),0*w])
        q=np.concatenate(q); ff=tor(4,m,False); qosh(pat,np.r_[q,q+[0,.005,0]],ff+[tuple(i+len(q) for i in t[::-1]) for t in ff],None,rn.uniform(.85,1.1),bosh_w(2*len(q)),True,'pat')
def telpak(mat,tepa=None,r=.116,bal=.060,qalin=.030,cho=.165,uchli=False):
    """mo'yna qalpoq: qalin yumshoq chekka va tepasi"""
    n,k=170,26; a=np.arange(n)*2*np.pi/n; c=np.linspace(0,2*np.pi,k,endpoint=False); X=[]
    for x in c: sh=.0045*(np.sin(a*13+x*4)+np.sin(a*29-x*6+1)+np.sin(a*47+x*9)+np.sin(a*71)) ; rr=r+(qalin*.62+sh)*np.cos(x); X.append(np.stack([rr*np.sin(a),-rr*np.cos(a),bal*.45+(bal*.62+sh)*np.sin(x)+.012*np.cos(a)],-1))
    p=kg(np.concatenate(X)); qosh(mat,p,tor(k,n)+[((k-1)*n+b,(k-1)*n+(b+1)%n,(b+1)%n,b) for b in range(n)],None,None,bosh_w(len(p)),True,'telpak')
    pr=[(.108,.03),(.108,.07),(.095,.105),(.070,.130),(.040,cho-.012),(.012,cho),(.0005,cho+.001)] if not uchli else [(.108,.03),(.104,.075),(.085,.120),(.058,.160),(.032,.195),(.012,.222),(.0005,.230)]
    bosh_jism(tepa or mat,'telpak_t',pr,140,8 if uchli else (6 if tepa else 0),.06,uvk=(6,2),shov=0 if tepa else .0035)
    if uchli: p,f=aylan([(.0001,.012),(.008,.009),(.011,0),(.008,-.008),(.0001,-.011)],16); qosh('tilla',p+kg(np.array([[0,0,.234]]))[0],f,None,1.,bosh_w(len(p)),True,'telpak_u')
def dubulga(tur=0,burun=True):
    """jangchi dubulg'alari: 0 uchli silliq, 1 yivli baland, 2 burama yivli (sarkarda)"""
    pr={0:[(.113,0),(.1135,.03),(.110,.065),(.098,.097),(.075,.124),(.045,.146),(.020,.165),(.008,.185),(.004,.215),(.0006,.232)],1:[(.113,0),(.114,.035),(.113,.07),(.104,.105),(.084,.138),(.054,.168),(.026,.196),(.010,.222),(.005,.262),(.0006,.285)],2:[(.113,0),(.117,.03),(.121,.065),(.117,.10),(.100,.135),(.070,.165),(.036,.190),(.013,.212),(.006,.245),(.0006,.262)]}[tur]
    bosh_jism('polat','dubulga',pr,200,{0:0,1:18,2:28}[tur],{0:0,1:.055,2:.06}[tur],{0:0,1:0,2:.9}[tur]); w=bosh_w
    def h(pr_,mat,uvk=4.,n=132): p,f=aylan(pr_,n); qosh(mat,kg(p),f,np.c_[np.tile(np.arange(n)/n*uvk,len(pr_)),np.repeat(np.linspace(0,1,len(pr_)),n)],1.,w(len(p)),True,'dubulga_h')
    to=lambda r,z,k:[(r+k*np.cos(x),z+k*np.sin(x)) for x in np.linspace(0,2*np.pi,9)]; h([(.1150,-.002),(.1185,.002),(.1190,.016),(.1185,.034),(.1155,.038)],'islimiy' if tur else 'polat2',3); h(to(.117,.037,.0032),'tilla' if tur else 'polat2')
    if tur<2 and burun: # burun to'sig'i
        s=np.linspace(0,1,14); x=np.array([-1,-.6,0,.6,1]); q=np.concatenate([np.stack([x*(.0095+.006*ss(.7,1,t)*(1-ss(.94,1,t)*.8)),-.1275*1.0-.0+.0*x-.012*np.sin(t*1.4)-.0035*(1-abs(x)),np.full(5,.045-.080*t)],-1) for t in s])+[0,HB[1]-.006,HB[2]]; f=tor(14,5,False); qosh('polat',np.r_[q,q+[0,.004,0]],f+[tuple(i+len(q) for i in t[::-1]) for t in f],None,1.05,w(2*len(q)),True,'dubulga_b')
def romol(mat,guruh='romol',uzun=0.,yuz=.105,z1=.505,hosh=None,bur=1.):
    """ayollar ro'moli: boshdan yelkagacha, yuzi ochiq; uzun - orqadan yana tushishi"""
    P=B['P']; Ft=[[v for v,_ in f] for f in G0['body']]; kol=WW[:,[WI[k] for k in SUY if re.search('Arm|Hand|Finger|Thumb',k)]].sum(1); bo=[f for f in Ft if P[f][:,2].min()>.42 and kol[f].max()<.55]; ns,na=78,170; TZ=P[:13380,2].max(); zt=np.r_[np.linspace(TZ+.006,.60,48),np.linspace(.594,z1,30)]; G_=[]; A_=[]
    for z in zt:
        w=yuz*np.sqrt(np.clip(1-((z-.700)/(.108 if z>.7 else .098))**2,0,1)); a=np.linspace(w,1-w,na); q=a*2*np.pi; cy=-.030+.022*ss(.72,.6,z); r=nur_sirt(P,bo,np.stack([0*q,0*q+cy,np.full(na,min(z,TZ-.022))],1),np.stack([np.sin(q),-np.cos(q),0*q],-1)); r=np.where(np.isnan(r),np.nanmedian(r),r); r=np.minimum(r,.19)
        if z>TZ-.022: r=r*np.sqrt(max(0,(TZ+.0075-z)/.0295))
        G_.append(r); A_.append((a,cy))
    R=np.array(G_); i0=np.argmin(abs(zt-.80)); R[i0:]=np.maximum(R[i0:],.90*np.maximum.accumulate(R[i0:],0)) ; R=gaussian_filter(R,(2.2,4),mode='nearest')+.011; X=[]
    for i,z in enumerate(zt):
        a,cy=A_[i]; q=a*2*np.pi; t=ss(.80,.52,z); b=bur*t*(.007*np.sin(q*8+z*25)+.005*np.sin(q*15-z*40)+.004*np.sin(z*95+q*2)*ss(.3,.05,np.minimum(a,1-a))); X.append(np.stack([np.sin(q)*(R[i]+b),-np.cos(q)*(R[i]+b)+cy,np.full(na,z)+.010*np.cos(q)*ss(.9,.84,z)*0],-1))
    p=np.concatenate(X); z=p[:,2]; wz=ss(.68,.56,z)[:,None]; W=bosh_w(len(p))*(1-wz)+Z.WT_[Z.TR_.query(p,k=10)[1]].mean(1)*wz; f=tor(ns,na,False); aa=np.concatenate([a for a,_ in A_]); uv=np.c_[aa*6,z*7]; e=np.minimum(aa-np.repeat([a[0] for a,_ in A_],na),np.repeat([a[-1] for a,_ in A_],na)-aa)<.016; H={i for i,q in enumerate(f) if hosh and e[list(q)].all() and z[q[0]]<.84}
    qosh(mat,p,[q for i,q in enumerate(f) if i not in H],uv,None,W,True,guruh)
    if H: qosh(hosh,p,[q for i,q in enumerate(f) if i in H],np.c_[z*14,aa*20],None,W,True,guruh+'_h')
    if uzun: # orqa va yon qanoti
        m,n=54,90; s,a=np.meshgrid(np.linspace(0,1,m),np.linspace(-1,1,n),indexing='ij'); x=a*(.135+.085*ss(0,.25,s)+.03*s); y=.105+.02*s-.030*abs(a)**2.5-.02*(1-ss(0,.12,s))+.012*np.sin(a*15+s*3)*ss(.05,.5,s); q=np.stack([x,y,.66-uzun*s],-1).reshape(-1,3); h=s.ravel(); W=bosh_w(len(q))*(1-ss(0,.18,h))[:,None]+bir_w(len(q),Spine1=1)*(ss(0,.18,h)*(1-ss(.35,.9,h)*.8))[:,None]+bir_w(len(q),Hips=1)*(ss(0,.18,h)*ss(.35,.9,h)*.8)[:,None]; f=tor(m,n,False); qosh(mat,np.r_[q,q+[0,-.004,0]],[t[::-1] for t in f]+[tuple(i+len(q) for i in t) for t in f],np.tile(np.c_[a.ravel()*3,h*5],(2,1)),None,np.r_[W,W],True,guruh+'_u')
def soch_qalpoq(mat='soch_q',qal=.006,cheti=.775,orqa=.66):
    """kalta soch: bosh terisi ustidagi qobiq"""
    from soch import PR; P=B['P']; F=[[v for v,_ in f] for f in G0['body'] if all(PR[v,2]>.64 and abs(PR[v,0])<.1 for v,_ in f)]; c=np.array([PR[f].mean(0) for f in F]); x,y,z=abs(c[:,0]),c[:,1],c[:,2]; q=(z>cheti+.9*np.maximum(0,-.055-y)*0+.06*ss(-.05,-.10,y))|((y>-.045)&(z>orqa+.03*ss(.02,-.04,y))&~((x>.066)&(z<.765)&(y<.022))); F=[f for f,k in zip(F,q) if k]; iv=sorted({v for f in F for v in f}); mp={v:i for i,v in enumerate(iv)}; me=bpy.data.meshes.new('x'); me.from_pydata([tuple(x) for x in P[iv]],[],[[mp[v] for v in f] for f in F]); o=bpy.data.objects.new('x',me); bpy.context.scene.collection.objects.link(o); p,N,f=obj_ol(o,2); ch=np.zeros(len(p)); qir={}
    for t in f:
        for i in range(len(t)): e=tuple(sorted((t[i],t[(i+1)%len(t)]))); qir[e]=qir.get(e,0)+1
    bd=np.array(sorted({v for e,k in qir.items() if k==1 for v in e})); d=cKDTree(p[bd]).query(p)[0]; p=p+N*(qal*ss(0,.016,d)*(1+.25*np.sin(p[:,0]*300+p[:,1]*90)*np.sin(p[:,1]*210))+.0006)[:,None]; qosh(mat,p,f,None,None,bosh_w(len(p)),True,'soch_q')
# ---------- plash
def plash_(mat,hosh=None,keng=1.,pastda=-1.27,yoqa_=True):
    a=np.linspace(-1,1,61); s=np.linspace(0,1,61); kx,ky=np.meshgrid(a,s); zs=.849; x=kx*(.25+.075*ss(0,.3,ky)+.045*ss(.5,1,ky))*keng; zc=.09+.168*np.maximum(ky,1e-4)**.62; y=zc-(zc-.015-.125*ky)*(np.abs(kx)+1e-4)**2.2+.016*ss(.1,.6,ky)*np.cos(kx*17+ky*2); p=np.stack([-x,y,1.42+pastda*ky-zs],-1).reshape(-1,3); f=tor(61,61,False); hm=lambda q:hosh and (abs(kx.ravel()[q[0]]+1/60)>.915 or ky.ravel()[q[0]]>.945); u=np.c_[kx.ravel(),ky.ravel()*1.6]; w=np.zeros((len(p),len(SUY))); qosh(mat,p,[q for q in f if not hm(q)],u*3,None,w,True,'plash')
    if hosh: e=np.abs(kx).ravel()>.90; uh=np.where(e[:,None],np.c_[ky.ravel()*6,(1-np.abs(kx).ravel())/.085],np.c_[kx.ravel()*3,(ky.ravel()-.945)/.055]); qosh(hosh,p,[q for q in f if hm(q)],uh,None,w,True,'plash_h')
def moyna_yoqa(mat='moyna',q0=.085,R0=.030,keng=1.):
    n=100; q=np.linspace(q0,1-q0,n); an=q*2*np.pi; P=B['P']; Fb=[[v for v,_ in f] for f in G0['body'] if P[[v for v,_ in f]][:,2].min()>.25 and abs(P[[v for v,_ in f]][:,0]).max()<.23]; old=np.cos(an); mk=np.stack([0*an,0*an-.012,0*an+.500],1); d=nz(np.stack([np.sin(an)*1.25,-np.cos(an),.34*(1-old)+.52*np.sin(an)**2-.30*np.maximum(old,0)],-1)); r=nur_sirt(P,Fb,mk,d); r=gaussian_filter1d(np.where(np.isnan(r),np.nanmedian(r),r),3); o=mk+d*(r+.026)[:,None]; t=nz(np.gradient(o,axis=0)); e1=nz(np.cross(t,d)); e2=np.cross(t,e1); c=np.linspace(0,2*np.pi,18,endpoint=False); R=R0*np.minimum(1,np.minimum(np.arange(n),n-1-np.arange(n))/5+.15); i=np.arange(n)
    p=np.concatenate([o+R[:,None]*(1.45*keng*np.cos(x)*e1+.72*np.sin(x)*e2)*(1+.07*np.sin(i*1.7+x*3)+.06*np.sin(i*2.9-x*5))[:,None] for x in c]); qosh(mat,p,tor(18,n,False)+[(17*n+b,17*n+b+1,b+1,b) for b in range(n-1)],None,None,None,True,'moyna')
def plash_yoqa(mat,hosh): # yelkadagi mato yig'ini: plashning o'zi bilan bir xil rang
    moyna_yoqa(mat,.055,.026,1.25)
