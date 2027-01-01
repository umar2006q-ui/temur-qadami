# odamlar.py davomi: F. yig'ish - o'yin holati, soqol, suyak vaznlari, 4 daraja, teksturalar
Y={k:v for k,v in np.load(SAQ+'.npz').items()}; NM=[k[:-2] for k in Y if k.endswith('|t')]; rn=np.random.default_rng(5); AW,AH=HAJM[0]+YUZ[0],1024; KU=HAJM[0]/AW
def payvand(p,n,uv,w,t,m=None):
    k=np.round(np.c_[p[t.ravel()],uv.reshape(-1,2)*4],5).astype('f'); _,i,inv=np.unique(np.ascontiguousarray(k).view('V20').ravel(),return_index=True,return_inverse=True); v=t.ravel()[i]; r_=(p[v],n.reshape(-1,3)[i] if n.ndim==3 else n[v],uv.reshape(-1,2)[i],w[v],inv.reshape(-1,3).astype('u4')); return r_ if m is None else (r_,m[:,v])
def W_mh(p): d,i=KT.query(p,k=6); w=1/(d+1e-4); return (W13[i]*w[...,None]).sum(1)/w.sum(1)[:,None]
def atl(u,k): u=u.copy(); u[...,0]=u[...,0]*KU if k=='kiyim' else KU+u[...,0]*(1-KU); return u
def olq(nm):
    p,t,u,n=Y[nm+'|p'].copy(),Y[nm+'|t'],atl(Y[nm+'|u'],str(Y[nm+'|k'])),Y[nm+'|n']; m=Y.get(nm+'|m'); nn=nm[2:].split('.')[0]; K_=len(p); nv=np.zeros_like(p); np.add.at(nv,t.ravel(),n.reshape(-1,3)); nv=nz(nv); b=str(Y[nm+'|b']) if nm+'|b' in Y else None
    if nn=='bosh': k=(1-.15*ss(.614,.588,Y['y_bosh|ref'][:,2]))[:,None]; p[:,:2]=(p[:,:2]-[0,-.018])*k+[0,-.018] # yoqa ostidagi bo'yin kiyimdan chiqmaydi
    if nn=='koylak2' and 'y_lamellar' in NM: p-=nv*.006
    if nn[:4]=='etak' and 'lam_etak' in Kc: p-=nv*[1,1,0]*(.012*ss(-.44,-.36,p[:,2]))[:,None]
    if b=='plash': p=(p+[0,0,.849])*s+[cx,0,0]; w=yop_og(p,J)
    elif b: w=bir(K_,b)
    elif nn in('koz','tish','til'): p=G0_(p); w=bir(K_,'bosh')
    else:
        W=Y[nm+'|w'] if nm+'|w' in Y else W_mh(p)
        if nn[:3]=='qol': p,nv=barmoq(p,nv,nn[3].lower()); g=WI[('Left' if nn[3]=='L' else 'Right')+'Hand']
        p,nv=poz(p,nv,W); W=W@QM; w=W@XB/(W.sum(1,keepdims=True)+1e-9)
        if str(Y[nm+'|k'])=='kiyim' and nn not in('etik','shim','boldir','boldir_h') and not nn.startswith('sal'):
            e=etak(p,J,None,J['bel'][2]); k=ss(1.02*s,.97*s,p[:,2])*(w[:,3:9].sum(1)<.25)*(w[:,2]<.3); w=w*(1-k)[:,None]+e*k[:,None]; w[:,9:15]*=(1-k)[:,None]
    w=w/(w.sum(1,keepdims=True)+1e-9); r_=payvand(p,nv,u,w,t,m)
    if m is not None: # siljishlar boshning kattaligida
        return r_[0],r_[1]*s
    return r_,None
# ---------- soqol, qosh
UQ3=(KU+.012*(1-KU),.885,1-.012*(1-KU),.990); bt=Y['y_bosh|t']; bp=Y['y_bosh|p']; bu=Y['y_bosh|u']; bvh=BVHTree.FromPolygons(bp.tolist(),bt.tolist())
def yaqin(q):
    o=[bvh.find_nearest(tuple(x)) for x in q]; i=np.array([a[2] for a in o]); l=np.array([a[0] for a in o]); a,b,c=bp[bt[i]].transpose(1,0,2); v0,v1,v2=b-a,c-a,l-a; d00,d01,d11,d20,d21=[(x*y).sum(1) for x,y in((v0,v0),(v0,v1),(v1,v1),(v2,v0),(v2,v1))]; e=d00*d11-d01*d01+1e-20; v=(d11*d20-d01*d21)/e; w=(d00*d21-d01*d20)/e; return i,np.stack([1-v-w,v,w],1).clip(0,1),np.array([a[3] for a in o])
