"""Bitta odam (yoki ot): x/<nom>.npz -> suyakka bog'langan 4 xil yengil model, umumiy tekstura, harakat teksturasi: g/<nom>.*"""
import sys,os,json,ctypes,numpy as np,cv2
from scipy.spatial import cKDTree
from scipy.ndimage import gaussian_filter
from skimage.measure import marching_cubes
import harakat as H
MO=ctypes.CDLL('./libmo.so'); MO.meshopt_simplifyWithAttributes.restype=MO.meshopt_simplifySloppy.restype=ctypes.c_size_t
ss=H.ss; G=np.array([[-1,0,0],[0,0,1.],[0,1,0]]); os.makedirs('g',exist_ok=True); rn=np.random.default_rng(5)
def payvand(p,n,uv,w,t): # burchak ma'lumotidan yagona nuqtalar
    k=np.round(np.c_[p[t.ravel()],uv.reshape(-1,2)*4],5).astype('f'); _,i,inv=np.unique(k.view('V20').ravel(),return_index=True,return_inverse=True); v=t.ravel()[i]; return p[v],n[v],uv.reshape(-1,2)[i],w[v],inv.reshape(-1,3).astype('u4')
def qirq(M,f): # f>0 joyni aniq chiziq bo'ylab qirqib tashlaydi. f: (n,3) -> (n,). Qaytadi: M va chetda paydo bo'lgan nuqtalar belgisi
    p,n,u,w,t=M; F=f(p)[t]; o=F>0; k=o.sum(1); cu=u.reshape(-1,3,2) if len(u)!=len(p) else u[t]; A=[p[t],n[t],cu,w[t]]; L=[[a[k==0] for a in A]+[np.zeros(((k==0).sum(),3),bool)]]
    for s in(1,2):
        m=k==s; g=np.argmax(o[m] if s==1 else ~o[m],1); r=np.arange(m.sum()); B=[a[m] for a in A]; c=[[b[r,(g+j)%3] for b in B] for j in range(3)] # c[0]: yolg'iz burchak
        def kes(a,b): # a va b orasidagi f=0 nuqta
            l=np.zeros(len(r)); h=np.ones(len(r)); fa=f(a[0])>0
            for _ in range(12): z=(l+h)/2; q=(f(a[0]+(b[0]-a[0])*z[:,None])>0)==fa; l,h=np.where(q,z,l),np.where(q,h,z)
            return [x+(y-x)*l.reshape((-1,)+(1,)*(x.ndim-1)) for x,y in zip(a,b)]
        x,y=kes(c[0],c[1]),kes(c[0],c[2]); T_=[(c[0],x,y,(0,1,1))] if s==2 else [(x,c[1],c[2],(1,0,0)),(x,c[2],y,(1,0,1))]
        for a,b,d,e in T_: L.append([np.stack(v,1) for v in zip(a,b,d)]+[np.tile(np.array(e,bool),(len(r),1))])
    P,N,U,W,E=[np.concatenate(v) for v in zip(*L)]; N/=np.linalg.norm(N,axis=2,keepdims=True)+1e-9
    return P.reshape(-1,3),N.reshape(-1,3),U.reshape(-1,2),W.reshape((-1,)+W.shape[2:]),np.arange(len(P)*3).reshape(-1,3).astype('u4'),E.ravel()
