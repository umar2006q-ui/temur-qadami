# Temurning zirhi: har plastinka alohida jism. Hammasi tana tinch holatida (A) yasaladi, vazni yaqin tanadan olinadi
from asos import *
from mathutils.bvhtree import BVHTree
from mathutils import Vector
from scipy.ndimage import gaussian_filter,gaussian_filter1d
from scipy.spatial import cKDTree
rn=np.random.default_rng(4); nz=lambda a:a/(np.linalg.norm(a,axis=-1,keepdims=True)+1e-12); ss=lambda a,b,v:(lambda t:t*t*(3-2*t))(np.clip((np.asarray(v,float)-a)/(b-a),0,1))
WJ=json.load(open(D+'rigs/standard/weights.cmu_mb.json'))['weights']; SUY=list(WJ); WW=np.zeros((len(V0),len(SUY)))
for i,k in enumerate(SUY):
    for v,w in WJ[k]: WW[v,i]=w
WW/=np.maximum(WW.sum(1,keepdims=True),1e-9); WI={k:i for i,k in enumerate(SUY)}
# ---------- materiallar
def metall(nom,rang,ruh=.28,iflos=.5,bolg=.5,naqsh=None,tilla=(.83,.56,.22,1),kattalik=(1,1)):
    m=M(nom); k=m.n('TexCoord'); ob=k.outputs['Object']; a=m.n('TexNoise',{'Vector':ob,'Scale':55.,'Detail':7.}); b=m.n('TexNoise',{'Vector':ob,'Scale':420.,'Detail':3.}); cz=m.n('TexNoise',{'Vector':m.n('Mapping',{0:ob,3:(1,1,.06)}),'Scale':900.,'Detail':2.})
    at=m.n('Attribute',attribute_name='rang'); c=m.mix(1.,rang,at.outputs[0],'MULTIPLY'); r=m.ramp(a.outputs[0],(.3,(ruh*.85,)*3),(.72,(min(1,ruh*1.4),)*3)); r=m.math('ADD',r,m.math('MULTIPLY',m.math('SUBTRACT',cz.outputs[0],.5),.22)); mt=1.
    ao=m.n('AmbientOcclusion',{'Distance':.012},samples=6); dk=m.ramp(ao.outputs['AO'],(.35,(1,1,1)),(.9,(0,0,0))); h=m.math('ADD',m.math('MULTIPLY',a.outputs[0],bolg),m.math('MULTIPLY',cz.outputs[0],.06))
    if naqsh:
        t=m.n('TexImage',{0:m.n('Mapping',{0:k.outputs['UV'],3:(*kattalik,1)})},image=rasm(S+'naqsh/'+naqsh,False)); c=m.mix(t.outputs[0],c,tilla); r=m.math('SUBTRACT',r,m.math('MULTIPLY',t.outputs[0],.08)); h=m.math('ADD',h,m.math('MULTIPLY',t.outputs[0],.7))
    c=m.mix(m.math('MULTIPLY',dk,iflos),c,(.018,.013,.010,1)); m.q(Base_Color=c,Metallic=m.math('SUBTRACT',1.,m.math('MULTIPLY',dk,iflos*.7)),Roughness=m.math('ADD',r,m.math('MULTIPLY',dk,.3)),Normal=m.bump(h,.35,.0016)); return m.m
def mato(nom,rang,gul=None,tilla=(.72,.46,.15,1),kat=(1,1),ruh=.62,metal=.75,tuk=.35,toq=1400.):
    m=M(nom); k=m.n('TexCoord'); uv=k.outputs['UV']; a=m.n('TexNoise',{'Vector':k.outputs['Object'],'Scale':9.,'Detail':5.}); c=m.mix(m.ramp(a.outputs[0],(.3,(0,0,0)),(.75,(.5,)*3)),rang,tuple(x*.45 for x in rang[:3])+(1,)); u=m.n('Mapping',{0:uv,3:(*kat,1)})
    w1=m.n('TexWave',{0:k.outputs['Object'],'Scale':toq/6.3,'Distortion':.6},bands_direction='X'); w2=m.n('TexWave',{0:k.outputs['Object'],'Scale':toq/6.3,'Distortion':.6},bands_direction='Z'); h=m.math('MULTIPLY',m.math('ADD',w1.outputs[0],w2.outputs[0]),.10); mm=0.; r=ruh
    if gul:
        t=m.n('TexImage',{0:u},image=rasm(S+'naqsh/'+gul,False)); ey=m.ramp(m.n('TexNoise',{'Vector':k.outputs['Object'],'Scale':60.,'Detail':4.}).outputs[0],(.30,(.25,)*3),(.55,(1,1,1))); q=m.math('MULTIPLY',t.outputs[0],ey); c=m.mix(q,c,tilla); mm=m.math('MULTIPLY',q,metal); r=m.math('SUBTRACT',ruh,m.math('MULTIPLY',q,.27)); h=m.math('ADD',h,m.math('MULTIPLY',t.outputs[0],.5))
    ao=m.n('AmbientOcclusion',{'Distance':.03},samples=4); c=m.mix(m.ramp(ao.outputs['AO'],(.2,(.65,)*3),(.8,(0,0,0))),c,(.008,.006,.005,1))
    m.q(Base_Color=c,Metallic=mm,Roughness=r,Sheen_Weight=tuk,Sheen_Roughness=.45,Normal=m.bump(h,.45,.0008)); m.p.inputs['Sheen Tint'].default_value=tuple(min(1,x*1.6+.06) for x in rang[:3])+(1,); return m.m