def mim_soch(p): i,b,_=yaqin(p); return np.einsum('kvjc,vj->kvc',Y['y_bosh|m'][:,bt[i]],b)*s
yengil=yengil_m # endi meshoptimizer
def soch(X,ntola,keng,qb,vx,bosq,kes,uz=11):
    if len(X)<30: return []
    a=nz(np.gradient(X,axis=1)); c=X.mean(1,keepdims=True)-X.reshape(-1,3).mean(0); e=nz(np.cross(a,np.broadcast_to(c,a.shape)+1e-6)); w=.0005*e; A_=np.stack([X-w/2,X+w/2],2).reshape(len(X),-1,3); Q_,L=soch_qism(A_,None,UQ3,lambda p:bir(len(p),'bosh'),min(ntola,len(X)),keng,max(qb,1),vx=vx,bosq=bosq,kes=kes,uz=uz); return ([Q_] if qb else [])+([L] if ntola else [])
tk=lambda *n:np.concatenate([x for m,x in TK if m in n] or [np.zeros((0,9,3))]); HL=[]
if SQ:
    sq=tk('soqol','soqol2_kul'); kalta=SQ['uz']<.5
    if not kalta: HL.append(('soqol',soch(sq,300,7.,760 if SQ['en']>.03 else 360,.0030,.95 if SQ.get('zich',1)>.6 else .5,4,uz=12)))
    else: HL.append(('soqol',soch(sq,260,3.,0,.003,.9,3)))
    HL.append(('moylov',soch(tk('moylov','moylov_kul'),150,4.,260,.0022,.9,4)))
HL.append(('qosh',soch(tk('qosh','qosh_kul'),170 if not jins else 60,1.3,0,.002,.5,3)))
L0=[];ML=[];TUR=[]
for nm in('y_bosh','y_koz','y_tish','y_til'): M_,m=olq(nm); L0.append(M_); ML.append(m); TUR.append(nm)
nbosh=len(L0[0][0])
for hn,l in HL:
    for q in l: q=tuple(np.asarray(x) for x in q); ML.append(mim_soch(q[0])); L0.append((G0_(q[0]),)+q[1:]); TUR.append('soch_'+hn)
nm_=sum(len(q[0]) for q in L0); mim=np.concatenate(ML,1)
for nm in NM:
    if nm in TUR: continue
    q=tuple(np.asarray(x) for x in olq(nm)[0]); L0.append(yengil(q,int(len(q[4])*.80)) if len(q[4])>160 else q); TUR.append(nm)
# boshga yaqin ovoz: mimika normali
A0=birga([tuple(np.asarray(x) for x in q) for q in L0]); p0=A0[0][:nm_]; tb=np.asarray(A0[4]).astype(int); tb=tb[(tb<nm_).all(1)]; _,wi=np.unique(np.round(p0,5),axis=0,return_inverse=True); wi=wi.ravel(); nx=wi.max()+1
def nrm(p): f=np.cross(p[tb[:,1]]-p[tb[:,0]],p[tb[:,2]]-p[tb[:,0]]); n=np.zeros((nx,3)); [np.add.at(n,wi[tb[:,j]],f) for j in range(3)]; return nz(n)[wi]
n0=nrm(p0); DN=np.stack([(nrm(p0+mim[k])-n0)[:nbosh] for k in range(28)]); DN=np.clip(np.nan_to_num(DN),-1,1)
if os.environ.get('NUR'): # tekshiruv: oldindan nur qaysi qismga tegadi
    for z in np.arange(1.02,1.50,.02):
        for x in(-.08,-.04,0,.04,.08):
            b=None
            for q,n in zip(L0,TUR):
                h=BVHTree.FromPolygons(np.asarray(q[0]).tolist(),np.asarray(q[4]).astype(int).tolist()).ray_cast((cx+x,-2,z),(0,1,0))
                if h[0] and (b is None or h[3]<b[0]): b=(h[3],n,round(h[1][1],1),q[2][int(q[4][h[2]][0])])
            print('NUR',round(z,2),x,b and (b[1],round(b[0],3),b[2],(b[3]*[AW,-AH]+[0,AH]).astype(int)))
    sys.exit()