def yengil(M,soni,xato=1.,sloppy=False,mato=0,sez=None): # M=(p,n,uv,w,t); sez: qo'shimcha sezgir belgilar (nuqta, k) - masalan mimika siljishi, shu joylarda uchburchak ko'proq qoladi; mato: tekis matoda ham nuqtalar bir tekis qoladi (soddalashtirgich ko'radigan soxta to'lqin, m)
    p,n,u,w,t=M; soni=int(soni)
    if len(t)<=soni: return M
    d=np.zeros(t.size,'u4'); P=lambda a:np.ascontiguousarray(a).ctypes.data_as(ctypes.c_void_p); p_=np.ascontiguousarray(p+mato*np.c_[np.sin(p[:,2]*34+1),np.sin(p[:,2]*46+p[:,0]*17)+np.sin(p[:,0]*41),0*p[:,0]],'f'); a_=np.ascontiguousarray(np.c_[n,u] if sez is None else np.c_[n,u,sez],'f'); aw=np.r_[[.25,.25,.25,.6,.6],np.ones(a_.shape[1]-5)].astype('f'); e=ctypes.c_float(); t_=np.ascontiguousarray(t,'u4')
    for opt in(8,0): # 8: mayda ajralgan bo'laklarni tashlaydi, lekin yagona bo'lakni ham butunlay o'chirib yuborishi mumkin
        r=MO.meshopt_simplifyWithAttributes(P(d),P(t_),ctypes.c_size_t(t.size),P(p_),ctypes.c_size_t(len(p)),ctypes.c_size_t(12),P(a_),ctypes.c_size_t(4*a_.shape[1]),P(aw),ctypes.c_size_t(a_.shape[1]),None,ctypes.c_size_t(soni*3),ctypes.c_float(xato),ctypes.c_uint(opt),ctypes.byref(e))
        if r: break
    if r>soni*3*1.35: r=MO.meshopt_simplifySloppy(P(d),P(t_),ctypes.c_size_t(t.size),P(p_),ctypes.c_size_t(len(p)),ctypes.c_size_t(12),None,ctypes.c_size_t(soni*3),ctypes.c_float(1.),ctypes.byref(e))
    f=d[:r].reshape(-1,3); v,i=np.unique(f,return_inverse=True); return p[v],n[v],u[v],w[v],i.reshape(-1,3).astype('u4')
def birga(L):
    L=[m for m in L if len(m[4])] or L[:1]; o=np.cumsum([0]+[len(m[0]) for m in L[:-1]]); return tuple(np.concatenate([m[i]+(k if i==4 else 0) for m,k in zip(L,o)]) for i in range(5))
def qobiq(pts,vx=.006,s=1.3,bosq=.35): # soch tolalari atrofidagi yaxlit qobiq
    a=pts.min(0)-vx*5; n=np.ceil((pts.max(0)+vx*5-a)/vx).astype(int); D=np.zeros(n,'f'); i=((pts-a)/vx).astype(int); np.add.at(D,tuple(i.T),1); D=gaussian_filter(np.minimum(D,3),s); v,f,nn,_=marching_cubes(D,bosq); return (v*vx+a+vx*.5).astype('f'),f[:,::-1] if 0 else f,-nn if 0 else nn
def tolalar(p,c,m): # tolalar tasmasi -> (tola, bo'g'im, 2, 3): m nuqtali tasma
    return p.reshape(-1,m,3)
# ---------------------------------------------------------------- og'irliklar
class Og:
    def __init__(s,n): s.w=np.zeros((n,len(SU)),'f')
    def q(s,m,b,v): s.w[m,SU.index(b)]+=v
SU=H.SU
def etak(p,J,W,bel): # bel ostidagi kiyim
    h=J['boy']/1.63; hz=J['sonL'][2]; kz=J['tizzaL'][2]; x,y,z=p.T; e=ss(hz+.07*h,hz-.09*h,z); r=ss(-.055*h,.055*h,x-J['tos'][0]); o=1-ss(-.05*h,.06*h,y); l=ss(kz+.10*h,kz-.10*h,z); w=np.zeros((len(p),len(SU)),'f')
    for a,wa in(('O',o),('B',1-o)):
        for k,wk in(('L',r),('R',1-r)):
            for n,wl in(('',1-l),('2',l)): w[:,SU.index('e'+a+k+n)]=e*wa*wk*wl
    t=ss(bel-.06*h,bel+.05*h,z); w[:,0]+=(1-e)*(1-t); w[:,1]+=(1-e)*t; return w
def tana_og(p,J,bel): # gavda, etak, yelka
    w=etak(p,J,None,bel); h=J['boy']/1.63; bz=J['boyin'][2]; b=ss(bz-.015*h,bz+.05*h,p[:,2])*ss(.13*h,.09*h,np.abs(p[:,0]-J['boyin'][0])); w*=(1-b)[:,None]; w[:,2]+=b
    for k,s in(('L',1),('R',-1)): # yelka uchi qo'l bilan ko'tariladi
        a=J['yelka'+k]; d=(p[:,0]-a[0])*s; q=ss(-.03*h,.07*h,d)*ss(a[2]-.22*h,a[2]-.05*h,p[:,2])*.8; w*=(1-q)[:,None]; w[:,SU.index('yelka'+k)]+=q
    return w
