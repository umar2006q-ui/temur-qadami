"""Ot yurishi: haqiqiy qadam, yo'rtish va chopish kliplaridan (Amitesh Nandan, CC BY 4.0) bo'g'im burchaklari -> malumot/yurish.json
python3 asbob/yurish.py <vaqtinchalik papka (glb/ ichida kliplar)>
Har faza uchun: 4 oyoq x 4 bo'g'im (rad, y -> z tomonga) va tana [ko'tarilish m, engashish, bo'yin, 0]. kod/jangchilar.gd uni teksturaga aylantiradi"""
import sys,json,struct,numpy as np
from scipy.sparse import coo_matrix
from scipy.sparse.csgraph import dijkstra,connected_components
from scipy.optimize import least_squares
S=sys.argv[1]; FZ=32; U=9.9 # manba birligi / metr
KLIP=[('qadam','93b53ddc'),('yort','7e24b8c4'),('chop','8451f03c')]
# o'yindagi otning bo'g'im o'qlari (y,z), bosh -z tomonda: shader/jangchi.gdshader bilan bir xil
OLD=[(1.0,-.24),(.475,-.245),(.155,-.24),(0.,-.29)]; ORQ=[(1.2,.83),(.88,.80),(.57,1.07),(.16,1.08),(0.,1.03)]
def oqi(k):
    b=open(f'{S}/glb/{k}.glb','rb').read(); n=struct.unpack('<I',b[12:16])[0]; j=json.loads(b[20:20+n]); B=b[28+n:]
    def acc(i):
        a=j['accessors'][i]; c={'SCALAR':1,'VEC3':3}[a['type']]; t={5126:'<f4',5123:'<u2',5125:'<u4'}[a['componentType']]; v=j['bufferViews'][a['bufferView']]; o=v.get('byteOffset',0)+a.get('byteOffset',0); st=v.get('byteStride',0) or c*np.dtype(t).itemsize
        return np.ndarray((a['count'],c),t,B,o,(st,np.dtype(t).itemsize))
    p=next(p for m in j['meshes'] for p in m['primitives'] if p.get('targets')); V=acc(p['attributes']['POSITION']).astype(float); D=[acc(t['POSITION']).astype(float) for t in p['targets']]
    w=next(w for w in (acc(s['output']) for s in j['animations'][0]['samplers']) if w.size>=2*len(D)).reshape(-1,len(D)); P=np.stack([V+sum(c*d for c,d in zip(r,D) if abs(c)>1e-4) for r in w])[:-1] # oxirgi kadr = birinchi
    L=int(np.argsort(P.max((0,1))-P.min((0,1)))[2]); P=np.dstack([P[...,2-L if L else 2],P[...,1]-P[...,1].min(),P[...,L]]); F=acc(p['indices']).reshape(-1,3).astype(int)
    _,i,inv=np.unique(np.round(np.hstack([P[0],P[len(P)//3]]),3),axis=0,return_index=True,return_inverse=True); P=P[:,i]; F=inv.ravel()[F]; n=len(i)
    E=np.vstack([F[:,[0,1]],F[:,[1,2]],F[:,[2,0]]]); E=np.vstack([E,E[:,::-1]]); w=np.linalg.norm(P[:,E[:,0]]-P[:,E[:,1]],axis=2).mean(0)+1e-6; G=coo_matrix((w,(E[:,0],E[:,1])),shape=(n,n)).tocsr()
    _,lb=connected_components(G); ix=np.flatnonzero(lb==np.argmax(np.bincount(lb))); P=P[:,ix]; G=G[ix][:,ix]
    # tuyoqdan sirt bo'ylab masofa: bo'g'imlar har kadrda bir xil masofada
    lo=np.flatnonzero(P[...,1].min(0)<.02*P[...,1].max()); _,lb=connected_components(G[lo][:,lo]); T=[lo[lb==b] for b in np.argsort(np.bincount(lb))[-4:]]
    T.sort(key=lambda s:(P[:,s,2].mean()<0,P[:,s,0].mean())); d=np.stack([dijkstra(G,indices=s[np.argsort(P[:,s,1].mean(0))[:20]],min_only=True) for s in T]); who=d.argmin(0); d=d.min(0)
    return P[...,[1,2]]*[1,-1],who,d # (y,z), bosh -z; oyoqlar: old chap/o'ng, orqa chap/o'ng
def silliq(x,n,h): # davriy: h garmonika, FZ fazaga
    f=np.fft.rfft(x)/len(x); f=np.r_[f[:h+1],np.zeros(max(0,FZ//2+1-h-1))]; return np.fft.irfft(f*FZ,FZ)[:FZ] if n is None else n
def bur(v): return np.arctan2(v[...,1],v[...,0])
def kin(J,b): # oldinga kinematika: bo'g'im burchaklari -> tuyoq joyi
    p=np.array(J[-1],float)
    for (y,z),a in reversed(list(zip(J[:-1],b))): c,s=np.cos(a),np.sin(a); q=p-[y,z]; p=np.array([q[0]*c-q[1]*s+y,q[0]*s+q[1]*c+z])
    return p
tik=None; chiq={}
for nom,k in KLIP:
    P,who,d=oqi(k); n=len(P); z0=P[:,:,1].mean(0); tn=np.flatnonzero((d>24)&(np.abs(z0)<5.5)); m0=P[:,tn].mean(0); m0-=m0.mean(0); c=P[:,tn].mean(1); a=P[:,tn]-c[:,None]
    eg=np.arctan2((m0[:,0]*a[...,1]-m0[:,1]*a[...,0]).sum(1),(m0*a).sum((1,2))) # tana engashishi
    R=lambda v,t:np.stack([v[...,0]*np.cos(t)+v[...,1]*np.sin(t),-v[...,0]*np.sin(t)+v[...,1]*np.cos(t)],-1) # tana sanog'iga
    nuq=lambda q,x,y:R(P[:,(who==q)&(d>=x)&(d<y)].mean(1)-c,eg)
    al=[]; siq=[]
    for q in range(4):
        J=[nuq(q,*x) for x in((20,23),(11.3,13),(3.3,4.6),(0,1.2))]
        if q>1: # son o'qi: tizza atrofida aylanadigan nuqta
            t=J[0]; g=np.array(ORQ[0])-ORQ[1]; o=least_squares(lambda h:np.r_[np.linalg.norm(t-h,axis=1)-np.linalg.norm(g)*U,(h-t.mean(0)-g*U)*.15],t.mean(0)+g*U).x; J=[np.broadcast_to(o,t.shape)]+J
        siq.append((J[-1]-J[0])[:,1]/U); al.append(np.unwrap(np.stack([bur(J[i+1]-J[i]) for i in range(len(J)-1)],1),axis=0))
    yer=np.stack([P[:,(who==q)&(d<1.2),0].mean(1) for q in range(4)],1); bosh=np.unwrap(bur(R(P[:,P[...,0].mean(0)>.86*P[...,0].mean(0).max()].mean(1)-c,eg)))
    if tik is None: tik=[al[q][np.argmin(np.where(yer[:,q]<yer[:,q].min()+.14*np.ptp(yer[:,q]),abs(siq[q]-(J_[-1][1]-J_[0][1])),9))] for q,J_ in enumerate((OLD,OLD,ORQ,ORQ))] # tuyoq gavda ostida tayangan payt = tinch holat
    B=[]
    for q,x in enumerate(al):
        x=x-tik[q]; x=x-2*np.pi*np.round(x.mean(0)/2/np.pi); x=np.diff(np.c_[np.zeros(len(x)),x],axis=1); B.append(np.stack([silliq(y,None,min(5,n//2-1)) for y in x.T],1))
    en=silliq(eg-eg.mean(),None,2)*(.45 if nom=='chop' else 1.); by=silliq(bosh-bosh.mean(),None,2); ky=silliq((c[:,0]-c[:,0].mean())/U,None,2)*(.6 if nom=='chop' else 1.)
    # tuyoq yerdan o'tib ketmasin: tayanch paytida tana balandligi oyoqqa moslanadi
    ty=np.array([[kin(J,B[q][f]) for q,J in enumerate((OLD,OLD,ORQ,ORQ))] for f in range(FZ)]); te=(ty[...,0]*np.cos(en)[:,None]-(ty[...,1]-.2)*np.sin(en)[:,None]); te+=(1-np.cos(en))[:,None]; past=te.min(1); 
    yq=np.stack([silliq(yer[:,q],None,min(5,n//2-1)) for q in range(4)],1); tay=yq<yq.min(0)+.12*(yq.max(0)-yq.min(0)); havo=~tay.any(1)
    kt=np.where(havo,np.nan,-past); i=np.arange(FZ); ok=~np.isnan(kt); kt=np.interp(i,np.r_[i[ok]-FZ,i[ok],i[ok]+FZ],np.tile(kt[ok],3)); kt+=np.where(havo,.03,0); kt=silliq(kt,None,4)
    teg=[int(np.flatnonzero(tay[:,q]&~np.roll(tay[:,q],1))[0]) if tay[:,q].any() else -1 for q in range(4)]; sil=teg[2]; r=lambda x:np.roll(x,-sil,0)
    zz=ty[...,1]; qad=[np.ptp(zz[tay[:,q],q])/max(tay[:,q].mean()-1/FZ,.05) for q in range(4)]
    print(nom,'kadr',n,'| tayanch ulushi',tay.mean(0).round(2),'| tegish fazasi',[round(((t-sil)%FZ)/FZ,3) for t in teg],'| qadam uzunligi m',np.round(qad,2),'| tebranish sm',round(np.ptp(kt)*100,1),'| engashish',np.degrees(np.ptp(en)).round(1),'| bo\'yin',np.degrees(np.ptp(by)).round(1)); 
    for q in(0,2): print('   ',['old','','orqa'][q],'burchak oralig\'i',[(int(np.degrees(a)),int(np.degrees(b))) for a,b in zip(B[q].min(0),B[q].max(0))])
    for q in range(4): assert np.degrees(np.ptp(B[q],axis=0)).max()<190,(nom,q)
    chiq[nom]=[[[round(float(v),4) for v in np.r_[r(B[q])[f],np.zeros(4-B[q].shape[1])]] for f in range(FZ)] for q in range(4)]+[[[round(float(v),4) for v in(r(kt)[f],r(en)[f],r(by)[f],0)] for f in range(FZ)]]
    chiq[nom+'_t']=[round(((t-sil)%FZ)/FZ,3) for t in teg]
json.dump(chiq,open('malumot/yurish.json','w'))