# ---------- darajalar
ar_=lambda q:np.linalg.norm(np.cross(q[0][q[4][:,1]]-q[0][q[4][:,0]],q[0][q[4][:,2]]-q[0][q[4][:,0]]),axis=1).sum()/2
mulk=np.array([MUL.get(n[2:].split('.')[0],1.) for n in TUR]); yz=np.array([ar_(q) for q in L0]); KIY=np.array([n[:2]=='y_' and str(Y[n+'|k'])=='kiyim' for n in TUR]); dz=lambda q,d:(q[0],)+tuple(q[1:])
def taqsim(bud,mayda): w=np.where(KIY&(yz>mayda),yz**.62*mulk,0); return np.maximum(np.where(w>0,8,0),bud*w/w.sum()).astype(int)
# uzoq: har kiyimga rang yo'lagi (ustun), nuqtalar choksiz
KN=[n for n in TUR if n[:2]=='y_' and str(Y[n+'|k'])=='kiyim']; US={n:i for i,n in enumerate(KN)}; UE=HAJM[0]//len(KN); ORA={}
def weld(q):
    _,i,inv=np.unique(np.round(q[0],4),axis=0,return_index=True,return_inverse=True); t=inv.ravel()[np.asarray(q[4]).astype(int)]; t=t[(t[:,0]!=t[:,1])&(t[:,1]!=t[:,2])&(t[:,0]!=t[:,2])]; n=np.zeros((len(i),3)); np.add.at(n,inv.ravel(),q[1]); return q[0][i],nz(n),q[2][i],q[3][i],t.astype('u4')
def uzoq(q,soni,yum=False):
    p,n,u,w,t=weld(q)
    if len(t)<=soni: return p,n,u,w,t
    P_=lambda a:a.ctypes.data_as(ctypes.c_void_p); t_=np.ascontiguousarray(t,'u4'); p_=np.ascontiguousarray(p,'f'); d=np.zeros(t_.size,'u4'); e=ctypes.c_float(); z=ctypes.c_size_t; r_=0
    if not yum: r_=MO.meshopt_simplify(P_(d),P_(t_),z(t_.size),P_(p_),z(len(p)),z(12),z(soni*3),ctypes.c_float(1.),ctypes.c_uint(0),ctypes.byref(e))
    if not 0<r_<=soni*3*1.5:
        d2=np.zeros(t_.size,'u4'); r2=MO.meshopt_simplifySloppy(P_(d2),P_(t_),z(t_.size),P_(p_),z(len(p)),z(12),z(soni*3),ctypes.c_float(1.),ctypes.byref(e))
        if r2: d,r_=d2,r2
    f=d[:r_].reshape(-1,3); v,i=np.unique(f,return_inverse=True); return p[v],n[v],u[v],w[v],i.reshape(-1,3).astype('u4')
def ustun(q,n,tn_,yum=False):
    x=uzoq(q,int(n),yum); z=q[0][:,2]; a,b=z.min(),z.max(); return x[0],x[1],np.c_[np.full(len(x[0]),(US[tn_]+.5)*UE/AW),(2.5+59*((x[0][:,2]-a)/(b-a+1e-6)).clip(0,1))/AH],x[3],x[4]
g=[]; n1=taqsim(1780 if 'y_lamellar' not in NM and N!='nayza' else 1540,.0012)
for q,n,tn_ in zip(L0,n1,TUR):
    if tn_=='y_bosh': g.append(yengil(q,430))
    elif tn_=='y_koz': g.append(yengil(q,60))
    elif tn_[:5]=='soch_' and tn_!='soch_qosh' and len(q[0])>0: g.append(yengil(q,70) if len(q[4])>100 and tn_!='soch_x' else q)
    elif tn_[:5]=='y_qol': g.append(yengil(q,70 if N!='temirchi' else 90))
    elif n and tn_ in US and re.match('y_(salla|telpak|romol|etik|shim|rumolcha|qozi|belbog$|sash)',tn_): g.append(ustun(q,n,tn_)) # mayda orolli qismlar: chokda rang aralashmaydi
    elif n and tn_[:2]=='y_' and str(Y[tn_+'|k'])=='kiyim': g.append(yengil(q,int(n)) if tn_!='y_lamellar' else yengil(q,max(int(n),620)))