def qol_og(p,J,k):
    a,b,c=J['yelka'+k],J['tirsak'+k],J['bilak'+k]; h=J['boy']/1.63; w=np.zeros((len(p),len(SU)),'f'); d1=H.birlik(b-a); d2=H.birlik(c-b); t=(p-a)@d1; bis=H.birlik(d1+d2); e=ss(-.045*h,.045*h,(p-b)@bis); y=ss(-.06*h,.06*h,t); w[:,1]=1-y; w[:,SU.index('yelka'+k)]=y*(1-e); w[:,SU.index('bilak'+k)]=y*e; return w
def oyoq_og(p,J):
    h=J['boy']/1.63; w=np.zeros((len(p),len(SU)),'f'); hz,kz,az=J['sonL'][2],J['tizzaL'][2],J['topiqL'][2]; z=p[:,2]
    for k,m in(('L',p[:,0]>J['tos'][0]),('R',p[:,0]<=J['tos'][0])):
        t=ss(kz+.06*h,kz-.06*h,z); a=ss(az+.055*h,az+.0*h,z); w[m,SU.index('son'+k)]=((1-t))[m]; w[m,SU.index('boldir'+k)]=(t*(1-a))[m]; w[m,SU.index('oyoq'+k)]=(t*a)[m]
    return w
def bir(n,b): w=np.zeros((n,len(SU)),'f'); w[:,SU.index(b)]=1; return w
def yop_og(p,J):
    h=J['boy']/1.63; a,b=J['plash1'][2],J['plash2'][2]; t=ss(a+.05*h,a-.12*h,p[:,2]); l=ss(b+.16*h,b-.16*h,p[:,2]); w=np.zeros((len(p),len(SU)),'f'); w[:,1]=1-t; w[:,SU.index('plash1')]=t*(1-l); w[:,SU.index('plash2')]=t*l
    for k,s in(('L',1),('R',-1)): q=ss(.02*h,.12*h,(p[:,0]-J['yelka'+k][0])*s)*ss(J['yelka'+k][2]-.25*h,J['yelka'+k][2]-.05*h,p[:,2])*.5; w*=(1-q)[:,None]; w[:,SU.index('yelka'+k)]+=q
    return w
QUROL={'nayza':('nayza',dict(R=[10,11])),'qilich':('qilich',dict(R=[11,12,13])),'bahodir':('qilich',dict(R=[12,13,14])),'kamon':('kamon',dict(L=[12,13,14])),'chavandoz':('kamon',dict(L=[10,11])),'dehqon':(None,dict(R=[10])),'chopon':(None,dict(R=[10])),'temirchi':(None,dict(R=[9,10],L=[11,12])),'nogora':(None,dict(R=[11],L=[12])),'olim':(None,dict(R=[11])),'bobo':(None,dict(R=list(range(11,62)))),'savdogar':(None,dict(L=[11]))}
TUT={'nayza':'R','kamon':'L','chavandoz':'L','olim':'R','bobo':'R','chopon':'LR','ona':'LR','qiz':'LR','xitoy':'LR','amir':'L','vazir':'L','mogul':'L','dehqon':'R','nogora':'LR','savdogar':'R','temirchi':'L','qilich':'','bahodir':'','temur':''}
def bogim(nom,d):
    if nom=='temur':
        j={k:np.array(v)+[0,0,.841] for k,v in json.load(open('temur_j.json')).items()}; J={'boy':1.70}
        for k in 'LR': J.update({'yelka'+k:j['upperarm01.'+k],'tirsak'+k:j['lowerarm01.'+k],'bilak'+k:j['wrist.'+k],'son'+k:j['upperleg01.'+k],'tizza'+k:j['lowerleg01.'+k],'topiq'+k:j['foot.'+k]})
        bel=1.06; J['boyin']=j['neck01']; J['tos']=np.array([0,.01,.95]); J['bel']=np.array([0,.01,bel]); J['plash1']=np.array([0,.11,1.42]); J['plash2']=np.array([0,.17,.92])
    else:
        a=json.load(open(f'm/{nom}.json')); B=d['bel']; J={k:np.array(v,float) for k,v in a['bogim'].items()}; J['boy']=a['boy']; h=a['boy']/1.63; bel=min(float(B[0]),.66*a['boy']); c=(J['yelkaL'][0]+J['yelkaR'][0])/2
        for q in(d['oL'],d['oR']): k='L' if q[-1][0]>c else 'R'; s=1 if k=='L' else -1; J['topiq'+k]=np.array([q[-1][0],.015*h,.075*h]); J['son'+k]=np.array([c+s*.092*h,.005,.525*a['boy']]); J['tizza'+k]=np.array([J['topiq'+k][0]*.55+J['son'+k][0]*.45,-.012*h,.285*a['boy']])
        J['boyin']=np.array([c,.02,float(B[2])-.005]); J['tos']=np.array([c,.005,.56*a['boy']]); J['bel']=np.array([c,.005,bel]); J['plash1']=np.array([c,.10*h,J['yelkaL'][2]-.03]); J['plash2']=np.array([c,.13*h,.50*a['boy']])
    J['tur']=abs(J['topiqL'][0]-J['topiqR'][0]); return J,bel