def charm(nom,rang,ruh=.48):
    m=M(nom); k=m.n('TexCoord').outputs['Object']; v=m.n('TexVoronoi',{'Vector':k,'Scale':420.}); a=m.n('TexNoise',{'Vector':k,'Scale':22.,'Detail':7.}); m.q(Base_Color=m.mix(m.ramp(a.outputs[0],(.35,(0,0,0)),(.7,(1,1,1))),rang,tuple(x*.4 for x in rang[:3])+(1,)),Roughness=m.math('ADD',ruh-.12,m.math('MULTIPLY',a.outputs[0],.28)),Normal=m.bump(m.math('ADD',m.math('MULTIPLY',v.outputs[0],.4),a.outputs[0]),.5,.0012)); return m.m
def zanjir_mat():
    m=M('zanjir'); k=m.n('TexCoord'); u=m.n('Mapping',{0:k.outputs['UV'],3:(1,1,1)}); t=m.n('TexImage',{0:u},image=rasm(S+'naqsh/zanjir.png',False)); a=m.n('TexNoise',{'Vector':k.outputs['Object'],'Scale':40.,'Detail':4.})
    m.q(Base_Color=m.mix(a.outputs[0],(.30,.30,.31,1),(.55,.53,.50,1)),Metallic=1.,Roughness=.33,Normal=m.bump(t.outputs[0],.9,.0012),Alpha=m.ramp(t.outputs[0],(.10,(0,0,0)),(.25,(1,1,1)))); return m.m
MAT={}
def matlar():
    MAT.update(polat=metall('polat',(.50,.51,.53,1),.25,.85),polat2=metall('polat2',(.34,.35,.37,1),.3,.8),tilla=metall('tilla',(.86,.56,.21,1),.24,.8,.8),girih=metall('girih',(.10,.11,.13,1),.3,.6,.4,'girih.png'),islimiy=metall('islimiy',(.13,.14,.16,1),.3,.6,.4,'islimiy.png'),
     zarbof=mato('zarbof',(.006,.020,.085,1),'zarbof.png',kat=(1,1)),hoshiya=mato('hoshiya',(.20,.012,.012,1),'islimiy.png',kat=(1,1)),qizil=mato('qizil',(.30,.012,.014,1),tuk=.6),astar=mato('astar',(.10,.03,.015,1)),ip=mato('ip',(.32,.02,.015,1),tuk=.2),shim=mato('shim',(.05,.035,.03,1)),charm=charm('charm',(.095,.038,.016,1)),etik=charm('etik',(.13,.045,.016,1),.5),zanjir=zanjir_mat())
# ---------- yig'uvchi: material bo'yicha bitta setka
Q={}
def qosh(mat,p,f,uv=None,rang=None,w=None,sil=False,guruh=None):
    """p (n,3), f ko'pburchaklar, uv (n,2), w (n,suyak) yoki None (yaqin tanadan)"""
    g=Q.setdefault((mat,guruh),dict(p=[],f=[],uv=[],r=[],w=[],s=[],n=0)); n=len(p); g['f']+=[tuple(int(i)+g['n'] for i in q) for q in f]; g['n']+=n; g['p'].append(p); g['uv'].append(np.zeros((n,2)) if uv is None else uv); g['r'].append(np.ones((n,3))*(1 if rang is None else rang)); g['w'].append(w); g['s']+=[sil]*len(f)
def tugat(TR,WT):
    O=[]
    for (mat,gr),g in Q.items():
        o=setka(gr or mat,np.concatenate(g['p']),g['f'],None,MAT[mat]); me=o.data; uv=np.concatenate(g['uv']); li=np.zeros(len(me.loops),int); me.loops.foreach_get('vertex_index',li); me.uv_layers.new().data.foreach_set('uv',uv[li].ravel()); a=me.color_attributes.new('rang','FLOAT_COLOR','POINT'); r=np.concatenate(g['r']); a.data.foreach_set('color',np.c_[r,np.ones(len(r))].ravel()); me.polygons.foreach_set('use_smooth',g['s'])
        W=np.concatenate([WT[TR.query(p,k=4)[1]].mean(1) if w is None else w for p,w in zip(g['p'],g['w'])]); o['W']=0; O.append((o,W))
    return O