LD=[A0,birga([q for q in g if len(q[4])])]
yuz_uv=lambda nm,c:atl(np.array(c),'yuz') # bitta nuqta
rb_=Y['y_bosh|ref'][bt].mean(1); yr=np.load(f'{SAQ}_yuz_rang.npy'); uo=bu.mean(1); yc=yr[((1-uo[:,1])*yr.shape[0]).astype(int).clip(0,yr.shape[0]-1),(uo[:,0]*yr.shape[1]).astype(int).clip(0,yr.shape[1]-1)].astype('f8'); nz_=np.flatnonzero((rb_[:,1]<-.05)&(abs(rb_[:,0])<.06)&(rb_[:,2]>.745)&(rb_[:,2]<.79)); fb=nz_[np.argmin(np.linalg.norm(yc[nz_]-np.median(yc[nz_],0),axis=1))]; YN=atl(bu[fb].mean(0),'yuz'); hq=Y['y_qolR|p'][Y['y_qolR|t']].mean(1); QN=atl(Y['y_qolR|u'][len(hq)//2].mean(0),'yuz'); SN=np.array([KU+(1-KU)*.5,.935])
for bud,mayda,nb in((455,.004,(76,14)),(84,.016,(16,0))):
    sn=taqsim(bud,mayda); g=[]
    for q,n,tn_ in zip(L0,sn,TUR):
        if n and tn_ in US:
            g.append(ustun(q,n,tn_,tn_=='y_lamellar'))
        elif tn_=='y_bosh':
            if nb[0]>40: g.append(yengil(q,nb[0]))
            else: x=uzoq(q,nb[0]); g.append((x[0],x[1],np.tile(YN,(len(x[0]),1)),x[3],x[4]))
        elif tn_[:5]=='y_qol' and nb[1]: x=uzoq(q,nb[1]); g.append((x[0],x[1],np.tile(QN,(len(x[0]),1)),x[3],x[4]))
        elif tn_=='soch_soqol' and len(q[4])>100 and SQ and SQ['uz']>=.5 and (len(g)<3): x=uzoq(q,24 if nb[1] else 8); g.append((x[0],x[1],np.tile(SN,(len(x[0]),1)),x[3],x[4]))
    if bud<100: # eng uzoq model og'irlashmasin: mayda qismlar tashlanadi
        kic=np.argsort([ar_(tuple(np.asarray(x) for x in q)) for q in g]); g=[g[i] for i in kic]
        while sum(len(q[4]) for q in g)>160: g.pop(0)
    LD.append(birga([q for q in g if len(q[4])]))
T('daraja',[(len(q[4]),len(q[0])) for q in LD])
D_={'lod':[]}; b=b''
for li,(p,n,u,w,t) in enumerate(LD):
    i,v=og4(np.asarray(w),[3,2,1,1][li]); i=i.copy()
    if li==0: i[:nm_,0]+=128
    pp=p@GM.T; oy=np.isin(i[:,0],(10,11,13,14))&(pp[:,1]<.12) # etik tagi yerga tegib tursin
    if li==0: yer_=pp[oy,1].min()+.007
    pp[oy,1]=np.maximum(0,(pp[oy,1]-yer_)*.12/(.12-yer_)); nn_=nz(np.nan_to_num(n)@GM.T); t=np.asarray(t).astype(int); tg=tangens(pp.astype(float),nn_,np.asarray(u).astype(float),t); D_['lod'].append([len(p),int(t.size)]); uu=np.c_[u[:,0],1-u[:,1]]; b+=b''.join(np.ascontiguousarray(a).tobytes() for a in(pp.astype('<f4'),nn_.astype('<f4'),tg.astype('<f4'),uu.astype('<f4'),i,v,t[:,::-1].astype('<i4')))
mb=b''
for k,x in(('mk',mim),('mnk',DN)): x=x@GM.T; m=np.abs(x).max((1,2)).clip(1e-6); D_[k]=[round(float(a),6) for a in m]; mb+=np.concatenate([np.round(x/m[:,None,None]*127)+128,np.full(x.shape[:2]+(1,),255.)],-1).astype('u1').tobytes()
D_['mim']=[nm_,nbosh]; D_['kozy']=round(float(boy),4); D_['nom']=N; open(OUT+N+'_m.bin','wb').write(mb); json.dump(D_,open(OUT+N+'.json','w')); open(OUT+N+'.bin','wb').write(b); T('yozildi')
# ---------- teksturalar
IX={}
def oq(t,k,sz): # bo'sh joylar to'liq o'lchamda to'ldiriladi, keyin kichraytiriladi
    if t not in IX: IX[t]=tuple(distance_transform_edt(np.load(f'{SAQ}_{t}_ruh.npy')[...,0]<=(.1 if t=='kiyim' else .03),return_distances=False,return_indices=True))
    a=np.load(f'{SAQ}_{t}_{k}.npy')[IX[t]].astype('f4'); return cv2.resize(a,sz,interpolation=cv2.INTER_AREA) if (a.shape[1],a.shape[0])!=sz else a
toldir=lambda a,m:a
def normal(n): n=n*2-1; n[...,2]=np.maximum(n[...,2],.15); return n/np.linalg.norm(n,axis=2,keepdims=True)*.5+.5
ru=oq('kiyim','ruh',HAJM)[...,:1]; m=ru[...,0]>-1; c=toldir(oq('kiyim','rang',HAJM)/np.maximum(1,1),m).clip(0,1); mt_=toldir(oq('kiyim','metal',HAJM)[...,:1],m).clip(0,1); ao=toldir(oq('kiyim','ao',HAJM)[...,:1],m).clip(0,1); jm=toldir(oq('kiyim','jamoa',HAJM)[...,:1],m).clip(0,1); rk=toldir(ru,m)
c=c*(1-.42*jm*(1-mt_)); il=ss(.10,.35,(c[...,:1]-c[...,2:])/(c.max(-1,keepdims=True)+1e-4)); c=c*(1-mt_)+mt_*(il*c*[1.15,.92,.50]+(1-il)*c*[.44,.455,.48]); c=c*(.36+.64*ao**1.2); mk_=mt_*(1-.35*il); nk=normal(toldir(oq('kiyim','normal',HAJM),m)); ck=srgb(c); H_,W_=ck.shape[:2]
ck[H_-66:]=ck[H_-67:H_-66].mean(1,keepdims=True) if 0 else ck[H_-66:]; nk[H_-66:]=[.5,.5,1.]
for nm,i in US.items(): # uzoq model ranglari: balandlik bo'yicha o'rtacha
    q=L0[TUR.index(nm)]; t=np.asarray(q[4]).astype(int); ce=q[0][t].mean(1)[:,2]; a,b_=q[0][:,2].min(),q[0][:,2].max(); aa=np.linalg.norm(np.cross(q[0][t[:,1]]-q[0][t[:,0]],q[0][t[:,2]]-q[0][t[:,0]]),axis=1); uv=q[2][t].mean(1); px=(uv[:,0]*AW).astype(int).clip(0,W_-1); py=((1-uv[:,1])*AH).astype(int).clip(0,AH-1); bn=((ce-a)/(b_-a+1e-6)*12).astype(int).clip(0,11); hz=np.linspace(0,11,64)
    for im_ in(ck,rk,mk_,jm):
        v=im_[py,px]; o=np.zeros((12,v.shape[1])); ws=np.bincount(bn,aa,12); ok=ws>1e-9
        for j in range(v.shape[1]): o[:,j]=np.interp(np.arange(12),np.flatnonzero(ok),np.bincount(bn,aa*v[:,j],12)[ok]/ws[ok])
        k=np.stack([np.interp(hz,np.arange(12),o[:,j]) for j in range(v.shape[1])],-1); im_[AH-64:AH,i*UE:(i+1)*UE]=k[::-1][:,None]
# yuz
sW,sH=YUZ; ru=oq('yuz','ruh',YUZ)[...,:1]; m=ru[...,0]>-1; c=toldir(oq('yuz','rang',YUZ),m).clip(0,1); ao=toldir(oq('yuz','ao',YUZ)[...,:1],m).clip(0,1); rs=toldir(ru,m); ny=normal(toldir(oq('yuz','normal',YUZ),m)); O_=np.array([sW,sH])
def raster(u,q=None):
    e=np.zeros((sH,sW),'f4'); [cv2.fillConvexPoly(e,np.round(x*[sW,-sH]+[0,sH]).astype('i4'),1. if q is None else float(v)) for x,v in zip(u,u[:,0,0] if q is None else q)]; return cv2.GaussianBlur(e,(0,0),.8 if q is None else 3.)
kz_=raster(Y['y_koz|u'])[...,None]; g=c.mean(-1,keepdims=True); c=srgb((kz_*(g*.35+c*.65)*np.where(g<.25,.62,.92)+(1-kz_)*(g*.10+c*.90)*.95)*(.45+.55*ao)); cv=np.zeros((sH,sW),'f4'); kul=(SQ or {}).get('kul',0.); ck_=np.zeros_like(cv)
for nom,X in TK:
    if not len(X): continue
    i,b,d=yaqin(X[:,:4].reshape(-1,3)); uv=np.einsum('vjc,vj->vc',bu[i],b).reshape(-1,4,2); d=d.reshape(-1,4); a=(.45 if not jins else .30) if nom[:4]=='qosh' else .22
    for k in range(3):
        g_=(np.linalg.norm(uv[:,k]-uv[:,k+1],axis=1)<.02)&(d[:,k+1]<.0045); e=uv[g_]*[sW,-sH]+[0,sH]; l=np.zeros((sH,sW),'u1'); cv2.polylines(l,[(z*16).astype(int) for z in e[:,[k,k+1]]],False,255,1,cv2.LINE_AA,4); cv=1-(1-cv)*(1-l/255.*a)
rf=Y['y_bosh|ref'][bt].mean(1); x_=np.abs(rf[:,0]); ms=ss(.690,.712,rf[:,2])*ss(-.068,-.050,rf[:,1])*(1-(x_>.0785)*(rf[:,2]<.765)*(rf[:,1]<.012)); ms=np.maximum(ms,ss(.815,.826,rf[:,2]-.10*ss(.03,.06,x_)*0)); sn=gaussian_filter(rn.normal(0,1,(sH,sW)),.8); cv=1-(1-cv)*(1-raster(bu,ms)*np.clip(.66+.5*sn,.2,.9))
rgq=np.array((SQ or {}).get('rang',(.020,.010,.006))); rg=rgq*(1-kul)+np.array([.50,.47,.42])*kul; c=c*(1-cv[...,None])+srgb(rg)*cv[...,None]
ek=cKDTree(Y['y_koz|p']); edd=ek.query(bp)[0]; e=np.zeros((sH,sW),'u1')
for f_,q in zip(bt,bu):
    for a_,b_ in((0,1),(1,2),(2,0)):
        if edd[f_[a_]]<.0018 and edd[f_[b_]]<.0018 and np.linalg.norm(q[a_]-q[b_])<.04: cv2.line(e,*[tuple(int(v) for v in z*[sW,-sH]+[0,sH]) for z in(q[a_],q[b_])],255,1,cv2.LINE_AA)
e=cv2.GaussianBlur(e,(0,0),.9)[...,None]/255.; c=c*(1-min(1.,.85 if jins!='b' else .7)*np.minimum(1,e*1.3))
h=int(sH*.128); x=gaussian_filter(rn.normal(0,1,(h,sW)),(h*.07,.6),mode='wrap'); x/=x.std(); z=gaussian_filter(rn.normal(0,1,(h,sW)),(h*.14,3),mode='wrap'); z/=z.std(); k=np.clip(.5+.20*x+.10*z,0,1)[...,None]; q=np.array([rgq*.55,rgq*1.9,rgq*4.5]); a=np.where(k<.5,q[0]+(q[1]-q[0])*k*2,q[1]+(q[2]-q[1])*(k*2-1)); kl=gaussian_filter(rn.random((h,sW)),(h*.12,.6),mode='wrap'); kl=np.clip((kl-np.quantile(kl,1-max(.02,min(.999,kul*1.25))))/(kl.std()*.8)+(1. if kul>.9 else 0),0,1)[...,None]; a=a*(1-kl)+np.array([.55,.52,.47])*(.62+.38*k)*kl; c[:h]=srgb(a); rs[:h]=.55; gx=np.gradient(x,axis=1)*.28; ny[:h]=nz(np.stack([-gx,0*gx,1+0*gx],-1))*.5+.5
cv2.imwrite(OUT+f'o_{N}.jpg',(np.concatenate([ck,c],1)[...,::-1].clip(0,1)*255+.5).astype('u1'),[1,92]); nn=np.concatenate([nk,ny],1); nn=cv2.resize(nn.astype('f4'),(AW//2,AH//2),interpolation=cv2.INTER_AREA); cv2.imwrite(OUT+f'o_{N}_n.jpg',(normal(nn)[...,::-1]*255+.5).astype('u1'),[1,92]); om=np.concatenate([np.concatenate([jm,rk,mk_],-1),np.concatenate([0*rs,rs,0*rs],-1)],1); cv2.imwrite(OUT+f'o_{N}_o.jpg',(cv2.resize(om.astype('f4'),(AW//2,AH//2),interpolation=cv2.INTER_AREA)[...,::-1].clip(0,1)*255+.5).astype('u1'),[1,90]); T('tamom')
