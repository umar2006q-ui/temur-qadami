import sys; from rig import *
nom=sys.argv[1]; d=np.load(f'x/{nom}.npz',allow_pickle=True)
yur=json.load(open('/home/user/temur-qadami/malumot/yurish.json')); JO=dict(boyin=(1.42,-.42),bosh=(1.92,-.62),dum1=(1.42,.88),dum2=(1.20,1.02))
OLD=[(1.02,-.26),(.60,-.27),(.30,-.28),(.085,-.29)]; ORQ=[(1.16,.62),(.90,.55),(.56,.86),(.26,.86),(.085,.82)]
def egar(): return np.array([0,.02,1.42]) # tos markazi (metr), egar ustida
if nom=='ot':
    JO.update({'o1':OLD[0],'o2':OLD[1],'o3':OLD[2],'h1':ORQ[0],'h2':ORQ[1],'h3':ORQ[2],'h4':ORQ[3]}); C,OH=H.ot_kinem(yur,JO); O=H.OS; no=len(O)
    def og(p): # ot tanasi
        x,y,z=p.T; w=np.zeros((len(p),no),'f'); ta=O.index('tana')
        # bo'yin va bosh: bo'yin o'qi bo'ylab
        a=np.array([-.36,1.34]); b=np.array([-.62,1.92]); q=np.c_[y,z]; t=((q-a)@(b-a))/((b-a)@(b-a)); m=(y<-.30)&(z>1.10); nb=np.where(m,ss(-.15,.55,t)*ss(-.30,-.46,y),0); bo=np.where(m&(y<-.5),ss(.86,1.04,t),0)*nb; w[:,O.index('bosh')]=bo; w[:,O.index('boyin')]=nb-bo; qol=1-nb
        for nm,J,yy in(('o',OLD,y<.2),('h',ORQ,y>=.2)):
            for k,sd in(('L',x>=0),('R',x<0)):
                m=yy&sd; oz=np.zeros(len(p)); R_=[]; 
                for i,(zz,yj) in enumerate(J[:-1]): R_.append(ss(zz+(.10 if i==0 else .05),zz-(.12 if i==0 else .05),z))
                if nm=='o': R_[0]=R_[0]*ss(-.02,-.10,y-.05)
                else: R_[0]=ss(zz_:=J[0][0]+.12,J[0][0]-.22,z)*ss(.34,.54,y)
                pr=R_+[np.zeros(len(p))]
                for i in range(len(J)-1): w[:,O.index(nm+k+str(i+1))]+=np.where(m,(np.minimum.reduce(pr[:i+1])-np.minimum.reduce(pr[:i+2]) if i<len(J)-2 else np.minimum.reduce(pr[:i+1]))*qol,0)
        w[:,ta]=np.maximum(0,1-w.sum(1)); return w
    tp,tt=d['tana|p'],d['tana|t']; wt=og(tp); fr=lambda u,x0,y0,x1,y1:np.stack([x0+(x1-x0)*u[...,0],y0+(y1-y0)*u[...,1]],-1)
    # atlas 2048: tana 1216x1216 pastda chapda; anjom 2048x832 tepada; yol 832x1216 pastda o'ngda (v pastdan yuqoriga)
    S_=2048; kt=1216; R=np.zeros((S_,S_,3),'f'); N=np.full_like(R,127.5); N[...,2]=255; OR=np.zeros_like(R)
    for src,ar in(('ot',(0,S_-kt,kt,S_)),('ota',(0,0,S_,S_-kt))):
        for D_,f in((R,'r'),(N,'n'),(OR,'o')): D_[ar[1]:ar[3],ar[0]:ar[2]]=cv2.resize(rd(f't/{src}_{f}.jpg'),(ar[2]-ar[0],ar[3]-ar[1]),interpolation=cv2.INTER_AREA)
    OR[...,0]=0; OR[S_-kt:,:kt,0]=255 # r: yung (rangi o'zgaradi)
    S,Cc=soch(d,'ot',0,0,0,0,0)[:2]; im,x=soch_rasm(Cc,kt,S_-kt); R[S_-kt:,kt:]=im; OR[S_-kt:,kt:]=(128,140,0); g=np.gradient(gaussian_filter(x,(2,.6)),axis=1); N[S_-kt:,kt:,0]=(127.5-g/g.std()*28).clip(20,235)
    ko=(kt+8)/S_; uk=(1-6/S_,3/S_)
    R[-14:,-14:]=(6,4,4); OR[-14:,-14:]=(0,20,0); N[-14:,-14:]=(127.5,127.5,255) # ko'z
    U1=fr(d['tana|u'].astype(float),0,0,kt/S_,kt/S_); T0=payvand(tp,d['tana|n'],U1,wt,tt); ap=d['anjom|p']; tr=cKDTree(tp[::3]); wa=wt[::3][tr.query(ap)[1]]; 
    # egar va yopinchiq tanaga qattiq, yugan boshga
    k=(ap[:,1]>-.30)|(ap[:,2]<1.25); wa[k]=0; wa[k,0]=1
    A0=payvand(ap,d['anjom|n'],fr(d['anjom|u'].astype(float),0,kt/S_,1,1),wa,d['anjom|t'])
    def bog(p):
        w=wt[::3][tr.query(p)[1]].copy(); dm=(p[:,1]>.80)&(np.abs(p[:,0])<.25); s=ss(1.30,.95,p[:,2]); w[dm]=0; w[dm,O.index('dum1')]=(1-s)[dm]; w[dm,O.index('dum2')]=s[dm]; m=~dm; w[m]=0; t=ss(-.52,-.60,p[:,1])*ss(1.84,1.96,p[:,2]); w[m,O.index('bosh')]=t[m]; w[m,O.index('boyin')]=1-t[m]; q=m&(p[:,1]>-.42); f=ss(-.42,-.22,p[:,1]); w[q]*=(1-f[q])[:,None]; w[q,0]+=f[q]; return w
    uv=((kt+16)/S_,.02,1-20/S_,kt/S_-.01); QO,TO=soch_qism(S,Cc,uv,bog,900,5.,1500,vx=.010,bosq=.18,kes=5); ko_=[payvand(d[n+'|p'],d[n+'|n'],np.full((len(d[n+'|t']),3,2),1-6/S_),np.eye(no,dtype='f')[np.full(len(d[n+'|p']),O.index('bosh'))],d[n+'|t']) for n in('otkoz','otkoz.001')]; ko_=[(a[0],a[1],np.tile([1-6/S_,6/S_],(len(a[0]),1)).astype('f'),a[3],a[4]) for a in ko_]
    LO=[birga([yengil(T0,7500),yengil(A0,3600),QO,TO]+ko_),birga([yengil(T0,2100),yengil(A0,900),yengil(QO,420)]),birga([yengil(T0,620),yengil(A0,220),yengil(QO,110)]),birga([yengil(T0,240),yengil(A0,80),yengil(QO,50)])]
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
        yo=~np.isin(nm[q][d['tana|t'][:,0]],['yopich','ichhosh']); T=d['tana|t'][yo]; U=d['tana|u'][yo].astype(float); W_=1800; U=U*W_/S_; M0=payvand(p,d['tana|n'],U,w,T); tnq=nm[q][T[:,0]]; bs=np.isin(tnq,['bosh','koz']); ic=np.isin(tnq,['astar','yoqaich','ichhosh']); QB=[payvand(p,d['tana|n'],U[bs],w,T[bs]),payvand(p,d['tana|n'],U[~bs&~ic],w,T[~bs&~ic])]
        R=np.zeros((S_,S_,3),'f'); N=np.full_like(R,127.5); N[...,2]=255; OR=np.zeros_like(R)
        for D_,f in((R,'r'),(N,'n'),(OR,'o')): D_[S_-W_:,:W_]=cv2.resize(rd(f't/temur_{f}.png'),(W_,W_),interpolation=cv2.INTER_AREA)
        OR[...,0]=0; SL=(W_+10,0,S_-10,1300); SW=dict(po=(W_+20,1320),ol=(W_+80,1320),ch=(W_+140,1320),pt=(W_+20,1420))
        for (x,y),c,o in((SW['po'],(178,184,192),(0,60,250)),(SW['ol'],(196,146,66),(0,80,240)),(SW['ch'],(38,22,16),(0,170,0)),(SW['pt'],(16,15,18),(0,200,0))): R[y-8:y+50,x-8:x+50]=c; OR[y-8:y+50,x-8:x+50]=o; N[y-8:y+50,x-8:x+50]=(127.5,127.5,255)
        sw=lambda k:np.array([(SW[k][0]+20)/S_,1-(SW[k][1]+20)/S_])
        uvs=(SL[0]/S_,1-SL[3]/S_,SL[2]/S_,1-6/S_)
        P=[]; C_=[]; 
        for s in('soqol','moylov','soch'): x=d[s+'|p'].astype(float); e=d[s+'|t']; m=int(e[e[:,0]<40].max())+1; from scipy.sparse import coo_matrix; from scipy.sparse.csgraph import connected_components; ee=e[e.max(1)<400]; _,lb=connected_components(coo_matrix((np.ones(len(ee)*2),(np.r_[ee[:,0],ee[:,1]],np.r_[ee[:,1],ee[:,2]])),shape=(400,400))); m=np.bincount(lb)[0]; P.append((s,x.reshape(-1,m,3))); C_.append(d[s+'|c'].reshape(-1,3))
        im,x=soch_rasm(np.concatenate(C_),SL[3],SL[2]-SL[0]); R[:SL[3],SL[0]:SL[2]]=im; OR[:SL[3],SL[0]:SL[2]]=(128,150,0); g=np.gradient(gaussian_filter(x,(2,.6)),axis=1); N[:SL[3],SL[0]:SL[2],0]=(127.5-g/g.std()*28).clip(20,235)
        bo=lambda p:bir(len(p),'bosh'); HQ=[soch_qism(x,None,uvs,bo,nt,kn,qb,vx=.0045,bosq=bq) for (s,x),nt,kn,qb,bq in zip(P,(1100,160,420),(5.,4.,5.),(900,160,500),(.45,.3,.45))]
        x=d['pat|p'].astype(float); PT=payvand(x,d['pat|n'],np.tile(sw('pt'),(len(d['pat|t']),3,1)),bir(len(x),'bosh'),d['pat|t']); i=rn.choice(len(d['pat|t'])//2,900,replace=False); 
        SO=[birga([a for a,_ in HQ]+[b for _,b in HQ]),birga([yengil(a,k) for (a,_),k in zip(HQ,(260,60,140))]),birga([yengil(HQ[0][0],60),yengil(HQ[2][0],30)]),yengil(HQ[0][0],14)]
        # pat (qush pati): zich nuqtalardan qobiq
        qx=x.reshape(-1,3); v_,f_,n_,_=marching_cubes(gaussian_filter(np.histogramdd(qx,bins=[np.arange(qx[:,i].min()-.02,qx[:,i].max()+.02,.005) for i in range(3)])[0].astype('f').clip(0,4),.9),.5); v_=v_*.005+qx.min(0)-.02+.0025; vv=np.cross(v_[f_[:,1]]-v_[f_[:,0]],v_[f_[:,2]]-v_[f_[:,0]]); f_=f_ if (vv*n_[f_[:,0]]).sum()>0 else f_[:,::-1]; PQ=payvand(v_.astype('f'),n_,np.tile(sw('pt'),(len(f_),3,1)),bir(len(v_),'bosh'),f_)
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
        LO=[birga([yengil(QB[0],4200),yengil(QB[1],15000),QM,yengil(PQ,350),SO[0]]),birga([yengil(QB[0],900),yengil(QB[1],3600),QM,yengil(PQ,80),SO[1]]),birga([yengil(QB[0],160),yengil(QB[1],800),yengil(QM,60),yengil(PQ,20),SO[2]]),birga([yengil(QB[0],40),yengil(QB[1],220),yengil(QM,16),SO[3]])]
    else:
        tur,QT=QUROL.get(nom,(None,{})); p=d['kiyim|p'].astype(float); nk=len(p); q=d['qid'][:nk]; w=np.zeros((nk,no),'f'); tag={i:k for k,l in QT.items() for i in l}; hz=J['sonL'][2]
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
        W_=1536; F=(W_+6,300,S_-6,1018); SL=(W_+6,4,W_+330,290); KZ=(W_+340,4,S_-6,120); QO=(W_+340,130,S_-6,290)
        for D_,f in((R,'r'),(N,'n'),(OR,'o')): D_[:,:W_]=cv2.resize(rd(f't/{nom}_{f}.jpg'),(W_,1024),interpolation=cv2.INTER_AREA)
        OR[...,0]=0
        def bol(u,ar,im=None,bo=None): # tekstura bo'lagini atlasga
            a,b=u.reshape(-1,2).min(0)-.003,u.reshape(-1,2).max(0)+.003
            if im is not None: Hh,Ww=im.shape[:2]; c=im[max(0,int((1-b[1])*Hh)):int((1-a[1])*Hh)+1,max(0,int(a[0]*Ww)):int(b[0]*Ww)+1]; R[ar[1]:ar[3],ar[0]:ar[2]]=cv2.resize(c,(ar[2]-ar[0],ar[3]-ar[1]),interpolation=cv2.INTER_AREA)
            v=(u-a)/(b-a); return np.stack([(ar[0]+v[...,0]*(ar[2]-ar[0]))/S_,1-(ar[3]-v[...,1]*(ar[3]-ar[1]))/1024],-1)
        OR[F[1]:F[3],F[0]:F[2],1]=125; OR[KZ[1]:KZ[3],KZ[0]:KZ[2],1]=30; OR[QO[1]:QO[3],QO[0]:QO[2],1]=140
        ut=bol(d['teri|u'].astype(float),F,ft)
        kc=d['koz|c'] if 'koz|c' in d.files else None; uk=bol(d['koz|u'].astype(float),KZ,ft)
        th=np.median(ft[int(ft.shape[0]*.45):int(ft.shape[0]*.6),int(ft.shape[1]*.3):int(ft.shape[1]*.7)].reshape(-1,3),0); 
        v=d['teri|u'].reshape(-1,2); im=ft[((1-v[:,1])*ft.shape[0]).astype(int).clip(0,ft.shape[0]-1),(v[:,0]*ft.shape[1]).astype(int).clip(0,ft.shape[1]-1)]; th=np.median(im[im.mean(1)>np.quantile(im.mean(1),.5)],0); R[QO[1]:QO[3],QO[0]:QO[2]]=th*.92+rn.normal(0,3,(QO[3]-QO[1],QO[2]-QO[0],1))
        S,Cc=soch(d,nom,0,0,0,0,0)[:2]; im,x=soch_rasm(Cc,SL[3]-SL[1],SL[2]-SL[0]); R[SL[1]:SL[3],SL[0]:SL[2]]=im; OR[SL[1]:SL[3],SL[0]:SL[2]]=(128,150,0); g=np.gradient(gaussian_filter(x,(2,.6)),axis=1); N[SL[1]:SL[3],SL[0]:SL[2],0]=(127.5-g/g.std()*28).clip(20,235)
        uK=d['kiyim|u'].astype(float); uK=np.stack([uK[...,0]*W_/S_,uK[...,1]],-1); K0=payvand(p,d['kiyim|n'],uK,w,d['kiyim|t']); 
        it=np.isin(q[d['kiyim|t'][:,0]],[i for i in range(len(d['lv'])) if d['lv'][i]==4]); KI=payvand(p,d['kiyim|n'],uK[it],w,d['kiyim|t'][it]); KA=payvand(p,d['kiyim|n'],uK[~it],w,d['kiyim|t'][~it])
        T0=payvand(tp,d['teri|n'],ut,wt,d['teri|t']); Z0=payvand(d['koz|p'],d['koz|n'],uk,bir(len(d['koz|p']),'bosh'),d['koz|t']); QO_=[]
        for n in('qolb','qolb.001'): a=d[n+'|p']; k='L' if a[:,0].mean()>J['tos'][0] else 'R'; u=np.zeros((len(d[n+'|t']),3,2))+[(QO[0]+QO[2])/2/S_,1-(QO[1]+QO[3])/2/1024]; u=u+(a[d[n+'|t']][...,[0,2]]-a[:,[0,2]].mean(0))*.25; QO_.append(payvand(a,d[n+'|n'],u,bir(len(a),'qol'+k),d[n+'|t']))
        ky=cKDTree(p); 
        def bog(x): b=bir(len(x),'bosh'); m=x[:,2]<J['boyin'][2]-.03; m&=~((np.abs(x[:,0]-J['boyin'][0])<.12*h)&(x[:,1]<.02)&(x[:,2]>J['boyin'][2]-.24*h)); b[m]=w[ky.query(x[m])[1]] if m.any() else b[m]; return b
        QS,TS=soch_qism(S,Cc,(SL[0]/S_+.004,1-SL[3]/1024+.01,SL[2]/S_-.004,1-SL[1]/1024-.01),bog,min(700,len(S)),4.5,900,vx=.0055,bosq=.4)
        ni=min(1600,len(KI[4])) if it.any() else 0
        LO=[birga([yengil(KA,5600),yengil(KI,1300),yengil(T0,2300),Z0 if 0 else yengil(Z0,160)]+[yengil(a,330) for a in QO_]+[QS,TS]),birga([yengil(KA,1700),yengil(KI,340),yengil(T0,520)]+[yengil(a,90) for a in QO_]+[yengil(QS,260)]),birga([yengil(KA,440),yengil(KI,80),yengil(T0,90)]+[yengil(a,16) for a in QO_]+[yengil(QS,60)]),birga([yengil(KA,125),yengil(KI,20),yengil(T0,18),yengil(QS,14)])]
        # jamoa rangi: ust kiyimning asosiy rangi
        if nom in('nayza','qilich','bahodir','kamon','chavandoz','amir'):
            L=cv2.cvtColor((R[:,:W_]/255).astype('f'),cv2.COLOR_RGB2LAB); us=uK[~it][np.isin(q[d['kiyim|t'][~it][:,0]],[i for i in range(len(d['lv'])) if d['nm'][i] in('tana','yengL','yengR','yop')])]; uu=us.mean(1); s=L[((1-uu[:,1])*1024).astype(int).clip(0,1023),(uu[:,0]*S_).astype(int).clip(0,W_-1)]; ch=np.hypot(s[:,1],s[:,2]); s2=s[(ch>12)]; _,lb,cc=cv2.kmeans(s2[:,1:].astype('f'),3,None,(3,30,.1),4,cv2.KMEANS_PP_CENTERS); n_=np.bincount(lb.ravel(),minlength=3); k=np.argmax(n_*np.hypot(*cc.T)); dd=np.linalg.norm(L[...,1:]-cc[k],axis=2); mk=ss(17,8,dd); mk[:int(0)]=0; OR[:,:W_,0]=gaussian_filter(mk,1.2)*255; print('jamoa',cc[k].round(),n_)
    OD=H.Odam(J,set(TUT.get(nom,'')),qR,qL); OD.tur=tur; 
    _,OH=H.ot_kinem(yur,dict(JO,o1=(1,0),o2=(1,0),o3=(1,0),h1=(1,0),h2=(1,0),h3=(1,0),h4=(1,0))); e=egar(); C=H.odam_klip(OD,OH,e)
    jang=nom in('nayza','qilich','bahodir','kamon','chavandoz','temur'); kl=[k for k in H.KLIP if jang or k in('tik','yur','yugur','yiqil','ish','gap','otir','ottik','otyur','otyort','otchop')]
    A=H.tekstura(C,kl); saqla_r(nom,R,N,OR); yoz(nom,LO,A,J,kl)
print(nom,'uchburchak',[len(m[4]) for m in LO],'nuqta',[len(m[0]) for m in LO],'A',A[0].shape)