def tor(r,k,yop=True): return [(a*k+b,a*k+(b+1)%k,(a+1)*k+(b+1)%k,(a+1)*k+b) for a in range(r-1) for b in range(k if yop else k-1)]
def aylan(pr,n=64,yiv=0,yk=0.):
    """aylanma jism: pr [(r,z)], yiv - qirralar soni"""
    a=np.arange(n)*2*np.pi/n; pr=np.array(pr); kk=1+ (yk if np.isscalar(yk) else np.array(yk)[:,None])*(np.abs(np.cos(a*yiv/2))[None]**.7-1) if yiv else 1; r=pr[:,:1]*kk; return np.stack([r*np.sin(a),-r*np.cos(a),np.repeat(pr[:,1:],n,1)],-1).reshape(-1,3),tor(len(pr),n)
# plastinka: pasti yumaloq, qirrasi pax, o'rtasi bo'rtgan
def plast(w,h,t):
    a=np.linspace(0,np.pi,7); c=np.r_[[[w/2,h/2],[-w/2,h/2]],np.c_[-np.cos(a)*w/2,-h/2+w/2*.75-np.sin(a)*w/2*.75]]; n=len(c); k=[(1,0),(1,t*.55),(.86,t),(.45,t*1.7)]; P=[]
    for s,z in k: q=c.copy(); q[:,0]*=s; q[:,1]=(q[:,1])*(1-(1-s)*w/h); P.append(np.c_[q,np.full(n,z)])
    return np.concatenate(P),tor(4,n)+[tuple(range(3*n,4*n))]
def orna(p,c,n,u,s=1.): # (x eni, y bo'yi, z qalinligi) -> joyiga
    n=nz(n); x=nz(np.cross(u,n)); u=np.cross(n,x); return c+s*(p[:,:1]*x+p[:,1:2]*u+p[:,2:]*n)
def lamellar(G,qat,w,h,t,us,mat='polat',bosh=0.,uz=1.,bor=None,vazn=None,egil=.16,oxir=None,yop=True):
    """G(s,a)->nuqtalar (s: tepadan pastga 0..1, a: burchak 0..1). qat qator; us: plastinkalar ustma-ustligi"""
    p0,f0=plast(w,h,t); ip,ifc=plast(w*.16,h*.20,t*1.2); A=np.linspace(0,1,400,endpoint=not yop)
    for i in range(qat):
        s=i/(qat-1) if qat>1 else 0; L=G(np.full(len(A),s),A); d=np.linalg.norm(np.diff(np.r_[L,L[:1]] if yop else L,axis=0),axis=1); cum=np.r_[0,np.cumsum(d)]; N=max(3,int(cum[-1]/(w*us))); q=np.interp((np.arange(N)+.5*(i%2 if yop else .5))/N*cum[-1]+1e-9,cum,np.r_[A,1.] if yop else A); e=1e-3; C=G(np.full(N,s),q); dx=G(np.full(N,s),q+2e-3)-G(np.full(N,s),q-2e-3); up=G(np.full(N,max(0,s-.03)),q)-G(np.full(N,min(1,s+.03)),q); nn=nz(np.cross(up,-dx)); m_=oxir if (oxir and i==qat-1) else mat
        for j in range(N):
            if bor is not None and not bor(s,q[j],C[j]): continue
            u=nz(up[j]); n=nz(nn[j]+u*egil*-1+rn.normal(0,.018,3)); c=C[j]+n*(t*1.2+.0012*(j%2)+.0016*(qat-i)/qat); W=None if vazn is None else vazn(s,q[j],C[j]); r=rn.uniform(.72,1.1); 
            pp=orna(p0,c,n,u); WW_=None if W is None else np.repeat(W[None],len(pp),0); WW_=WT_[TR_.query(C[j],k=6)[1]].mean(0)[None].repeat(len(pp),0) if W is None else WW_
            qosh(m_,pp,f0,None,r*np.array([1,rn.uniform(.985,1),rn.uniform(.96,1)]),WW_)
            for x in(-.24,.24): qq=orna(ip,c+n*t*.9+x*w*nz(np.cross(u,n))+u*h*.27,n,u); qosh('ip',qq,ifc,None,rn.uniform(.6,1.1),WW_[:1].repeat(len(qq),0))
def nur_sirt(P,F,markaz,tomon): # o'qdan tashqariga nur: tananing eng tashqi nuqtasi
    b=BVHTree.FromPolygons([tuple(x) for x in P],F); R=[]
    for c,d in zip(markaz,tomon): h=b.ray_cast(Vector(c+d*1.2),Vector(-d),1.2); R.append(np.linalg.norm(np.array(h[0])-c) if h[0] else np.nan)
    return np.array(R)
