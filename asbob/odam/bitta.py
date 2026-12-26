import sys; from rig import *
nom=sys.argv[1]; MIM=None; d=np.load(f'x/{nom}.npz',allow_pickle=True)
yur=json.load(open('/home/user/temur-qadami/malumot/yurish.json')); JO=dict(boyin=(1.42,-.42),bosh=(1.92,-.62),dum1=(1.42,.88),dum2=(1.20,1.02))
OLD=[(1.02,-.26),(.60,-.27),(.30,-.28),(.085,-.29)]; ORQ=[(1.16,.62),(.90,.55),(.56,.86),(.26,.86),(.085,.82)]
def egar(h): return np.array([0,.17,1.565+.105*h]) # tos markazi (metr): egar o'rindig'i 1.565 m, dumba shundan .105*h yuqorida tugaydi
if nom=='ot':
    JO.update({'o1':OLD[0],'o2':OLD[1],'o3':OLD[2],'h1':ORQ[0],'h2':ORQ[1],'h3':ORQ[2],'h4':ORQ[3]}); C,OH=H.ot_kinem(yur,JO); O=H.OS; no=len(O)
    def og(p): # ot tanasi
        x,y,z=p.T; w=np.zeros((len(p),no),'f'); ta=O.index('tana')
        # bo'yin va bosh: bo'yin o'qi bo'ylab
        a=np.array([-.36,1.34]); b=np.array([-.62,1.92]); q=np.c_[y,z]; t=((q-a)@(b-a))/((b-a)@(b-a)); m=(y<-.12)&(z>1.10); nb=np.where(m,ss(-.15,.55,t)*ss(-.12,-.50,y),0); u=(q-a)@np.array([-.912,-.410]); bo=np.where(m&(y<-.5),np.maximum(ss(.86,1.04,t),ss(.17,.29,u)*ss(.30,.45,t)),0)*nb; w[:,O.index('bosh')]=bo; w[:,O.index('boyin')]=nb-bo; qol=1-nb
        for nm,J,yy in(('o',OLD,y<.2),('h',ORQ,y>=.2)):
            for k,sd in(('L',x>=0),('R',x<0)):
                m=yy&sd; oz=np.zeros(len(p)); R_=[]; 
                for i,(zz,yj) in enumerate(J[:-1]): R_.append(ss(zz+(.10 if i==0 else .05),zz-(.12 if i==0 else .05),z))
                if nm=='o': R_[0]=R_[0]*ss(-.02,-.10,y-.05)
                else: R_[0]=ss(J[0][0]+.24,J[0][0]-.26,z)*ss(.30,.60,y)
                pr=R_+[np.zeros(len(p))]
                for i in range(len(J)-1): w[:,O.index(nm+k+str(i+1))]+=np.where(m,(np.minimum.reduce(pr[:i+1])-np.minimum.reduce(pr[:i+2]) if i<len(J)-2 else np.minimum.reduce(pr[:i+1]))*qol,0)
        w[:,ta]=np.maximum(0,1-w.sum(1)); return w
    tp,tt=d['tana|p'],d['tana|t']; wt=og(tp); fr=lambda u,x0,y0,x1,y1:np.stack([x0+(x1-x0)*u[...,0],y0+(y1-y0)*u[...,1]],-1)
    # atlas 2048: tana 1216x1216 pastda chapda; anjom 2048x832 tepada; yol 832x1216 pastda o'ngda (v pastdan yuqoriga)
    S_=2048; kt=1216; R=np.zeros((S_,S_,3),'f'); N=np.full_like(R,127.5); N[...,2]=255; OR=np.zeros_like(R)
    for src,ar in(('ot',(0,S_-kt,kt,S_)),('ota',(0,0,S_,S_-kt))):
        for D_,f in((R,'r'),(N,'n'),(OR,'o')): D_[ar[1]:ar[3],ar[0]:ar[2]]=cv2.resize(rd(f't/{src}_{f}.jpg'),(ar[2]-ar[0],ar[3]-ar[1]),interpolation=cv2.INTER_AREA)
    a_=R[:S_-kt]; lu=a_.mean(2); oq_=cv2.GaussianBlur((ss(70,110,lu)*ss(.90,1.0,a_[...,2]/np.maximum(a_[...,0],1))).astype('f'),(0,0),1.5)[...,None]; R[:S_-kt]=a_*(1-oq_)+oq_*(np.array([44,27,18.])*(.6+lu[...,None]/300)); OR[:S_-kt,:,2]*=1-oq_[...,0] # egar orqasidagi oqish joy (rasm foni) charm bo'ladi
    OR[...,0]=0; OR[S_-kt:,:kt,0]=255 # r: yung (rangi o'zgaradi)
    S,Cc=soch(d,'ot',0,0,0,0,0)[:2]; im,x=soch_rasm(Cc,kt,S_-kt); im=im*np.clip(1+.42*x,.3,2.1)[...,None]; R[S_-kt:,kt:]=im; OR[S_-kt:,kt:]=(128,215,0); g=np.gradient(gaussian_filter(x,(2,.6)),axis=1); N[S_-kt:,kt:,0]=(127.5-g/g.std()*28).clip(20,235)
    ko=(kt+8)/S_; uk=(1-6/S_,3/S_)
    R[-14:,-14:]=(6,4,4); OR[-14:,-14:]=(0,20,0); N[-14:,-14:]=(127.5,127.5,255) # ko'z
    U1=fr(d['tana|u'].astype(float),0,0,kt/S_,kt/S_); T0=payvand(tp,d['tana|n'],U1,wt,tt); ap=d['anjom|p']; tr=cKDTree(tp[::3]); wa=wt[::3][tr.query(ap)[1]]; 
    # egar va yopinchiq tanaga qattiq, yugan boshga
    k=(ap[:,1]>-.30)|(ap[:,2]<1.25); wa[k]=0; wa[k,0]=1
    A0=payvand(ap,d['anjom|n'],fr(d['anjom|u'].astype(float),0,kt/S_,1,1),wa,d['anjom|t'])
    def bog(p):
        w=wt[::3][tr.query(p)[1]].copy(); dm=(p[:,1]>.80)&(np.abs(p[:,0])<.25); s=ss(1.30,.95,p[:,2]); w[dm]=0; w[dm,O.index('dum1')]=(1-s)[dm]; w[dm,O.index('dum2')]=s[dm]; m=~dm; w[m]=0; t=ss(-.52,-.60,p[:,1])*ss(1.84,1.96,p[:,2]); w[m,O.index('bosh')]=t[m]; w[m,O.index('boyin')]=1-t[m]; q=m&(p[:,1]>-.50); f=1-ss(-.12,-.50,p[:,1]); w[q]*=(1-f[q])[:,None]; w[q,0]+=f[q]; return w
    def yol_uv(p): # yolda tola yelkadan yonga, kokilda peshonadan pastga, dumda pastga tushadi: kenglik tolaga ko'ndalang
        x,y,z=p.T; s=(np.c_[y,z]-[-.36,1.34])@np.array([-.409,.912]); kk=(y<-.66)&(z>1.9); dm=y>.6
        return np.c_[np.where(dm,np.arctan2(x,y-.98)/np.pi*1.5,np.where(kk,x/.22,s/.24)),np.where(dm,z*2.2,np.where(kk,z*2.6,np.abs(x)*2.2+z*.35))]
    uv=((kt+16)/S_,.02,1-20/S_,kt/S_-.01); QO,TO=soch_qism(S,Cc,uv,bog,1250,5.,1300,vx=.010,bosq=.18,kes=5,uvf=yol_uv,uz=10); ko_=[payvand(d[n+'|p'],d[n+'|n'],np.full((len(d[n+'|t']),3,2),1-6/S_),np.eye(no,dtype='f')[np.full(len(d[n+'|p']),O.index('bosh'))],d[n+'|t']) for n in('otkoz','otkoz.001')]; ko_=[(a[0],a[1],np.tile([1-6/S_,6/S_],(len(a[0]),1)).astype('f'),a[3],a[4]) for a in ko_]
    # uzoqroq modellarda dum soddalashtirilganda uzilib konusga aylanardi: o'rniga dum bo'ylab naycha
    dq=(QO[0][:,1]>.80)&(np.abs(QO[0][:,0])<.25); yo=QO[:4]+(QO[4][~dq[QO[4]].all(1)],); DP=np.concatenate([QO[0][dq],TO[0][(TO[0][:,1]>.80)&(np.abs(TO[0][:,0])<.25)]])
    def dum(q,k): # q halqa, k qirra
        z=np.r_[1.43,1.40,np.linspace(1.33,.24,q-2)] if q>4 else np.linspace(1.42,.24,q); C=[];R_=[]
        for i,zz in enumerate(z):
            m=DP[np.abs(DP[:,2]-zz)<.06]; C.append([0,np.median(m[:,1]) if zz<1.38 else (.86 if i==0 else .92),zz]); R_.append(np.maximum(m[:,:2].std(0)*1.5,.012) if zz<1.38 else (.022,.022))
        C=np.array(C); R_=np.array(R_); R_[-1]*=.3; a=np.linspace(0,2*np.pi,k,endpoint=False); n=np.stack([np.sin(a),np.cos(a),0*a],1); P=(C[:,None]+np.stack([R_[:,:1]*n[None,:,0],R_[:,1:]*n[None,:,1],0*R_[:,:1]*n[None,:,0]],-1)).reshape(-1,3).astype('f'); N_=np.tile(n,(q,1)).astype('f')
        i,j=np.meshgrid(np.arange(q-1),np.arange(k),indexing='ij'); x=(i*k+j).ravel(); y=(i*k+(j+1)%k).ravel(); F=np.r_[np.c_[x,y,x+k],np.c_[y,y+k,x+k]]; e=np.cross(P[F[:,1]]-P[F[:,0]],P[F[:,2]]-P[F[:,0]]); e0=np.cross(T0[0][T0[4][:,1]]-T0[0][T0[4][:,0]],T0[0][T0[4][:,2]]-T0[0][T0[4][:,0]])
        if ((e*N_[F[:,0]]).sum()<0)!=((e0*T0[1][T0[4][:,0]]).sum()<0): F=F[:,::-1]
        u=np.stack([np.tile(np.linspace(uv[0]+.02,uv[2]-.02,k),q),np.repeat(np.linspace(uv[3]-.02,uv[1]+.02,q),k)],1); return P,N_,u,bog(P),F.astype('u4')
    LO=[birga([yengil(T0,7500),yengil(A0,3600),QO,TO]+ko_),birga([yengil(T0,2100),yengil(A0,900),yengil(yo,360),dum(8,7)]),birga([yengil(T0,620),yengil(A0,220),yengil(yo,90),dum(5,5)]),birga([yengil(T0,240),yengil(A0,80),yengil(yo,40),dum(4,3)])]
    kl=H.OK; A=H.tekstura(C,kl); saqla_r(nom,R,N,OR); yoz(nom,LO,A,JO,kl); 