def uchlik(p,n,uv,w,t): return payvand(p,n,uv,w,t)
def soch(d,nom,EH,EW,uvq,maxT,JB): # tolalar: qobiq va ustidan siyrak tolalar. uvq: tekstura bo'lagi (u0,v0,u1,v1)
    from scipy.sparse import coo_matrix; from scipy.sparse.csgraph import connected_components
    p=d['tuk|p'].astype(float); C=d['tuk|c']; t=d['tuk|t']; e=np.r_[t[:,[0,1]],t[:,[1,2]]]; _,lb=connected_components(coo_matrix((np.ones(len(e)),(e[:,0],e[:,1])),shape=(len(p),)*2)); n=np.bincount(lb); o=np.argsort(lb,kind='stable'); s0=np.r_[0,np.cumsum(n)[:-1]]; P=[];K=[]
    for m in np.unique(n): # tolalar uzunligi har xil: hammasi 7 bo'g'imga keltiriladi
        i=o[(s0[n==m][:,None]+np.arange(m))]; q=p[i].reshape(len(i),m//2,2,3); c=C[i].reshape(len(i),m//2,2,3); j=np.linspace(0,m//2-1,7); a=np.minimum(j.astype(int),m//2-2); f=(j-a)[None,:,None,None]; P.append((q[:,a]*(1-f)+q[:,a+1]*f).reshape(-1,14,3)); K.append(c[:,a].reshape(-1,14,3))
    return np.concatenate(P),np.concatenate(K)
def og4(w,p=None): # eng katta 4 ta
    i=np.argsort(-w,1)[:,:4]; v=np.take_along_axis(w,i,1); v[:,p or 4:]=0; v[v<.04]=0; v/=v.sum(1,keepdims=True)+1e-9; b=np.floor(v*255+.5).astype(int); b[:,0]+=255-b.sum(1); i=np.where(b>0,i,0); return i.astype('u1'),b.astype('u1')
def soch_qism(S,C,uvq,bogla,ntola,kenglik,qb,vx=.006,bosq=.35,kes=4,uvf=None,uz=11): # -> qobiq, tolalar
    u0,v0,u1,v1=uvq; c=S.reshape(-1,3).mean(0); k=S.shape[1]//2; O=(S[:,:k]+S[:,k:][:, ::1])/2 if 0 else None
    A=S[:,0::2]; B=S[:,1::2]; mid=(A+B)/2 # tasma: juft/toq nuqtalar ikki cheti
    ts=np.linspace(0,1,14); j=ts*(mid.shape[1]-1); a=np.floor(j).astype(int).clip(0,mid.shape[1]-2); f=(j-a)[None,:,None]; pts=(mid[:,a]*(1-f)+mid[:,a+1]*f)[:,:uz].reshape(-1,3); vq,fq,nq=qobiq(pts,vx,1.2,bosq); an=np.arctan2(vq[:,0]-c[0],vq[:,1]-c[1])/np.pi*.5+.5; uv=np.c_[u0+(u1-u0)*((an*3)%1*.94+.03),v0+(v1-v0)*((vq[:,2]*2.2)%1*.94+.03)]
    if uvf is not None: g_=uvf(vq); uv=np.c_[u0+(u1-u0)*(g_[:,0]%1*.94+.03),v0+(v1-v0)*(g_[:,1]%1*.94+.03)]
    # uv choklari: burchakda uzilsa, uchburchak bir joyga yig'iladi
    U=uv[fq]; r=U.max(1)-U.min(1); bad=(r[:,0]>.3*(u1-u0)); U[bad,:,0]=U[bad,:1,0]; bad=(r[:,1]>.3*(v1-v0)); U[bad,:,1]=U[bad,:1,1]; e1=vq[fq[:,1]]-vq[fq[:,0]]; e2=vq[fq[:,2]]-vq[fq[:,0]]; fn=np.cross(e1,e2)
    if (fn*nq[fq[:,0]]).sum()<0: fq=fq[:,::-1]; U=U[:,::-1]
    Q=payvand(vq,nq,U,bogla(vq),fq); Q=yengil(Q,qb)
    ix=rn.choice(len(mid),min(ntola,len(mid)),replace=False); j=np.linspace(0,mid.shape[1]-1,kes).round().astype(int); m_=mid[ix][:,j]; w_=(B-A)[ix][:,j]; ln=np.linalg.norm(w_,axis=2,keepdims=True)+1e-9; w_=w_/ln*np.minimum(np.maximum(ln,.0004)*kenglik,.012)*np.array([1.,1,.9,.25,.2,.1])[np.linspace(0,3,kes).round().astype(int)][None,:,None]; L=np.stack([m_-w_/2,m_+w_/2],2).reshape(-1,3); n_=np.repeat(m_,2,axis=1).reshape(-1,3)-c; n_[:,2]*=.4; n_/=np.linalg.norm(n_,axis=1,keepdims=True)+1e-9
    q=np.arange(len(ix))[:,None]*2*kes+np.arange(kes-1)[None]*2; q=q.ravel(); t=np.r_[np.c_[q,q+1,q+2],np.c_[q+1,q+3,q+2]]; uu=rn.uniform(u0,u1-.012,len(ix)); uv=np.stack([np.repeat(uu,2*kes)+np.tile([0,.008],len(ix)*kes),np.tile(np.repeat(np.linspace(v0+(v1-v0)*.05,v0+(v1-v0)*.95,kes),2),len(ix))],1).astype('f'); return Q,(L.astype('f'),n_.astype('f'),uv,np.repeat(bogla(m_[:,0]),2*kes,0),t.astype('u4'))
def soch_rasm(C,h,w): # tolali rang bo'lagi
    c=C.reshape(-1,3); q=np.quantile(c,[.2,.5,.85],axis=0); x=gaussian_filter(rn.normal(0,1,(h,w)),(h*.05,.7),mode='wrap'); x=(x-x.mean())/x.std(); s=gaussian_filter(rn.normal(0,1,(h,w)),(h*.12,3),mode='wrap'); s=(s-s.mean())/s.std(); k=np.clip(.5+.28*x+.15*s,0,1); a=np.where(k[...,None]<.5,q[0]+(q[1]-q[0])*k[...,None]*2,q[1]+(q[2]-q[1])*(k[...,None]*2-1)); return srgb(a)*255,x
srgb=lambda a:np.where(a<.0031308,a*12.92,1.055*np.maximum(a,1e-9)**(1/2.4)-.055).clip(0,1)
FAQAT_KLIP=os.environ.get('KLIP') # faqat harakat teksturasi yangilanadi: shakl va rasmga tegilmaydi (asbob/odam/klip.gd)
def saqla_r(nom,R,N,O,ni=.5):
    if FAQAT_KLIP: return
    h,w=R.shape[:2]; cv2.imwrite(f'g/{nom}.png',R.clip(0,255)[...,::-1]); s=(int(w*ni),int(h*ni)); n=cv2.resize(N.astype('f'),s,interpolation=cv2.INTER_AREA)/127.5-1; n/=np.linalg.norm(n,axis=2,keepdims=True)+1e-6; cv2.imwrite(f'g/{nom}_n.png',(n*127.5+127.5)[...,::-1]); cv2.imwrite(f'g/{nom}_o.png',cv2.resize(O.astype('f'),s,interpolation=cv2.INTER_AREA)[...,::-1])
rd=lambda f:cv2.imread(f)[...,::-1].astype('f')
def tangens(p,n,u,t): # v tepaga qaragan uv
    e1,e2=p[t[:,1]]-p[t[:,0]],p[t[:,2]]-p[t[:,0]]; d1,d2=u[t[:,1]]-u[t[:,0]],u[t[:,2]]-u[t[:,0]]; r=d1[:,0]*d2[:,1]-d2[:,0]*d1[:,1]; r=np.where(np.abs(r)<1e-12,np.nan,r)[:,None]; T=np.nan_to_num((e1*d2[:,1:]-e2*d1[:,1:])/r); B=np.nan_to_num((e2*d1[:,:1]-e1*d2[:,:1])/r); a=np.zeros_like(p,dtype=float); b=a.copy()
    for i in range(3): np.add.at(a,t[:,i],T); np.add.at(b,t[:,i],B)
    a-=n*(a*n).sum(1,keepdims=True); l=np.linalg.norm(a,axis=1,keepdims=True); a=np.where(l>1e-9,a/(l+1e-12),np.cross(n,[0,1,.01])); a/=np.linalg.norm(a,axis=1,keepdims=True)+1e-9; return np.c_[a,np.where((np.cross(n,a)*b).sum(1)<0,-1.,1.)]
def yoz(nom,lod,A,J,klip,mim=None,**q): # mim: (D[28,n,3], DN[28,nn,3]) - yaqin modelning birinchi n nuqtasi mimikali, birinchi nn tasining normali ham o'zgaradi
    A,asos=A
    if FAQAT_KLIP: open(f'{FAQAT_KLIP}/{nom}.klip','wb').write(A.astype('<f2').tobytes()); json.dump(dict(nom=nom,eni=A.shape[1],klip=klip,asos=asos.round(5).ravel().tolist()),open(f'{FAQAT_KLIP}/{nom}.json','w')); return
    D={'nom':nom,'lod':[],'klip':klip,'boy':float(J.get('boy',0)),'suyak':A.shape[0]//2,'eni':A.shape[1],'asos':asos.round(5).ravel().tolist(),**q}; b=b''
    if mim is not None: # har kanal o'z o'lchovida int8: 128 - siljish yo'q
        n_=len(mim[0][0]); mb=b''
        for k,x in(('mk',mim[0]),('mnk',mim[1])): x=x@G.T; m=np.abs(x).max((1,2)).clip(1e-6); D[k]=[round(float(a),6) for a in m]; mb+=np.concatenate([np.round(x/m[:,None,None]*127)+128,np.full(x.shape[:2]+(1,),255.)],-1).astype('u1').tobytes()
        D['mim']=[n_,len(mim[1][0])]; open(f'g/{nom}_m.bin','wb').write(mb)
    for li,(p,n,u,w,t) in enumerate(lod):
        i,v=og4(w,[3,2,1,1][li])
        if mim is not None and li==0: i[:n_,0]+=128 # shu nuqta mimikali: shader/odam.gdshader
        nn=n@G.T; nn/=np.linalg.norm(nn,axis=1,keepdims=True)+1e-9; pp=p@G.T; tg=tangens(pp.astype(float),nn,u.astype(float),t); D['lod'].append([len(p),t.size]); uu=np.c_[u[:,0],1-u[:,1]]
        b+=b''.join(np.ascontiguousarray(a).tobytes() for a in(pp.astype('<f4'),nn.astype('<f4'),tg.astype('<f4'),uu.astype('<f4'),i,v,t[:,::-1].astype('<i4'))) # Godot: soat mili bo'yicha old tomon
    b+=A.astype('<f2').tobytes(); json.dump(D,open(f'g/{nom}.json','w')); open(f'g/{nom}.bin','wb').write(b); np.savez(f'g/{nom}.npz',A=A,asos=asos,**{f'{k}{i}':m[j] for i,m in enumerate(lod) for j,k in enumerate('pnuwt')})