TR_=None; WT_=None; EK={}
def zirh(P):
    global TR_,WT_
    TR_=cKDTree(P[:13380]); WT_=WW[:13380]; Ft=[[v for v,_ in f] for f in G0['body']]; kol=WW[:,[WI[k] for k in SUY if re.search('Arm|Hand|Finger|Thumb',k)]].sum(1); son=WW[:,[WI[k] for k in SUY if re.search('Leg|Foot|Toe',k)]].sum(1); Tg=[f for f in Ft if max(kol[f])<.35]; Gv=[f for f in Tg if max(son[f])<.97]
    T2=np.linspace(0,2*np.pi,180,endpoint=False); nr=lambda a:np.stack([np.sin(a),-np.cos(a),0*a],-1)
    # --- gavda sirti
    zz=np.linspace(.545,.055,50); MR=[]; 
    for z in zz: c=np.array([0,.03*ss(.1,.35,z)-.01,z]); MR.append(nur_sirt(P,Tg,np.repeat(c[None],180,0),nr(T2)))
    MR=np.array(MR); MR=np.where(np.isnan(MR),np.nanmedian(MR,1,keepdims=True),MR); MR=gaussian_filter(MR,(2.,3.),mode=('nearest','wrap')); MR=np.maximum(MR,np.minimum(gaussian_filter(MR,(5,9),mode=('nearest','wrap')),MR+.02))+.017
    def gav(z,a,qo=0.):
        i=np.clip((.545-np.asarray(z))/(.49)*49,0,48.999); j=(np.asarray(a)%1)*180; i0=i.astype(int); j0=j.astype(int)%180; u,v=i-i0,j-np.floor(j); r=(MR[i0,j0]*(1-v)+MR[i0,(j0+1)%180]*v)*(1-u)+(MR[i0+1,j0]*(1-v)+MR[i0+1,(j0+1)%180]*v)*u+qo; an=np.asarray(a)*2*np.pi; d=nr(an); return d*r[...,None]+np.stack([0*r,.03*ss(.1,.35,z)-.01,np.asarray(z)+0*r],-1)
    # ko'krak: qo'l tagida pastdan boshlanadi
    lamellar(lambda s,a:gav(.482-.342*np.asarray(s),a,.007),16,.0205,.036,.0016,.80,bor=lambda s,a,c:not(c[2]>.40 and abs(c[0])>.150))
    # ich kiyim: zarbof (yeng va gavda) - tayt yordamchi setkasidan
    ft=G0['helper-tights']; iv=sorted({v for f in ft for v,_ in f}); mp={v:i for i,v in enumerate(iv)}; pt=P[iv].copy(); F_=[[mp[v] for v,_ in f] for f in ft]; me=bpy.data.meshes.new('x'); me.from_pydata([tuple(x) for x in pt],[],F_); nrm=np.zeros(len(pt)*3); me.vertices.foreach_get('normal',nrm); nrm=nrm.reshape(-1,3); arm=np.stack([WW[iv][:,WI[k]] for k in('LeftArm','RightArm','LeftForeArm','RightForeArm')],1).sum(1)
    pt=pt+nrm*(.006+.011*arm)[:,None]; pt+=nrm*(arm*.005*np.sin(pt[:,2]*150+np.sin(pt[:,0]*40)*2))[:,None]; wt=WW[iv]; ust=[f for f in F_ if pt[f][:,2].mean()>.02 ]; shim=[f for f in F_ if pt[f][:,2].mean()<=.06 and arm[f].mean()<.1]
    uvt=np.c_[np.where(arm>.3,np.arctan2(pt[:,1]+.02,pt[:,2]-.3)*.35,np.arctan2(pt[:,0],-pt[:,1])*.45)*3,np.where(arm>.3,np.abs(pt[:,0]),pt[:,2])*5.]
    qosh('zarbof',pt,ust,uvt,None,wt,True,'koylak'); qosh('shim',pt,shim,uvt,None,wt,True,'shim')
    zk=[f for f in F_ if pt[f][:,2].mean()>.40 and pt[f][:,2].max()<.60 and abs(pt[f][:,0]).max()<.20]; qosh('zanjir',pt+nrm*.005,zk,np.c_[pt[:,0]*11,pt[:,2]*11],None,wt,True,'zanjir_ust')
    # etak: belda gavda, pastda keng
    def etak(z0,z1,rx,ry,qo=0.,bur=0,kuch=0.):
        def G(s,a):
            s=np.asarray(s,float); a=np.asarray(a,float); t=gav(np.full(s.shape,z0),a,qo); an=a*2*np.pi; k=1+kuch*s*np.cos(an*bur+1.3*np.sin(an*2)); q=np.stack([np.sin(an)*rx*k,-np.cos(an)*ry*k+.0,0*s],-1); m=(np.maximum(s,0)**.75)[...,None]; o=t*(1-m)+q*m; o[...,2]=z0+(z1-z0)*s; return o
        return G
    def etv(s,a,c):
        w=np.zeros(len(SUY)); d=ss(0,.62,s)*.86; l=ss(-.11,.11,c[0]); w[WI['LeftUpLeg']]=d*l; w[WI['RightUpLeg']]=d*(1-l); w[WI['Hips']]=1-d; return w
    Ge=etak(.115,-.36,.270,.238,.020); oldi=lambda s,a,c:min(a%1,1-a%1)>.012+.055*s and abs(a%1-.5)>.008+.03*s
    EK.update(Ge=Ge,etv=etv,oyna=lambda c:(np.hypot(c[:,0],c[:,2]-.345)<.0862)&((c[:,1]<gav(np.array([.345]),np.array([0.]),.014)[0,1])|(c[:,1]>gav(np.array([.345]),np.array([.5]),.014)[0,1])))
    lamellar(Ge,10,.026,.050,.0017,.82,bor=oldi,vazn=etv,oxir='tilla')
    # zarbof to'n etagi: pastroq, yumshoq burmali
    Gt=etak(.12,-.56,.290,.262,.004,11,.09); n_s,n_a=46,200; sa,aa=np.meshgrid(np.linspace(0,1,n_s),np.linspace(.010,.990,n_a),indexing='ij'); aa2=.5+(aa-.5)*(1-.05*sa); pe=Gt(sa.ravel(),aa2.ravel()); s2=np.clip((.115-pe[:,2])/.475,0,1)
    g=Ge(s2,aa2.ravel()); r0=np.hypot(pe[:,0],pe[:,1]); lim=np.hypot(g[:,0],g[:,1])-.018+1.2*np.maximum(0,-.37-pe[:,2]); pe[:,:2]*=(np.minimum(r0,lim)/r0)[:,None] # to'n plastinkalar ostida qoladi
    we=np.array([etv(s,a,c) for s,a,c in zip(s2,aa2.ravel(),pe)]); fe=tor(n_s,n_a,False); hs=[f for f in fe if sa.ravel()[f[0]]>.925 or aa.ravel()[f[0]]<.026 or aa.ravel()[f[0]]>.968]; hh=set(hs)
    u=np.c_[aa.ravel()*5,sa.ravel()*2.2]; qosh('zarbof',pe,[f for f in fe if f not in hh],u,None,we,True,'etak'); hu=np.where((sa>.92)[...,None],np.stack([aa*6,(sa-.925)/.075],-1),np.stack([sa*2.5,np.minimum(aa,1-aa)/.026-.38],-1)).reshape(-1,2); qosh('hoshiya',pe,hs,hu,None,we,True,'etak_h')
    # belbog'
    zb=.125; k=200; A=np.linspace(0,1,k,endpoint=False); pr=[(.018,.030),(.027,.030),(.029,.026),(.029,-.026),(.027,-.030),(.018,-.030)]; pb=np.concatenate([gav(np.full(k,zb),A,a)+[0,0,b] for a,b in pr]); wb=np.zeros((len(pb),len(SUY))); wb[:,WI['Hips']]=.55; wb[:,WI['LowerBack']]=.45; qosh('charm',pb,tor(6,k),np.c_[np.tile(A*8,6),np.repeat(np.arange(6)/5,k)],None,wb,True)
    for j in range(22):
        a=(j+.5)/22
        c=gav(np.array([zb]),np.array([a]),.029)[0]; n=nr(np.array([a*2*np.pi]))[0]; p,f=aylan([(0.0001,.0062),(.006,.006),(.0085,.0035),(.013,.0045),(.0165,.002),(.0175,0)],8 if j%2 else 24); pp=orna(np.c_[p[:,0],p[:,1],p[:,2]],c,n,np.array([0,0,1.]),1.); qosh('tilla',pp,f,None,rn.uniform(.85,1.05),wb[:1].repeat(len(pp),0),True)
    c=gav(np.array([zb]),np.array([0.]),.030)[0]; p,f=aylan([(0.0001,.016),(.010,.015),(.016,.009),(.022,.011),(.028,.006),(.033,.008),(.040,.003),(.042,0)],48); pp=orna(p,c,np.array([0,-1,0.]),np.array([0,0,1.])); qosh('tilla',pp,f,None,1.,wb[:1].repeat(len(pp),0),True)
    # ko'krakdagi oyna (oyina sovut) va yon tasmalar
    for a,R in((0.,.082),(.5,.082)):
        z=.345; c=gav(np.array([z]),np.array([a]),.0155)[0]; n=nz((gav(np.array([z]),np.array([a]),0)-gav(np.array([z]),np.array([a]),-.05))[0]); n=nz(n+[0,0,.0]); w=WT_[TR_.query(c,k=8)[1]].mean(0)
        p,f=aylan([(.0001,.021),(.012,.0195),(.017,.012),(.022,.0125),(.05,.0095),(.055,.0125),(.0585,.0125)],72,0); g=lambda p_:orna(p_*[R/.082,R/.082,1],c,n,np.array([0,0,1.])); qosh('polat',g(p),f,None,1.12,w[None].repeat(len(p),0),True)
        p,f=aylan([(.0585,.0105),(.0785,.0085)],72); qosh('girih',g(p),f,np.c_[np.tile(np.arange(72)/72*3,2),np.repeat([0,1],72)],None,w[None].repeat(len(p),0),True)
        p,f=aylan([(.0775,.0085),(.079,.0125),(.083,.0120),(.0845,.006),(.0845,-.004)],72); qosh('tilla',g(p),f,None,1.,w[None].repeat(len(p),0),True)
        for j in range(16): t=j/16*2*np.pi; p,f=aylan([(.0001,.0038),(.0022,.003),(.0032,0)],10); pp=g(p)+ (np.sin(t)*.068*nz(np.cross([0,0,1.],n))+np.cos(t)*.068*np.array([0,0,1.]))+n*.0095; qosh('tilla',pp,f,None,1.,w[None].repeat(len(p),0),True)
    # yelka: bo'g'imdan tirsakkacha lamellar
    for t in(1,-1):
        L='Left' if t>0 else 'Right'; a0=np.array([t*.172,-.01,.525]); b0=np.array([t*.337,-.015,.338]); ax=nz(b0-a0); e1=nz(np.cross(ax,[0,1.,0]))*t; e2=np.cross(ax,e1); Fk=[f for f in Ft if kol[f].mean()>.25 and P[f][:,0].mean()*t>0]; ns,na=24,72; sg=np.linspace(-.18,.86,ns); an=np.linspace(0,2*np.pi,na,endpoint=False); ds=np.cos(an)[:,None]*e1+np.sin(an)[:,None]*e2
        Rk=np.array([nur_sirt(P,Ft,np.repeat((a0+(b0-a0)*max(s,.02))[None],na,0),ds) for s in sg]); Rk=np.where(np.isnan(Rk)|(Rk>.105),np.nan,Rk); md=np.nanmedian(Rk,1,keepdims=True); md=np.where(np.isnan(md),.075,md); Rk=np.where(np.isnan(Rk),md*1.1,Rk); Rk=gaussian_filter(Rk,(1.5,3),mode=('nearest','wrap'))+.026+.012*np.linspace(0,1,ns)[:,None]
        def Gk(s,a,Rk=Rk,a0=a0,b0=b0,e1=e1,e2=e2,ns=ns,na=na):
            s=np.clip(np.asarray(s,float),0,1); i=np.clip(s*(ns-1),0,ns-1.001); j=(np.asarray(a)%1)*na; i0=i.astype(int); j0=j.astype(int)%na; u,v=i-i0,j-np.floor(j); r=(Rk[i0,j0]*(1-v)+Rk[i0,(j0+1)%na]*v)*(1-u)+(Rk[i0+1,j0]*(1-v)+Rk[i0+1,(j0+1)%na]*v)*u; q=np.asarray(a)*2*np.pi; return a0+(b0-a0)*(-.18+1.04*s)[...,None]+r[...,None]*(np.cos(q)[...,None]*e1+np.sin(q)[...,None]*e2)
        def vk(s,a,c,L=L): w=np.zeros(len(SUY)); k=.35+.65*ss(0,.45,s); w[WI[L+'Arm']]=k; w[WI[L+'Shoulder']]=1-k; return w
        EK['Gk'+L]=Gk; EK['vk'+L]=vk
        lamellar(Gk,8,.0215,.037,.0016,.82,bor=lambda s,a,c,t=t:min(a%1,1-a%1)<.30+.06*s and abs(c[0])>.168,vazn=vk,oxir='tilla')
        # yelka usti tilla tasmali qalqoncha
        nn_s=10; u_=np.linspace(-.3,.3,48); pk=[]; 
        for i in range(nn_s): s=i/(nn_s-1); pk.append(Gk(np.full(48,.03+.10*s),u_*(.55+.45*s)%1)+(.006+.005*np.sin(s*np.pi))*nz(Gk(np.full(48,.05),u_%1)-a0))
        pk=np.concatenate(pk); wk=vk(0.02,0,0)[None].repeat(len(pk),0); qosh('girih',pk,tor(nn_s,48,False),np.c_[np.tile(np.linspace(0,2,48),nn_s),np.repeat(np.linspace(0,1,nn_s),48)],None,wk,True,'yelka')
        # bilaklik
        a1=b0; b1=np.array([t*.458,-.185,.224]); ax=nz(b1-a1); e1=nz(np.cross(ax,[0,1.,0]))*t; e2=np.cross(ax,e1); sg=np.linspace(.16,.97,16); na=64; an=np.linspace(0,2*np.pi,na,endpoint=False); ds=np.cos(an)[:,None]*e1+np.sin(an)[:,None]*e2; Rb=np.array([nur_sirt(P,Ft,np.repeat((a1+(b1-a1)*s)[None],na,0),ds) for s in sg]); Rb=np.where(np.isnan(Rb)|(Rb>.08),np.nanmedian(Rb),Rb); Rb=gaussian_filter(Rb,(2,5),mode=('nearest','wrap'))+.027; Rb[0]+=.004; Rb[-1]+=.005
        pb=np.concatenate([a1+(b1-a1)*s+Rb[i][:,None]*ds for i,s in enumerate(sg)]); wf=np.zeros((1,len(SUY))); wf[0,WI[L+'ForeArm']]=1; UV=lambda n_:np.c_[np.tile(np.arange(na)/na*2,n_),np.repeat(np.linspace(0,1,n_),na)]; qosh('polat',pb[2*na:14*na],tor(12,na),UV(12),1.05,wf.repeat(12*na,0),True,'bilak')
        for q0,q1 in((0,3),(13,16)): x=pb[q0*na:q1*na]; c_=np.repeat(x.reshape(-1,na,3).mean(1),na,0); qosh('islimiy',c_+(x-c_)*1.035,tor(3,na),UV(3),None,wf.repeat(3*na,0),True,'bilak_h')
        for i in(0.2,2.9,13.,14.95): 
            i0=int(i); u=i-i0; i0=min(i0,14); rr=(pb[i0*na:(i0+1)*na]*(1-u)+pb[(i0+1)*na:(i0+2)*na]*u); c_=rr.mean(0); o_=nz(rr-c_); R_=np.linalg.norm(rr-c_,axis=1)[:,None]; tr_=np.concatenate([c_+o_*(R_*1.04+.0032*np.cos(q))+ax*.0036*np.sin(q) for q in np.linspace(0,2*np.pi,9)]); qosh('tilla',tr_,tor(9,na),None,1.,wf.repeat(len(tr_),0),True)
        # etik: oyoq setkasi kengaytirilgan, uchi qayrilgan
        fl=[f for f in G0['body'] if all(P[v,2]<-.40 and P[v,0]*t>0 for v,_ in f)]; iv=sorted({v for f in fl for v,_ in f}); mp={v:i for i,v in enumerate(iv)}; q=P[iv].copy(); me=bpy.data.meshes.new('x'); me.from_pydata([tuple(x) for x in q],[],[[mp[v] for v,_ in f] for f in fl]); nb=np.zeros(len(q)*3); me.vertices.foreach_get('normal',nb); nb=nb.reshape(-1,3); oy=q[:,2]<-.755
        c_=np.array([t*.185,0,0]); q=q+nb*(.016+.010*ss(-.62,-.42,q[:,2]))[:,None]
        tp=ss(-.10,-.24,q[:,1])*ss(-.70,-.76,q[:,2]); q[:,0]=q[:,0]*(1-tp*.45)+(t*.198)*tp*.45; q[:,1]-=tp*.030; q[:,2]+=tp**2*.022; q[:,2]=np.maximum(q[:,2],-.826+tp**3*.02)
        for it in range(6): # barmoqlar orasini tekislash
            tr_=cKDTree(q); m_=q[:,2]<-.74; d_,i_=tr_.query(q[m_],k=14); q[m_]=q[m_]*.4+q[i_].mean(1)*.6
        qosh('etik',q,[[mp[v] for v,_ in f] for f in fl],q[:,[0,2]]*4,None,WW[iv],True,'etik')
        # boldir to'sig'i (polat, oldi)
        sg=np.linspace(0,1,14); u_=np.linspace(-.30,.30,40); tz=-.36-.33*sg; bp=BVHTree.FromPolygons([tuple(x) for x in q],[[mp[v] for v,_ in f] for f in fl]+[]); G_=[]
        for z in tz: cc=np.array([t*(.146+.032*(-.329-z)/.423),-.02,z]); d_=nr(u_*2*np.pi); r_=[ (lambda h:np.linalg.norm(np.array(h[0])-cc) if h[0] else .07)(bp.ray_cast(Vector(cc+d*.5),Vector(-d),.5)) for d in d_]; G_.append(r_)
        G_=gaussian_filter(np.array(G_),(2,4),mode='nearest')+.010; pg=np.concatenate([np.array([t*(.146+.032*(-.329-z)/.423),-.02,z])+nr(u_*2*np.pi)*(G_[i]+.006*np.exp(-(u_/.03)**2))[:,None] for i,z in enumerate(tz)]); wl=np.zeros((1,len(SUY))); wl[0,WI[L+'Leg']]=1; qosh('polat',pg,tor(14,40,False),None,1.,wl.repeat(len(pg),0),True,'boldir')
        for r0,r1 in((0,2),(12,14)): x=pg[r0*40:r1*40]; qosh('islimiy',x+nr(np.tile(u_,2)*2*np.pi)*.003,tor(2,40,False),np.c_[np.tile(np.linspace(0,1,40),2),np.repeat([0,1],40)],None,wl.repeat(80,0),True,'boldir_h')
        x=pg[6*40+14:6*40+26].mean(0)
    # --- dubulg'a: bosh o'qi biroz orqaga
    hb=np.array([0,-.026,.781]); wh=np.zeros((1,len(SUY))); wh[0,WI['Head']]=1; rx,ry=.103,.126; kenglik=lambda p:p*[rx/.11,ry/.11,1]+hb
    pr=[(.113,.0),(.113,.02),(.1135,.045),(.111,.065),(.104,.088),(.091,.110),(.072,.130),(.050,.147),(.030,.160),(.016,.174),(.0085,.192),(.0055,.215),(.0035,.250),(.0008,.272)]; from scipy.interpolate import PchipInterpolator as PC; q=np.array(pr); t_=np.linspace(0,1,60); q=np.c_[PC(np.linspace(0,1,len(q)),q[:,0])(t_),PC(np.linspace(0,1,len(q)),q[:,1])(t_)]
    p,f=aylan(q,216,18,(.05*ss(.06,.085,q[:,1])*ss(.19,.15,q[:,1]))); qosh('polat',kenglik(p),f,np.c_[np.tile(np.arange(216)/216,60),np.repeat(t_,216)],1.05,wh.repeat(len(p),0),True,'dubulga')
    def halqa(pr,mat,uvk=4.,n=144): p,f=aylan(pr,n); qosh(mat,kenglik(p),f,np.c_[np.tile(np.arange(n)/n*uvk,len(pr)),np.repeat(np.linspace(0,1,len(pr)),n)],1.,wh.repeat(len(p),0),True,'d_'+mat)
    halqa([(.1155,.006),(.1165,.02),(.1165,.036),(.1155,.050)],'girih',2); to=lambda r,z,k:[(r+k*np.cos(x),z+k*np.sin(x)) for x in np.linspace(0,2*np.pi,11)]; halqa(to(.1155,.003,.0042),'tilla'); halqa(to(.1155,.053,.0036),'tilla'); halqa(to(.0125,.184,.0042),'tilla',n=40); halqa(to(.0095,.196,.0030),'tilla',n=40)
    # quloq va bo'yin zanjiri: yuz ochiq
    na=160; a_=np.linspace(.118,.882,na); ns=40; pz=[]
    for i in range(ns):
        s=i/(ns-1); q=a_*2*np.pi; R=.113+.004*np.sin(s*3)+.066*s**1.5; zb_=hb[2]+.006-.205*s; x=np.sin(q)*R*(rx/.11)*(1+.20*s); y=-np.cos(q)*R*(ry/.11)*(1+.05*s)+hb[1]+.012*s; bur=.0035*s*np.sin(q*17)+.006*s*np.sin(q*7+1); pz.append(np.stack([x*(1+bur*8),y*(1+bur*8),np.full(na,zb_)],-1))
    pz=np.concatenate(pz); bt=BVHTree.FromPolygons([tuple(x) for x in P[:13380]],Tg)
    for i,x in enumerate(pz):
        h=bt.find_nearest(Vector(x)); v=x-np.array(h[0]); 
        if v@np.array(h[1])<.048 and x[2]<.64: pz[i]=np.array(h[0])+np.array(h[1])*.048
    G_=pz.reshape(ns,na,3); G_=gaussian_filter(G_,(1.2,1.5,0),mode='nearest'); pz=G_.reshape(-1,3); s_=np.repeat(np.linspace(0,1,ns),na); wz=(1-ss(.25,1.,s_))[:,None]*wh+ss(.25,1.,s_)[:,None]*WT_[TR_.query(pz,k=8)[1]].mean(1); qosh('zanjir',pz,tor(ns,na,False),np.c_[np.tile(np.linspace(0,1,na)*9.5,ns),s_*3.0],None,wz,True,'aventail')
    for i in(0,na-1): pass
    e=G_[-1]; d_=nz(np.gradient(e,axis=0)); ek=[]; 
    for q in np.linspace(0,2*np.pi,9): ek.append(e+.0035*np.cos(q)*np.array([0,0,1.])+.0035*np.sin(q)*np.cross(d_,[0,0,1.]))
    qosh('tilla',np.concatenate(ek),tor(9,na,False),None,.9,np.tile(wz[-na:],(9,1)),True)
    # yoqa: qizil zarhal
    nk=96; a_=np.linspace(0,1,nk,endpoint=False); pk=[]; qn=a_*2*np.pi; bo=[f for f in Ft if P[f][:,2].min()>.50 and kol[f].max()<.3]
    for i,(dz,k) in enumerate(((0,.012),(-.002,.018),(-.016,.019),(-.034,.019),(-.050,.019),(-.060,.014))):
        z=.612+.026*(1-np.cos(qn))*.5+dz; r=nur_sirt(P,bo,np.stack([0*qn,0*qn-.018,z],1),nr(qn)); r=gaussian_filter1d(np.where(np.isnan(r),np.nanmedian(r),np.minimum(r,.095)),3,mode='wrap'); pk.append(np.stack([np.sin(qn)*(r+k),-np.cos(qn)*(r+k)-.018,z],-1))
    pk=np.concatenate(pk); qosh('hoshiya',pk,tor(6,nk),np.c_[np.tile(a_*1.15,6),np.repeat(np.linspace(0,1,6),nk)],None,None,True,'yoqa')
    return gav