else:
    J,bel=bogim(nom,d); h=J['boy']/1.63; tur=None; qR=qL=None; QI=[]; S_=2048; no=len(SU)
    if nom=='temur':
        nm=np.array([str(x).split('.')[0] for x in d['nm']]); full=[str(x) for x in d['nm']]; q=d['qid']; p=d['tana|p'].astype(float); w=np.zeros((len(p),no),'f'); lo=np.array([p[q==i].min(0) for i in range(len(nm))]); hi=np.array([p[q==i].max(0) for i in range(len(nm))]); tur='qilich'
        w=tana_og(p,J,bel); xq=np.abs(p[:,0])
        for i,n in enumerate(nm):
            m=q==i; s='L' if (lo[i]+hi[i])[0]>0 else 'R'; c=(lo[i]+hi[i])/2
            if n in('bosh','gumbaz','barg','barg_chet','halqa','hosh','qovurga','astar','koz') : w[m]=bir(m.sum(),'bosh') if n!='bosh' else w[m]*0+bir(m.sum(),'bosh')*ss(1.40,1.50,p[m,2])[:,None]+bir(m.sum(),'tana')*(1-ss(1.40,1.50,p[m,2]))[:,None]
            elif n in('etik','taglik','qonj') or n=='chet' and hi[i][2]<.36 and hi[i][2]-lo[i][2]<.03 and abs(c[0])>.05 and hi[i][0]-lo[i][0]<.2: w[m]=oyoq_og(p[m],J)
            elif n=='bilak' or n=='chet' and abs(c[0])>.24 and hi[i][0]-lo[i][0]<.15 and c[2]>.85: w[m]=bir(m.sum(),'bilak'+s)
            elif n=='qollar': 
                for k,mm in(('L',p[:,0]>0),('R',p[:,0]<=0)): w[m&mm]=bir((m&mm).sum(),'qol'+k)
            elif n in('yopinchiq','yopich','yophosh') or n=='chet' and hi[i][2]-lo[i][2]>1. or n=='chet' and c[1]>.12 and lo[i][2]<.3: w[m]=yop_og(p[m],J)
            elif n in('yoqa','yoqaich','yoqaost'): w[m]=bir(m.sum(),'tana')
            elif n in('disk','disk2','kamar'): w[m]=bir(m.sum(),'tos')*.5+bir(m.sum(),'tana')*.5
            elif n=='xanjar': w[m]=bir(m.sum(),'tos')
            elif n=='kokrak':
                a=np.zeros((len(p),no),'f'); mi=np.flatnonzero(m); pp=p[mi]; w[mi]=tana_og(pp,J,bel)
                for k,sg in(('L',1),('R',-1)): o=(pp[:,0]*sg>.150)&((pp[:,2]<1.40)|(pp[:,0]*sg>.18)); f=ss(.135,.20,pp[:,0]*sg)[:,None]; ww=qol_og(pp,J,k); w[mi]=np.where((pp[:,0]*sg>.135)[:,None],w[mi]*(1-f)+ww*f,w[mi])
        # plash yelkada yengga ergashadi, aks holda qo'l oldinga uzatilganda yeng matoni teshib chiqadi
        yp=np.isin(nm[q],['yopinchiq','yophosh'])|((nm[q]=='chet')&(hi[q][:,2]-lo[q][:,2]>1.)); yi=np.flatnonzero(yp&(p[:,2]>1.02)); ki=np.flatnonzero(nm[q]=='kokrak'); uz_,kn_=cKDTree(p[ki]).query(p[yi],6); g=(ss(.14,.05,uz_[:,0])*ss(.10,.0,p[yi,1])*ss(1.02,1.12,p[yi,2]))[:,None]; w[yi]=w[yi]*(1-g)+w[ki][kn_].mean(1)*g; print('plash',len(yi),g.mean(),p[yi].min(0),p[yi].max(0))
        yo=~np.isin(nm[q][d['tana|t'][:,0]],['yopich','ichhosh','patpoya']); T=d['tana|t'][yo]; U=d['tana|u'][yo].astype(float); W_=1800; U=U*W_/S_; M0=payvand(p,d['tana|n'],U,w,T); tnq=nm[q][T[:,0]]; ic=np.isin(tnq,['astar','yoqaich','ichhosh']); pw=w[:,SU.index('plash1')]+w[:,SU.index('plash2')]; ml=np.isin(q[T[:,0]],np.unique(q[pw>.3])); et_=np.isin(tnq,['etak','ichetak']); qol_=~ic&~ml&~et_; print('mato',ml.sum(),et_.sum(),qol_.sum())
        # --- bosh: temur_bosh.py (zich yuz, mimika) va temur_teri.py (tekstura). uv.x + 1: shader yuz teksturasini oladi
        Z_=np.array([0,0,.841]); B_=np.load('x/temur_bosh1.npz'); bp=B_['p']+Z_; DB,DNB=B_['D'].astype('f'),B_['DN'].astype('f'); yu=np.load('x/temur_yuv.npz')['u']; T0=float(B_['T'])+.841; bk=np.unique(B_['t']); A0_=lambda q:np.array(q,float)/2048
        def yuv(u,r): a=A0_(r); return np.stack([1+a[0]+u[...,0]*(a[2]-a[0]),1-(a[3]-u[...,1]*(a[3]-a[1]))],-1)
        KOZ,TISH,TIL,TUK=(528,124,1040,636),(1044,124,1556,636),(1560,380,1816,636),(1820,380,2044,636); boshw=lambda x:bir(len(x),'bosh')*ss(1.40,1.50,x[:,2])[:,None]+bir(len(x),'tana')*(1-ss(1.40,1.50,x[:,2]))[:,None]
        yu=yu+[1,0]; Y0=payvand(bp,B_['n'],yu,boshw(bp),B_['t']); dt=cKDTree(bp[bk]); sd=lambda x:bk[dt.query(x)[1]]; sez=lambda x:np.concatenate([DB[k_][sd(x)]*v_ for k_,v_ in((0,60),(1,60),(11,14),(8,25),(9,25),(4,25),(16,25))],1) # mimikada eng ko'p qimirlaydigan joylar
        KQ=[(np.array(B_[a+'0'])+Z_,B_[a+'1'],B_[a+'2'],yuv(B_[a+'3'],r),B_[a+'4'].astype('f')) for a,r in(('koz',KOZ),('tish',TISH),('til',TIL))]; YM=[yengil(payvand(a,n_,u_,boshw(a),t_),z) for (a,n_,t_,u_,_),z in zip(KQ,(560,900,220))]
        def kiprik_qosh(): # kiprik: qovoq chetidan chiqqan uchburchaklar; qosh: teridan ko'tarilgan tuklar
            V_=[];F_=[];U_=[];N_=[];I_=[]; r=A0_(TUK); uw=lambda a,b:(1+r[0]+(r[2]-r[0])*(.04+.92*a),1-(r[3]-(r[3]-r[1])*(.05+.9*b)))
            def tuk(P,en,yon,n_,i,t_): # P: 3 nuqta (ildiz, o'rta, uch)
                o=len(V_); V_.extend([P[0]-yon*en/2,P[0]+yon*en/2,P[1]-yon*en*.32,P[1]+yon*en*.32,P[2]]); F_.extend([(o,o+1,o+3),(o,o+3,o+2),(o+2,o+3,o+4)]); U_.extend([uw(t_,0),uw(t_,0),uw(t_,.5),uw(t_,.5),uw(t_,1)]); N_.extend([n_]*5); I_.extend([i]*5)
            kz=KQ[0][0]; g=np.load('x/temur_kiprik.npz')
            for s_ in(1,-1):
                c=kz[kz[:,0]*s_>0]; c=(c.max(0)+c.min(0))/2
                for nm_,n1,uz,en,kot in(('ust',46,.0078,.00085,.62),('ost',30,.0040,.00060,-.55)):
                    q_=g[nm_+('L' if s_>0 else 'R')]+Z_; a=np.argsort(q_[:,0]*s_); q_=q_[a]; l_=np.r_[0,np.cumsum(np.linalg.norm(np.diff(q_,axis=0),axis=1))]
                    for j in range(n1):
                        h=l_[-1]*(.05+.92*(j+rn.uniform(-.3,.3))/(n1-1)); x_=np.array([np.interp(h,l_,q_[:,k_]) for k_ in range(3)]); i=sd(x_[None])[0]; x_=bp[i]; t1=np.array([np.interp(min(h+.001,l_[-1]),l_,q_[:,k_])-np.interp(max(h-.001,0),l_,q_[:,k_]) for k_ in range(3)]); t1=H.birlik(t1); o_=x_-c; o_[2]*=.3; o_=H.birlik(o_*[.9,1,1]); tq=j/(n1-1); d1=H.birlik(o_+np.array([s_*(.35*tq-.05),-.1,kot*.35])); lz=uz*(.62+.5*np.sin(np.pi*(.18+.72*tq)))*rn.uniform(.8,1.1); tuk([x_+o_*.0001,x_+d1*lz*.5,x_+d1*lz*.92+np.array([0,0,kot*lz*.55])],en,t1,H.birlik(np.array([0,-.7,.7*np.sign(kot)])),i,rn.uniform(0,.25))
            X_=np.abs(bp[:,0]); z_=bp[:,2]-T0; ok=bk[(X_[bk]>.009)&(X_[bk]<.056)&(z_[bk]>.014)&(z_[bk]<.047)&(bp[bk,1]<-.03)]; R4=rd('t/temur_y_r.png').mean(2); uvn={}; fl=B_['t'].ravel(); yf=yu.reshape(-1,2); uv1=np.zeros((len(bp),2)); uv1[fl]=yf; lm_=R4[((1-uv1[ok,1])*2048).astype(int).clip(0,2047),((uv1[ok,0]-1)*2048).astype(int).clip(0,2047)]; ok=ok[lm_<62]; print('qosh ildizlari',len(ok)); ii=rn.choice(ok,520)
            for i in ii:
                n_=B_['n'][i]; s_=np.sign(bp[i,0]); a=np.interp(X_[i],[.010,.018,.04,.052],[1.05,.62,.10,-.45])+rn.normal(0,.14); d1=np.array([s_*np.cos(a),0,np.sin(a)]); d1=H.birlik(d1-n_*(d1@n_)+n_*.30); lz=rn.uniform(.0050,.0098); x_=bp[i]-n_*.0003; tuk([x_,x_+d1*lz*.5+n_*.0003,x_+(d1-n_*.36)*lz],.00062,H.birlik(np.cross(d1,n_)),n_,i,rn.uniform(.1,.9))
            V_=np.array(V_); return (V_.astype('f'),np.array(N_,'f'),np.array(U_,'f'),boshw(V_).astype('f'),np.array(F_,'u4')),np.array(I_)
        KP,KI=kiprik_qosh(); Y=yengil(Y0,9000,sez=sez(Y0[0])); print('yuz',len(Y[4]),'kiprik/qosh',len(KP[4]),'koz tish til',[len(a[4]) for a in YM])
        QB=[payvand(p,d['tana|n'],U[z],w,T[z]) for z in(qol_,qol_,ml,et_)]
        def atlas(k): # k: 1 - 2048 (Yuqori), 2 - 4096 (Ultra)
            s_,w=S_*k,W_*k; R=np.zeros((s_,s_,3),'f'); N=np.full_like(R,127.5); N[...,2]=255; OR=np.zeros_like(R)
            for D_,f in((R,'r'),(N,'n'),(OR,'o')): D_[s_-w:,:w]=cv2.resize(rd(f't/temur_{f}.png'),(w,w),interpolation=cv2.INTER_AREA)
            def niqob(*n): M_=np.zeros((s_,s_),'u1'); tb=np.isin(tnq,n); [cv2.fillConvexPoly(M_,z,255) for z in (np.stack([U[tb][...,0],1-U[tb][...,1]],-1)*s_).round().astype('i4')]; return M_
            OR[...,0]=0; M_=(cv2.GaussianBlur(niqob('gumbaz','barg','halqa'),(0,0),1.5*k)/255.)[...,None]*ss(12,-6,R[...,2]-R[...,0])[...,None]; lu=R.mean(2,keepdims=True)/255; R=R*(1-M_)+M_*(R*np.array([.86,.72,.52])*(.45+.62*lu)); R*=1-.10*(cv2.GaussianBlur(niqob('qollar'),(0,0),1.)/255.)[...,None] # toj: eski tilla, chuqurlari to'q
            for (x,y),c,o in((SW['po'],(178,184,192),(0,60,250)),(SW['ol'],(196,146,66),(0,80,240)),(SW['ch'],(38,22,16),(0,170,0)),(SW['pt'],np.linspace(118,236,58*k)[None,:,None]*np.array([1,.975,.93]),(0,200,0))): z=(slice((y-8)*k,(y+50)*k),slice((x-8)*k,(x+50)*k)); R[z]=c; OR[z]=o; N[z]=(127.5,127.5,255) # pat: har tola o'z soyasida
            z=(slice(0,SL[3]*k),slice(SL[0]*k,SL[2]*k)); im,x=soch_rasm(np.concatenate(C_),SL[3]*k,(SL[2]-SL[0])*k); R[z]=im; OR[z]=(128,150,0); g=np.gradient(gaussian_filter(x,(2,.6)),axis=1); N[z][...,0]=(127.5-g/g.std()*28).clip(20,235); return R,N,OR
        SL=(W_+10,0,S_-10,1300); SW=dict(po=(W_+20,1320),ol=(W_+80,1320),ch=(W_+140,1320),pt=(W_+20,1420))
        sw=lambda k:np.array([(SW[k][0]+20)/S_,1-(SW[k][1]+20)/S_])
        uvs=(SL[0]/S_,1-SL[3]/S_,SL[2]/S_,1-6/S_)
        P=[]; C_=[]; 
        for s in('soqol','moylov','soch'): x=d[s+'|p'].astype(float); e=d[s+'|t']; m=int(e[e[:,0]<40].max())+1; from scipy.sparse import coo_matrix; from scipy.sparse.csgraph import connected_components; ee=e[e.max(1)<400]; _,lb=connected_components(coo_matrix((np.ones(len(ee)*2),(np.r_[ee[:,0],ee[:,1]],np.r_[ee[:,1],ee[:,2]])),shape=(400,400))); m=np.bincount(lb)[0]; P.append((s,x.reshape(-1,m,3))); C_.append(d[s+'|c'].reshape(-1,3))
        # chakka sochi: tojdan soqolgacha pastga yotgan tolalar (namunadagidek)
        x=P[2][1]; m=x.shape[1]//2; pb,nb=B_['p']+Z_,B_['n']; pb,nb=pb[np.unique(B_['t'])],nb[np.unique(B_['t'])]; ok=np.flatnonzero((np.abs(pb[:,0])>.061)&(np.abs(nb[:,0])>.5)&(pb[:,1]>-.082)&(pb[:,1]<np.where(pb[:,2]>1.60,-.0,-.060))&(pb[:,2]>1.565)&(pb[:,2]<1.655)); i_=rn.choice(ok,1500); t_=np.linspace(0,1,m)[None,:,None]; ln=rn.uniform(.012,.026,(1500,1,1)); r_=pb[i_][:,None]+nb[i_][:,None]*(.0012+.0035*np.sin(np.pi*np.minimum(1,.15+.7*t_)))+np.array([0,.18,-1.])*t_*ln; e_=np.array([0,.00035,0]); yn=np.empty((1500,2*m,3)); yn[:,0::2]=r_-e_; yn[:,1::2]=r_+e_; P[2]=(P[2][0],np.concatenate([x,yn]))
        for i_,k_ in((0,.62),(2,.55)): r_=P[i_][1][:,0]; zich=cKDTree(r_).query_ball_point(r_,.006,return_length=True); m=(zich>np.median(zich)*k_)&((i_>0)|~((r_[:,1]>-.045)&(r_[:,2]<T0-.076))); print(P[i_][0],len(m),'dan',m.sum()); P[i_]=(P[i_][0],P[i_][1][m]) # yonoq, chakka va bo'yindagi yolg'iz tolalar olinadi
        x=P[1][1]; o_=x[:,:2].mean(1,keepdims=True); P[1]=(P[1][0],o_+(x-o_)*np.where(np.abs(o_[...,:1])<.02,.45,.8)) # mo'ylov labni yopmaydi
        bo=lambda p:bir(len(p),'bosh'); HQ=[soch_qism(x,None,uvs,bo,nt,kn,qb,vx=.0045,bosq=bq) for (s,x),nt,kn,qb,bq in zip(P,(1500,340,900),(3.0,2.2,3.0),(900,160,500),(.45,.3,.45))]; HQ=[b for _,b in HQ] # qobiq kerak emas: soqol tagi yuz teksturasida bo'yalgan
        x=d['pat|p'].astype(float); PT=payvand(x,d['pat|n'],np.tile(sw('pt'),(len(d['pat|t']),3,1)),bir(len(x),'bosh'),d['pat|t']); i=rn.choice(len(d['pat|t'])//2,900,replace=False); 
        # pat: tojning old bargidagi sopdan yelpig'ichdek yoyilgan mayin tolalar (namunadagidek, bo'yi 8 sm)
        V_=[];F_=[]; el=lambda a,b,c:(F_.append([len(V_),len(V_)+1,len(V_)+2]),V_.extend([a,b,c])); B0_=np.array([0,-.166,1.700]); t=np.linspace(0,1,9)
        for i in range(34):
            a_=np.linspace(-1,1,34)[i]*.62+rn.normal(0,.04); L__=(.108-.030*abs(a_))*rn.uniform(.86,1.06); yo=np.array([np.sin(a_)*.62,rn.uniform(-.10,.30),1.]); ox=B0_+t[:,None]*yo*L__+(t[:,None]**3)*np.array([np.sin(a_)*.040,.014*rn.uniform(-1,1),-.016-.030*abs(a_)]); tn=np.gradient(ox,axis=0); tn/=np.linalg.norm(tn,axis=1,keepdims=True); en=.0042*np.sin(np.pi*np.minimum(1,.06+.90*t))**.8
            for j in range(8): e0,e1=np.array([en[j],0,0]),np.array([en[j+1],0,0]); el(ox[j]-e0,ox[j]+e0,ox[j+1]+e1); el(ox[j]-e0,ox[j+1]+e1,ox[j+1]-e1)
            for j in range(3,8):
                for y in(-1,1): q0=ox[j]+np.array([y*en[j]*.5,0,0]); el(q0-tn[j]*.0016,q0+tn[j]*.0016,q0+(np.array([y*.75,0,0])+tn[j]*.9)*.0075)
        V_=np.array(V_); F_=np.array(F_); n_=np.tile([0,-.6,.8],(len(V_),1))+np.c_[V_[:,0]*14,0*V_[:,0],0*V_[:,0]]; n_/=np.linalg.norm(n_,axis=1,keepdims=True); PQ=payvand(V_.astype('f'),n_,np.tile(sw('pt'),(len(F_),3,1))+np.c_[np.repeat(rn.uniform(-14,24,len(F_)//26+1),26)[:len(F_)],np.zeros(len(F_))][:,None]/S_,bir(len(V_),'bosh'),F_)
        # qilich: egri Sharq shamshiri, o'ng qo'lda
        gr=J['bilakR']+H.birlik(J['bilakR']-J['tirsakR'])*.075; t=np.linspace(0,1,15); L_=.84; cy=-L_*(t-.0); cz=.10*t**2.0*1.0; cen=np.c_[0*t,cy-.10,cz]; en=np.interp(t,[0,.7,.85,1],[.017,.0165,.019,.001]); yq=.0032*np.interp(t,[0,1],[1,.5]); a=np.array([[1,0],[0,1],[-1,0],[0,-1]]); V_=(cen[:,None]+np.stack([np.broadcast_to(a[:,0]*1.,(15,4))*yq[:,None],0*np.ones((15,4)),np.broadcast_to(a[:,1]*1.,(15,4))*en[:,None]],-1)).reshape(-1,3)
        def kat(V,k,b): i,j=np.meshgrid(np.arange(b-1),np.arange(k),indexing='ij'); x=i*k+j; y=i*k+(j+1)%k; return np.r_[np.c_[x.ravel(),y.ravel(),(x+k).ravel()],np.c_[y.ravel(),(y+k).ravel(),(x+k).ravel()]]
        def tey(c0,c1,r0,r1,k=8,sx=1.,sz=1.,b=5): tt=np.linspace(0,1,b)[:,None,None]; an=np.arange(k)*2*np.pi/k; r=r0+(r1-r0)*tt; return ((np.array(c0)*(1-tt)+np.array(c1)*tt)+np.stack([np.cos(an)*sx,0*an,np.sin(an)*sz],-1)[None]*r).reshape(-1,3),kat(None,k,b)
        qm=[(V_,kat(V_,4,15),'po')]+[tey((0,.075,-.004),(0,-.09,0),.0145,.0125,sx=.8)+('ch',),tey((0,.105,-.012),(0,.075,-.004),.012,.017,sx=.8)+('ol',),tey((0,-.088,0),(0,-.108,0),.016,.013)+('ol',),tey((0,-.10,-.07),(0,-.10,.07),.007,.007)+('ol',)]; v,f=qm[-1][0],qm[-1][1]; an=np.arange(8)*2*np.pi/8; qm[-1]=((np.linspace(-.075,.075,5)[:,None,None]*np.array([0,0,1.])+np.array([0,-.098,0])+np.stack([np.cos(an),np.sin(an),0*an],-1)[None]*.0065).reshape(-1,3),f,'ol')
        QM=[]
        for v,f,k in qm:
            v=v+gr; n_=np.zeros_like(v); fn=np.cross(v[f[:,1]]-v[f[:,0]],v[f[:,2]]-v[f[:,0]]); [np.add.at(n_,f[:,i],fn) for i in range(3)]; c=v.mean(0); 
            if k!='po' or 1:
                if (np.einsum('ij,ij->i',fn,v[f].mean(1)-c)).sum()<0: f=f[:,::-1]; n_=-n_
            QM.append(payvand(v,n_/(np.linalg.norm(n_,axis=1,keepdims=True)+1e-9),np.tile(sw(k),(len(f),3,1)),bir(len(v),'qurolR'),f))
        QM=birga(QM); qR=(gr,gr+[0,-1.,0]); 
        BQ=[Y,YM[0],YM[1],YM[2],KP]; jn=lambda x,m:bk[m][cKDTree(bp[bk[m]]).query(x)[1]]; zl=T0-.062 # yuz qismlari birinchi: mimika shu nuqtalarda
        mx=lambda x,i:(DB[:,i],DNB[:,i]); MM=[mx(Y,sd(Y[0]))]+[(lambda i:(b[4][:,i],np.zeros((28,len(i),3),'f')))(cKDTree(b[0]).query(a[0])[1]) for a,b in zip(YM,KQ)]+[(DB[:,KI],np.zeros((28,len(KI),3),'f'))]; nn=len(Y[0])
        ustki=bp[bk][:,2]>zl; pastki=(bp[bk][:,2]<zl)|(np.abs(bp[bk][:,0])>.034) # mo'ylov yuqori labga, soqol jag'ga ergashadi; tola (8 nuqta) ildizi bilan yaxlit siljiydi
        for (s_,_),a in zip(P,HQ): MM.append((DB[:,jn(np.repeat(a[0].reshape(-1,8,3)[:,:1],8,1).reshape(-1,3),ustki if s_=='moylov' else pastki if s_=='soqol' else ustki|pastki)],None)); BQ.append(a)
        MIM=(np.concatenate([a for a,_ in MM],1),MM[0][1]); QM_=yengil(QB[1],10500)
        LO=[birga(BQ+[QM_,yengil(QB[2],3400,mato=.02),yengil(QB[3],2400,mato=.012),QM,PQ]),birga([yengil(Y0,900),yengil(YM[0],60),yengil(QB[1],2300),yengil(QB[2],900,mato=.02),yengil(QB[3],600,mato=.012),QM,yengil(PQ,80)]),birga([yengil(Y0,160),yengil(birga(QB[1:]),800),yengil(QM,60),yengil(PQ,20)]),birga([yengil(Y0,40),yengil(birga(QB[1:]),220),yengil(QM,16)])]; print('mimika nuqtalari',MIM[0].shape,'normal',nn)
        yr,yn,yo_=[cv2.imread(f't/temur_y_{a}.png').astype('f') for a in 'rno']; yr*=(.30+.70*yo_[...,2:]/255) # yuz teksturasi: soya rangga singdirilgan, alfa - ajin balandligi (0,5 dan: webp shaffof joyning rangini yo'qotadi); normal x, y va g'adir-budirlik
        cv2.imwrite('g/temur_y.png',np.dstack([yr,128+yo_[...,0]*.498]).clip(0,255).astype('u1')); cv2.imwrite('g/temur_y_n.png',np.dstack([yo_[...,1],yn[...,1],yn[...,2]]).clip(0,255).astype('u1'))
        saqla_r('temur_u',*atlas(2)); R,N,OR=atlas(1)
    else:
        tur,QT=QUROL.get(nom,(None,{})); p=d['kiyim|p'].astype(float); nk=len(p); q=d['qid'][:nk]; p[np.isin(q,[i for i in range(len(d['lv'])) if nom=='bahodir' and i in(7,8,9)]),2]+=.022; w=np.zeros((nk,no),'f'); tag={i:k for k,l in QT.items() for i in l}; hz=J['sonL'][2]
        for i in range(len(d['lv'])):
            m=q==i
            if not m.any(): continue
            a=p[m]; n=str(d['nm'][i]); lv=int(d['lv'][i]); c=(a.min(0)+a.max(0))/2; kat=lambda b:bir(len(a),b)
            if i in tag: W=kat('qurol'+tag[i]) if (tur or nom in('dehqon','chopon','temirchi')) else kat('qol'+tag[i])
            elif n=='tana': W=tana_og(a,J,bel)
            elif n=='ich': W=etak(a,J,None,bel)
            elif n in('yengL','yengR'): W=qol_og(a,J,n[-1])
            elif n=='yop': W=yop_og(a,J)
            elif n=='bosh': W=kat('bosh')
            elif n=='parda': t=ss(J['boyin'][2]-.03,J['boyin'][2]+.09,a[:,2])[:,None]; W=kat('bosh')*t+kat('tana')*(1-t)
            elif lv==1: W=oyoq_og(a,J)
            elif c[2]>J['boyin'][2]+.02: W=kat('bosh')
            elif nom=='qilich' and i in(14,15): W=kat('bilakL')
            elif a[:,2].max()>bel+.18*h and lv==4: W=kat('tana')
            elif lv==4 and c[2]<bel+.12: W=kat('tos')
            else: W=None
            if W is None: # belbog', tugma: eng yaqin kiyim
                qq=q<i; W=w[qq][cKDTree(p[qq]).query(a)[1]]
            w[m]=W
        for k,l in QT.items():
            if tur or nom in('dehqon','chopon','temirchi'):
                a=p[np.isin(q,l)]; gr=d['k'+k].mean(0)
                if tur=='kamon': uc=a[np.argmax(a[:,2])]; ot_=a[np.argmin(a[:,2])]; v=(gr,gr+(uc-ot_))
                else: uc=a[np.argmax(np.linalg.norm(a-gr,axis=1)*(1 if nom not in('dehqon','chopon','nayza') else np.where(a[:,2]>gr[2],10,1)))]; v=(gr,uc)
                if k=='R': qR=v
                else: qL=v
        # teri: bosh; qo'llar
        tp=d['teri|p'].astype(float); tb=ss(J['boyin'][2]-.02,J['boyin'][2]+.05,tp[:,2])[:,None]; wt=bir(len(tp),'bosh')*tb+bir(len(tp),'tana')*(1-tb)
        fk,ft=[rd(f't/{nom}_{x}.jpg') for x in'rt']; R=np.zeros((1024,S_,3),'f'); N=np.full_like(R,127.5); N[...,2]=255; OR=np.zeros_like(R); OR[...,1]=150
        W_=1536; F=(W_+6,300,S_-6,1018); SL=(W_+6,4,W_+330,290); KZ=(W_+340,4,S_-6,120); QO=(W_+340,130,S_-6,196); TISH=(W_+340,200,W_+424,288); TIL=(W_+428,200,S_-6,288)
        for D_,f in((R,'r'),(N,'n'),(OR,'o')): D_[:,:W_]=cv2.resize(rd(f't/{nom}_{f}.jpg'),(W_,1024),interpolation=cv2.INTER_AREA)
        OR[...,0]=0
        def bol(u,ar,im=None,bo=None): # tekstura bo'lagini atlasga
            a,b=u.reshape(-1,2).min(0)-.003,u.reshape(-1,2).max(0)+.003
            if im is not None: Hh,Ww=im.shape[:2]; c=im[max(0,int((1-b[1])*Hh)):int((1-a[1])*Hh)+1,max(0,int(a[0]*Ww)):int(b[0]*Ww)+1]; R[ar[1]:ar[3],ar[0]:ar[2]]=cv2.resize(c,(ar[2]-ar[0],ar[3]-ar[1]),interpolation=cv2.INTER_AREA)
            v=(u-a)/(b-a); return np.stack([(ar[0]+v[...,0]*(ar[2]-ar[0]))/S_,1-(ar[3]-v[...,1]*(ar[3]-ar[1]))/1024],-1)
        OR[F[1]:F[3],F[0]:F[2],1]=125; OR[KZ[1]:KZ[3],KZ[0]:KZ[2],1]=30; OR[QO[1]:QO[3],QO[0]:QO[2],1]=140; OR[TISH[1]:TISH[3],TISH[0]:TIL[2],1]=75; B_=np.load(f'x/{nom}_m.npz'); DB,DNB=B_['D'].astype('f'),B_['DN'].astype('f'); T0=float(B_['kozy'])
        ti=rd('../38/z/teeth/teeth_base/teeth.png'); gm=ss(20,60,ti[...,:1]-ti[...,1:2]); ut_=bol(B_['tishu'].astype(float),TISH,ti*(1-gm)*np.array([.74,.68,.56])+gm*ti*np.array([.42,.34,.34])); ul=bol(B_['tilu'].astype(float),TIL,rd('../38/z/tongue/tongue01/tongue01_diffuse.png')*np.array([.46,.32,.30]))
        kc=d['koz|c'] if 'koz|c' in d.files else None; kr=rd('mh/koz.png'); uk=bol(d['koz|u'].astype(float),KZ,kr*np.where(kr.mean(2,keepdims=True)>120,[.62,.57,.53],.62)) # oqi soyada: qovoq ostida
        v=d['teri|u'].reshape(-1,2); im=ft[((1-v[:,1])*ft.shape[0]).astype(int).clip(0,ft.shape[0]-1),(v[:,0]*ft.shape[1]).astype(int).clip(0,ft.shape[1]-1)]; th=np.median(im[im.mean(1)>np.quantile(im.mean(1),.5)],0); kul=.3*th[0]+.55*th[1]+.15*th[2]; th=np.minimum((kul+(th-kul)*.68)*.35+.65*(np.array([146,107,82.]) if nom not in('ona','qiz','bola') else np.array([170,124,96.])),[180,135,106]); import yuz_rasm; th=yuz_rasm.namuna(nom)[2]; R[QO[1]:QO[3],QO[0]:QO[2]]=th*.92+rn.normal(0,3,(QO[3]-QO[1],QO[2]-QO[0],1))
        S,Cc=soch(d,nom,0,0,0,0,0)[:2]; SB=B_['tola'] if 'tola' in B_.files else None
        zo=d['koz|p'][:,2].mean()+.01; ps=S[:,0,2]<zo; UL=SL[0]+int((SL[2]-SL[0])*.7) if SB is not None else SL[2] # soqol va (pat, mo'yna, soch) ranglari aralashmasin: atlasda ikki bo'lak
        if SB is not None: # soqol odam_mim.py dan; rasmdan olingan tolalardan faqat bosh kiyimdagisi (va mo'g'ulning uzun sochi) qoladi
            o_=B_['kozp'][:,1].mean(); ol=~ps|((nom=='mogul')&(S[:,0,1]>o_+.075)&(S[:,-1,2]<zo-.08)); S,Cc=S[ol],Cc[ol]; c=B_['soqolrang']; l=c.mean(1); sr=np.ptp(c,axis=1)/np.maximum(c.max(1),1); c=c[(sr<.30)&(l>70)] if nom in('bobo','olim','nogora') else c[l<np.quantile(l,.45)]; im,x=soch_rasm((c/255.)**2.2,SL[3]-SL[1],UL-SL[0]); print('tolalar',len(SB),'bosh kiyimda',len(S),'soqol rangi',np.median(c,0).round())
            i2,x2=soch_rasm(Cc if len(S) else (c/255.)**2.2,SL[3]-SL[1],SL[2]-UL); im=np.concatenate([im,i2],1); x=np.concatenate([x,x2],1)
        else: im,x=soch_rasm(Cc,SL[3]-SL[1],UL-SL[0])
        R[SL[1]:SL[3],SL[0]:SL[2]]=im; OR[SL[1]:SL[3],SL[0]:SL[2]]=(128,150,0); g=np.gradient(gaussian_filter(x,(2,.6)),axis=1); N[SL[1]:SL[3],SL[0]:SL[2],0]=(127.5-g/g.std()*28).clip(20,235)
        sq=np.quantile(c,.3,axis=0).clip(10,170) if SB is not None else (srgb(np.quantile(Cc.reshape(-1,3),.3,axis=0))*255).clip(12,150); FA=(F[0],F[1],F[2],F[1]+496); FB=(F[0],FA[3]+4,F[0]+300,F[3]); FC=(F[0]+304,FA[3]+4,F[2],F[3]) # yuz 1:1, bosh orqasi va bo'yin kichik
        ut,YL=yuz_rasm.yuz(nom,d['teri|u'].astype(float),d['teri|t'],tp,S[:,0] if SB is None else SB[:,:2].mean(1),th,FA,FB,FC,S_,1024,sq)
        for (a0,b0,a1,b1),x,y,z in YL: R[b0:b1,a0:a1]=x; N[b0:b1,a0:a1]=y; OR[b0:b1,a0:a1]=z
        uK=d['kiyim|u'].astype(float); uK=np.stack([uK[...,0]*W_/S_,uK[...,1]],-1)
        ko=d['koz|p'].mean(0) # bosh kiyimning qosh ustiga tushgan ichki cheti (surat yuzi bilan bo'yalgan) silliq yoy bo'ylab qirqiladi
        def cheti(x): c=x-ko; X=np.abs(c[...,0]); return np.minimum.reduce([(.066 if nom in('ona','qiz') else .090)-X,.03-c[...,1],c[...,2]+.016,.050-.065*ss(.050,.084,X)-c[...,2]])
        old_=tp[d['teri|n'][:,1]<-.05]; oy=cKDTree(old_[:,[0,2]]); it=np.isin(q[d['kiyim|t'][:,0]],[i for i in range(len(d['lv'])) if d['lv'][i]==4])
        def kiyim(m):
            a,n_,u_,w_,t_,e=qirq((p,d['kiyim|n'],uK[m],w,d['kiyim|t'][m]),cheti); x=a[e]; k_=ss(.086,.066,np.abs(x[:,0]-ko[0])); a[e,1]+=(old_[oy.query(x[:,[0,2]])[1],1]-.0035-x[:,1])*k_*(x[:,2]>ko[2]) # chet peshonaga yopishadi
            return payvand(a,n_,u_.reshape(-1,3,2),w_,t_)
        KI=kiyim(it); KA=kiyim(~it)
        TR=payvand(tp,d['teri|n'],ut,wt,d['teri|t']); kq=d['koz|u'].mean(1); kq=~((kq[:,0]>.8)&(kq[:,1]<.2)); Z0=payvand(d['koz|p'],d['koz|n'],uk[kq],bir(len(d['koz|p']),'bosh'),d['koz|t'][kq]); QO_=[] # shaffof shox parda chizilmaydi: qorachiqni yopib qo'yardi
        for n in('qolb','qolb.001'): a=d[n+'|p']; k='L' if a[:,0].mean()>J['tos'][0] else 'R'; u=np.zeros((len(d[n+'|t']),3,2))+[(QO[0]+QO[2])/2/S_,1-(QO[1]+QO[3])/2/1024]; u=u+(a[d[n+'|t']][...,[0,2]]-a[:,[0,2]].mean(0))*.25; QO_.append(payvand(a,d[n+'|n'],u,bir(len(a),'qol'+k),d[n+'|t']))
        ky=cKDTree(p); 
        def bog(x): b=bir(len(x),'bosh'); m=x[:,2]<J['boyin'][2]-.03; m&=~((np.abs(x[:,0]-J['boyin'][0])<.12*h)&(x[:,1]<.02)&(x[:,2]>J['boyin'][2]-.24*h)); b[m]=w[ky.query(x[m])[1]] if m.any() else b[m]; return b
        if len(S): c=S[:,:2].mean(1)-ko; u_=S[:,-2:].mean(1)-ko; mo=nom in('chavandoz','kamon','chopon','mogul'); m=(np.abs(c[:,0])<.085)&(c[:,1]<.03)&(np.minimum(c[:,2],u_[:,2])<(.052 if mo else .085))&(c[:,2]>-.02); S,Cc=(S[~m],Cc[~m]) if nom not in('bola','ona','qiz') else (S,Cc) # bosh kiyim tuklari peshonaga osilib tushmasin
        TT=[] # yuzga yopishgan tolalar birinchi
        if SB is not None:
            n=len(SB); i4=(np.arange(n)[:,None]*8+np.arange(3)[None]*2).ravel(); x=SB.reshape(-1,3); n_=x-B_['p'].mean(0); n_[:,2]*=.4; n_/=np.linalg.norm(n_,axis=1,keepdims=True); a0,a1=SL[0]/S_+.003,UL/S_-.012; v0,v1=1-SL[3]/1024+.01,1-SL[1]/1024-.01
            TT.append((x,n_.astype('f'),np.stack([np.repeat(rn.uniform(a0,a1,n),8)+np.tile([0,.008],4*n),np.tile(np.repeat(np.linspace(v1,v0,4),2),n)],1).astype('f'),bog(np.repeat(SB[:,:1],8,1).reshape(-1,3)),np.r_[np.c_[i4,i4+1,i4+2],np.c_[i4+1,i4+3,i4+2]].astype('u4')))
        if len(S)>20: TT.append(soch_qism(S,Cc,((UL if SB is not None else SL[0])/S_+.004,1-SL[3]/1024+.01,SL[2]/S_-.004,1-SL[1]/1024-.01),bog,min(700 if SB is None else 680 if mo else 420,len(S)),2.7 if mo else 4.5,900,vx=.0055,bosq=.4)[1])
        TS=birga(TT)
        bp=B_['p']; dt=cKDTree(bp); sd=lambda x:dt.query(x)[1]; sez=np.concatenate([DB[k_][sd(TR[0])]*v_ for k_,v_ in((0,60),(1,60),(11,14),(8,25),(9,25),(4,25),(16,25))],1); Y=yengil(TR,4200,sez=sez); nn=len(Y[0]) # mimikada qimirlaydigan joylar batafsil
        YM=[yengil(Z0,420)]+[yengil(payvand(B_[a+'p'],B_[a+'n'],u_,bir(len(B_[a+'p']),'bosh'),B_[a+'t']),z) for a,u_,z in(('tish',ut_,420),('til',ul,90))]
        zl=T0-.062; MM=[DB[:,sd(Y[0])]]+[B_[a+'D'][:,cKDTree(B_[a+'p']).query(m_[0])[1]] for a,m_ in zip(('koz','tish','til'),YM)]
        def tuk_(x): # soqol jag'ga, mo'ylov yuqori labga ergashadi, bosh kiyim mo'ynasi va soch qimirlamaydi
            r=np.repeat(x.reshape(-1,8,3)[:,:1],8,1).reshape(-1,3); my=(r[:,2]>zl)&(np.abs(r[:,0]-bp[:,0].mean())<.034); o=np.zeros((28,len(r),3),'f')
            for m_,b in((my,bp[:,2]>zl),(~my,(bp[:,2]<zl)|(np.abs(bp[:,0]-bp[:,0].mean())>.034))):
                if m_.any(): i=np.flatnonzero(b); z,j=cKDTree(bp[i]).query(r[m_]); o[:,m_]=DB[:,i[j]]*ss(.030,.012,z)[None,:,None]
            return o
        MM.append(tuk_(TS[0])); YM.append(TS); MIM=(np.concatenate(MM,1),DNB[:,sd(Y[0])]); print('TS',len(TS[4]),'mimika',MIM[0].shape[1],nn)
        LO=[birga([Y]+YM+[yengil(KA,5600),yengil(KI,1300)]+[yengil(a,330) for a in QO_]),birga([yengil(KA,1700),yengil(KI,340),yengil(TR,520)]+[yengil(a,90) for a in QO_]),birga([yengil(KA,440),yengil(KI,80),yengil(TR,90)]+[yengil(a,16) for a in QO_]),birga([yengil(KA,125),yengil(KI,20),yengil(TR,18)])]
        if nom in('amir','mogul'): # bo'yin pardasiga rasmdan yuz terisi tushib qolgan: qo'shni mato rangi bilan to'ldiriladi
            c=p[d['kiyim|t']].mean(1)-ko; M=np.zeros((1024,W_),'u1'); [cv2.fillConvexPoly(M,z,255) for z in np.stack([uK[...,0]*S_,(1-uK[...,1])*1024],-1).round().astype('i4')[(c[:,2]<.03)&(c[:,2]>-.13)&(np.abs(c[:,0])>.05)&(c[:,1]>-.03)]]
            x=gaussian_filter(R[:,:W_],(1,1,0)); M&=cv2.dilate((((x[...,0]-x[...,2])/np.maximum(x[...,0],1)>.30)&(x[...,0]>55)).astype('u1')*255,np.ones((7,7),'u1')); R[:,:W_]=cv2.inpaint(R[:,:W_].clip(0,255).astype('u1')[...,::-1].copy(),M,4,cv2.INPAINT_TELEA)[...,::-1]; print('parda',int((M>0).sum()))
        # jamoa rangi: ust kiyimning asosiy rangi
        if nom in('nayza','qilich','bahodir','kamon','chavandoz','amir'):
            c=gaussian_filter(R[:,:W_],(1.2,1.2,0)); mk=ss(.10,.32,(c[...,2]-np.maximum(c[...,0],c[...,1]*.94))/np.maximum(c.max(2),14)) # faqat ko'k mato: temir, charm va tilla o'z rangida qoladi
            cr,cg,cb=c[...,0],c[...,1],c[...,2]; mx=np.maximum(c.max(2),14)
            if nom=='qilich': mk=ss(.22,.42,(cr-np.maximum(cg,cb))/mx)*ss(.20,.08,(cg-cb)/mx) # qizil mato (jigarrang charm emas)
            if nom=='kamon': mk=ss(.05,.18,(cg-cr)/mx) # yashil mato
            if nom=='chavandoz': mk=ss(85,125,mx)*ss(.16,.24,(cr-cb)/mx)*ss(.62,.50,(cr-cb)/mx)*.4 # och zarbof: yengil tus
            if nom in('bahodir','qilich'): # qora yopinchiq ham jamoa rangida
                M=np.zeros((1024,W_),'u1'); y=[i for i in range(len(d['lv'])) if d['nm'][i]=='yop']; us=uK[np.isin(q[d['kiyim|t'][:,0]],y)]; cv2.fillPoly(M,list((np.stack([us[...,0]*S_,(1-us[...,1])*1024],-1)).round().astype('i4')),255) if len(us) else 0; mk=np.maximum(mk,(M>0)*ss(60,30,c.max(2)))
            M=np.zeros((1024,W_),'u1'); us=uK[p[d['kiyim|t']].mean(1)[:,2]>J['boyin'][2]+.06]; [cv2.fillConvexPoly(M,z,255) for z in np.stack([us[...,0]*S_,(1-us[...,1])*1024],-1).round().astype('i4')]; mk=mk*(M==0) # dubulg'a va telpak o'z rangida
            OR[:,:W_,0]=mk*255; print('jamoa',nom,round(float(mk.mean()),3))
    OD=H.Odam(J,set(TUT.get(nom,'')),qR,qL); OD.tur=tur; 
    if nom=='temur': g_,u_=qR; r0=H.ram(u_-g_,[0,0,1.]); dq=H.birlik([.26,.60,-.75]); OD.qin=(H.ram(dq,[0,.78,.62])@r0.T,np.array([.15,-.15,1.0]))
    _,OH=H.ot_kinem(yur,dict(JO,o1=(1,0),o2=(1,0),o3=(1,0),h1=(1,0),h2=(1,0),h3=(1,0),h4=(1,0))); e=egar(h); C=H.odam_klip(OD,OH,e)
    jang=nom in('nayza','qilich','bahodir','kamon','chavandoz','temur','amir'); kl=[k for k in H.KLIP if k in C and (jang or k in('tik','yur','yugur','yiqil','ish','gap','otir','ottik','otyur','otyort','otchop','otyel'))]
    A=H.tekstura(C,kl); saqla_r(nom,R,N,OR); yoz(nom,LO,A,J,kl,mim=MIM,**({} if MIM is None else dict(kozy=float(T0))))
print(nom,'uchburchak',[len(m[4]) for m in LO],'nuqta',[len(m[0]) for m in LO],'A',A[0].shape)
