def kulrang(): # butun rasm qatoridagi haqiqiy fon rangi: gavda orasidagi kulrang tirqishlar ham fon
    f=cv2.GaussianBlur(I1.astype('f'),(3,3),0); g=f.mean(2); t=(f.max(2)-f.min(2)<9)&(cv2.blur(np.abs(cv2.Laplacian(g,cv2.CV_32F)),(7,7))<2.2)&(g>45); b=np.array([np.median(g[y][t[y]]) if t[y].sum()>40 else np.nan for y in range(len(g))]); i=np.arange(len(b)); k=~np.isnan(b); b=cv2.GaussianBlur(np.interp(i,i[k],b[k]).astype('f').reshape(-1,1),(1,31),0); r=(t&(np.abs(g-b)<13)).astype('u1'); r=cv2.morphologyEx(r,cv2.MORPH_OPEN,np.ones((5,5))); r=cv2.dilate(r,np.ones((9,9)))[y0:y1,x0:x1]>0; q=((f.max(2)-f.min(2)<13)&(np.abs(g-b)<19))[y0:y1,x0:x1]; q[:,30:-30]=0; q=cv2.dilate(cv2.morphologyEx(q.astype('u1'),cv2.MORPH_OPEN,np.ones((3,3))),np.ones((5,5)))>0; return r|q
s=2; W_,H_=x1-x0,y1-y0; I2=cv2.resize(I4[y0*4:y1*4,x0*4:x1*4],(W_*s,H_*s),interpolation=cv2.INTER_AREA).astype('f'); fon=(niqob(I1[y0:y1,x0:x1])>0)&~kulrang(); fon4=cv2.erode(niqob(I1[y0:y1,x0:x1]),np.ones((2,2))); fon=cv2.morphologyEx(fon.astype('u1'),cv2.MORPH_OPEN,np.ones((5,5))); nl,lb_,st_,_=cv2.connectedComponentsWithStats(fon); fon=(lb_==1+st_[1:,4].argmax()).astype('u1')|(fon&(np.arange(y0,y1)<LM[10,1])[:,None]); fon=cv2.erode(fon,np.ones((3,3)))
if 'chegara' in K: q=ip(K['chegara'],np.arange(y0,y1)); X_=np.arange(x0,x1)[None]; fon=fon*((X_>=q[:,:1])&(X_<=q[:,1:]))
def mato_yas(h,w): # yopinchiq matosi: rasmdagi toza bo'lakdan, burma soyasi va pastki hoshiya bilan
    a,b,c,d=K['yopt']; t=I2[(b-y0)*s:(d-y0)*s,(a-x0)*s:(c-x0)*s]; md=np.median(t.reshape(-1,3),0)
    if 'yoph' in K: t=t-cv2.GaussianBlur(t,(0,0),14)+md; t=np.concatenate([t,t[::-1]]); t=np.concatenate([t,t[:,::-1]],1); r=np.tile(t,(h//t.shape[0]+1,w//t.shape[1]+1,1))[:h,:w]
    else: q=rn.normal(0,1,(h,w)).astype('f'); q=cv2.GaussianBlur(q,(0,0),sigmaX=.7,sigmaY=3)*2+cv2.GaussianBlur(q,(0,0),sigmaX=3,sigmaY=.7)*.7+cv2.GaussianBlur(q,(0,0),9)*9; r=md*(1+.09*q[...,None])
    x=np.linspace(0,1,w); r=r*(1+.22*np.sin(x*40+2*np.sin(x*9))+.10*np.sin(x*83))[None,:,None]
    if 'yoph' in K: a,b,c,d=K['yoph']; e=I2[(b-y0)*s:(d-y0)*s,(a-x0)*s:(c-x0)*s]; e=np.concatenate([e,e[:,::-1]],1); e=np.tile(e,(1,w//e.shape[1]+1,1))[:,:w]; r[-len(e):]=e*1.25
    return r
P2=lambda p:np.c_[p[:,0]-x0,p[:,1]-y0]*4
# --- qaysi joyda qaysi qism ustda turibdi
FX=[];FD=[];FI=[]
for q in QS:
    t=q['p'][q['f']]; FX.append(t[...,:2]); FD.append(t[...,2].mean(1)); FI.append(np.full(len(t),q['lv']+1))
hf4=np.array([f if len(f)==4 else f+[f[-1]] for f in hf]); t=HP[hf4]; FX.append(t[...,:2]); FD.append(t[...,2].mean(1)); FI.append(np.full(len(t),8))
for p,f,_ in qollar: f=np.array(f); t=p[f]; FX.append(t[...,:2]); FD.append(t[...,2].mean(1)); FI.append(np.full(len(t),9))
FX=((np.concatenate(FX)-[x0,y0])*16).round().astype('i4'); FD=np.concatenate(FD); FI=np.concatenate(FI); idm=np.zeros((H_,W_),'u1'); oz={}
for i in np.argsort(FD): cv2.fillConvexPoly(idm,FX[i],int(FI[i]),shift=4)
for g in range(6):
    if (FI==g+1).any():
        o_=np.zeros((H_,W_),'u1'); [cv2.fillConvexPoly(o_,x,1,shift=4) for x in FX[FI==g+1]]; oz[g]=o_
# soqol gavdani to'sgan joy
soq=K.get('soqol','q' if tur=='erkak' else None); uz=K.get('uz',1.)
sm=np.zeros((H_,W_),'u1')
if soq: c=LM[152]-[x0,y0]; cv2.ellipse(sm,(int(c[0]),int(c[1])-4),(int(17+5*uz),int(8+15*uz)),0,0,360,1,-1)
# --- har qatlam teksturasi: to'silgan joylar ko'zgu aksi va atrofidan to'ldiriladi
QT={}; k1=cv2.resize(I2,(W_,H_),interpolation=cv2.INTER_AREA); toq=(k1.max(2)-k1.min(2))<46; yorq=k1.mean(2)<112; ter0=np.median(k1[LM[[50,280,205,425],1].astype(int)-y0,LM[[50,280,205,425],0].astype(int)-x0],0); yq_=cv2.dilate((idm==9).astype('u1'),np.ones((45,45))); tr=k1/(k1.sum(2,keepdims=True)+1); qm=((np.abs(tr-ter0/ter0.sum()).max(2)<.045)&(k1.sum(2)>.45*ter0.sum())&(yq_>0)).astype('u1'); qm=cv2.dilate(cv2.morphologyEx(qm,cv2.MORPH_OPEN,np.ones((5,5))),np.ones((9,9)))
yo=np.arange(H_)+y0; mx=ip(tk,yo).mean(1)-x0
for g,o_ in oz.items():
    boshqa=(idm!=g+1)&(idm>0); boshqa=cv2.dilate(boshqa.astype('u1'),np.ones((9,9)) if g in(2,1) else np.ones((3,3))); ok=((fon4 if g==4 else fon)>0)&(boshqa==0)&~((sm>0)&(g!=3)&(g!=4)); need=cv2.dilate(o_,np.ones((9,9)))>0; ok&=~((qm>0)&(g in((2,) if 'yalang' in K else (2,3))))
    for a0,b0,a1,b1 in K.get('yoqq',[]) if g in(1,2) else []: ok[b0-y0:b1-y0,max(a0-x0,0):a1-x0]=False
    if 'yoqn' in K and g==2:
        for q in K['narsa']: a=np.array([[r[0],r[1]] for r in q['q']]) if 'q' in q else np.array([[r[i],r[0]] for r in q['l'] for i in(1,2)]); a0,b0=np.maximum(a.min(0)-14-[x0,y0],0).astype(int); a1,b1=(a.max(0)+14-[x0,y0]).astype(int); ok[b0:b1,a0:a1]=False
    pass; ok&=(~yorq|(g!=0)) if 'oqmato' in K else True; ok&=(toq|(g!=5)); im=I2.copy(); okk=cv2.resize(ok.astype('u1'),(W_*s,H_*s),interpolation=cv2.INTER_NEAREST)>0
    if g==2:
        X,Y=np.meshgrid(np.arange(W_*s),np.arange(H_*s)); Xm=(2*np.repeat(mx,s)[:,None]*s-X).round().astype(int); in_=(Xm>=0)&(Xm<W_*s); Xc=Xm.clip(0,W_*s-1); al=in_&okk[Y,Xc]&~okk; w=cv2.GaussianBlur(okk.astype('f'),(0,0),2.5)[...,None]; mir=im[Y,Xc]; im=np.where(al[...,None],mir,im); okk=okk|al
    nd=cv2.resize(need.astype('u1'),(W_*s,H_*s),interpolation=cv2.INTER_NEAREST)>0; hol=nd&~okk
    if okk[nd].any():
        kich=cv2.resize(im.clip(0,255).astype('u1'),(W_,H_),interpolation=cv2.INTER_AREA); hk=cv2.resize(hol.astype('u1'),(W_,H_),interpolation=cv2.INTER_NEAREST); hk2=((hk>0)|~(cv2.resize(okk.astype('u1'),(W_,H_),interpolation=cv2.INTER_NEAREST)>0)).astype('u1'); fl=cv2.inpaint(kich,hk2,4,cv2.INPAINT_TELEA) if hk.sum()<.75*need.sum() else kich
        # teshik chetidan ko'zgu aksi: to'qima saqlanadi
        from scipy.ndimage import distance_transform_edt
        kk0=cv2.resize((hk2==0).astype('u1'),(W_*s,H_*s),interpolation=cv2.INTER_NEAREST)>0; kk0=cv2.erode(kk0.astype('u1'),np.ones((3,3)))>0; dm,(iy,ix)=distance_transform_edt(~kk0,return_indices=True); Yg,Xg=np.mgrid[:H_*s,:W_*s]; ry,rx=(2*iy-Yg).clip(0,H_*s-1),(2*ix-Xg).clip(0,W_*s-1); yax=kk0[ry,rx]&(dm<70); aks=im[np.where(yax,ry,iy),np.where(yax,rx,ix)]; ak=np.clip(1.25-dm/90,0,1)*cv2.GaussianBlur(yax.astype('f'),(0,0),2)
        # uzoq teshiklar: eng yaqin to'g'ri nuqta rangi + to'qima
        fl=cv2.resize(fl,(W_*s,H_*s),interpolation=cv2.INTER_CUBIC).astype('f'); fl+=cv2.GaussianBlur(rn.normal(0,1,(H_*s,W_*s)).astype('f'),(0,0),1.3)[...,None]*14; fl=fl*(1-ak[...,None])+aks*ak[...,None]; a_=cv2.GaussianBlur(hol.astype('f'),(0,0),1.)[...,None]; a_=np.maximum(a_,hol[...,None]); fl=mato_yas(H_*s,W_*s) if g==0 else fl; im=im*(1-a_)+fl*a_
    QT[g]=im.clip(0,255)
# --- orqa tomonlar: bitta yon matodan simmetrik yoyiladi, narigi yonga silliq o'tadi
def pishir(q):
    o=q['orqa']; y=np.arange(o['y'][0],o['y'][-1],1/s); w=np.interp(y,o['y'],o['w']); cx=np.interp(y,o['y'],o['cx']); N=int(w.max()*s*1.9); b=np.linspace(64,296,N); d=np.where(b<=180,b,360-b); s9=np.sin(np.radians(64)); g=(d-64)/116; nz=1 if q.get('nm')=='bosh' else K.get('nz',3); g=1-np.abs(1-np.mod(g*nz,2)) if nz>1 else g # yon matodan ko'zgu-ko'zgu: cho'zilmaydi
    def tom(sg,x0): x0=np.minimum(np.maximum(np.interp(y,o['y'],x0),K.get('xb',.42) if nz>1 else 0),s9-.12)[:,None]; X=cx[:,None]+sg*w[:,None]*(s9+(x0-s9)*g[None])*.93; return cv2.remap(QT[q['lv']].astype('f'),((X-x0_)*s).astype('f'),np.repeat(((np.clip(y,o['y'][0]+1.5,o['y'][-1]-2.5)-y0)*s)[:,None],N,1).astype('f'),cv2.INTER_LINEAR,borderMode=cv2.BORDER_REPLICATE)
    x0_=x0
    if q.get('nm')=='yop' and q['lv']==0: r=mato_yas(len(y),N); e_=(ss(80,64,b)+ss(280,296,b))[None,:,None]; v_=tom(1,o['o'][0])*(b<180)[None,:,None]+tom(-1,o['o'][1])*(b>=180)[None,:,None]; q['tex']=r*(1-e_)+v_*e_; return q['tex']
    O_,C_=tom(1,o['o'][0]),tom(-1,o['o'][1]); f=ss(118,66,b)[None,:,None] if o['yon']=='c' else ss(242,294,b)[None,:,None]; f=f*f*(3-2*f)
    if nz>1:
        def tek(t): l=cv2.GaussianBlur(t.mean(2),(0,0),sigmaX=26,sigmaY=6); return t*np.clip(np.median(l,1,keepdims=True)/(l+4),.6,1.7)[...,None]
        O_,C_=tek(O_),tek(C_)
    r=O_*f+C_*(1-f) if o['yon']=='c' else C_*f+O_*(1-f); q['tex']=r; return r
# --- atlas
RANG=[]; 
def rangi(c):
    c=tuple(c)
    if c not in RANG: RANG.append(c)
    return RANG.index(c)
bx={}; xx=0; hmax=0
for g,o_ in oz.items():
    yy,xs=np.where(cv2.dilate(o_,np.ones((7,7)))); b_=(xs.min(),yy.min(),xs.max()+1,yy.max()+1); bx[g]=(xx,b_); xx+=(b_[2]-b_[0])*s+8; hmax=max(hmax,(b_[3]-b_[1])*s)
ORQ=[q for q in QS if 'orqa' in q]
for q in ORQ: t=pishir(q); q['ox']=xx; xx+=t.shape[1]+8; hmax=max(hmax,t.shape[0])
AW,AH=xx,hmax+24; A_=np.full((AH,AW,3),60,'f'); OR=np.zeros((AH,AW,3),'f'); OR[...,0]=255; OR[...,1]=205; NQ=np.zeros((AH,AW),'f'); REL={}
for g,(ox,b_) in bx.items():
    t=QT[g][b_[1]*s:b_[3]*s,b_[0]*s:b_[2]*s]; h_,w_2=t.shape[:2]; A_[:h_,ox:ox+w_2]=t; L_=QT[g].mean(2); NQ[:h_,ox:ox+w_2]=(L_-cv2.GaussianBlur(L_,(0,0),10))[b_[1]*s:b_[3]*s,b_[0]*s:b_[2]*s]; REL[g]=cv2.GaussianBlur(L_,(0,0),3)-cv2.GaussianBlur(L_,(0,0),26)
    M_=np.zeros((H_*s,W_*s),'f')
    if g==2:
        for a,b,c,d in K.get('met',[]): M_[int(a-y0)*s:int(b-y0)*s,int(c-x0)*s:int(d-x0)*s]=1
    if g==3:
        if K.get('parda') and K['parda'][2]=='met': b=K['bosh']; M_[int(b[0][0]-y0)*s:int(b[-1][0]+4-y0)*s,int(b[-1][1]-8-x0)*s:int(b[-1][2]+8-x0)*s]=1; pr=K['parda'][0]; a=[r for r in pr]; M_[int(a[0][0]-y0)*s:int(a[-1][0]-y0)*s,int(min(r[1] for r in a)-x0)*s:int(max(r[2] for r in a)-x0)*s]=.8
        if nom in('amir',): b=K['bosh']; M_[int(b[0][0]-y0)*s:int(b[-1][0]+3-y0)*s,int(b[-1][1]-8-x0)*s:int(b[-1][2]+8-x0)*s]=1
        for a,b in K.get('armet',[]): M_[int(a-y0)*s:int(b-y0)*s]=.8
    if g==4:
        z_=np.zeros((H_*s,W_*s),'f')
        for q in QS:
            if q.get('met') and q['lv']==4: [cv2.fillConvexPoly(z_,((x[:,:2]-[x0,y0])*s*16).round().astype('i4'),1.,shift=4) for x in q['p'][q['f']]]
        M_=z_
    if M_.any(): l=L_/255; me_=M_*ss(.16,.38,l); me_=cv2.GaussianBlur(me_.astype('f'),(0,0),1); t=me_[b_[1]*s:b_[3]*s,b_[0]*s:b_[2]*s]; OR[:h_,ox:ox+w_2,2]=t*235; OR[:h_,ox:ox+w_2,1]=205-t*115
for q in ORQ:
    t=q['tex']; h_,w_2=t.shape[:2]; ox=q['ox']; A_[:h_,ox:ox+w_2]=t; L_=t.mean(2); NQ[:h_,ox:ox+w_2]=L_-cv2.GaussianBlur(L_,(0,0),10)
    if q['lv']==2:
        for a,b,c,d in K.get('met',[]):
            if d-c>100: i0,i1=int(a-q['orqa']['y'][0])*s,int(b-q['orqa']['y'][0])*s; me_=ss(.16,.38,cv2.GaussianBlur(L_/255,(0,0),1))[i0:i1]; OR[i0:i1,ox:ox+w_2,2]=me_*235; OR[i0:i1,ox:ox+w_2,1]=205-me_*115
    if q.get('nm')=='parda' and K['parda'][2]=='met': OR[:h_,ox:ox+w_2,2]=ss(.16,.38,L_/255)*190
gx,gy=cv2.Sobel(cv2.GaussianBlur(NQ,(0,0),.8),cv2.CV_32F,1,0),cv2.Sobel(cv2.GaussianBlur(NQ,(0,0),.8),cv2.CV_32F,0,1); n_=np.stack([-gx/150,gy/150,np.ones_like(gx)],-1); n_/=np.linalg.norm(n_,axis=2,keepdims=True)
def uvq(q):
    if q.get('c') is not None: i=rangi(q['c']); return np.tile([(i*20+10)/AW,1-(hmax+14)/AH],(len(q['p']),1))
    ox,b_=bx[q['lv']]; u=((q['uv']-[x0,y0]-[b_[0],b_[1]])*s).clip([2,2],[(b_[2]-b_[0])*s-3,(b_[3]-b_[1])*s-3]); return np.c_[(ox+u[:,0])/AW,1-u[:,1]/AH]
def rang_ol(lv,uv): u=((uv-[x0,y0])*s).round().astype(int); return QT[lv][u[:,1].clip(0,H_*s-1),u[:,0].clip(0,W_*s-1)][:,::-1]/255
lin=lambda c:np.asarray(c)**2.2
M_=lambda p:np.c_[(p[:,0]-cxu)*m,-p[:,2]*m,(sole-p[:,1])*m]
def nor(p,f): t=p[f]; n=np.cross(t[:,2]-t[:,0],t[:,3]-t[:,1]); N=np.zeros_like(p); [np.add.at(N,f[:,i],n) for i in range(4)]; return N/(np.linalg.norm(N,axis=1,keepdims=True)+1e-12)
P_=[];F_=[];U_=[];c0=0; MO=[]
for q in QS:
    p=q['p']; f=q['f']
    n=nor(M_(p),f); n=np.c_[n[:,0],-n[:,2],-n[:,1]] # px fazosida normal
    if q['lv'] in(1,2,3,5) and q.get('c') is None:
        u=((q['uv']-[x0,y0])*s).round().astype(int); r=REL[q['lv']][u[:,1].clip(0,H_*s-1),u[:,0].clip(0,W_*s-1)]; p=p+n*(np.tanh(r/38)*(1.5 if q.get('nm')!='bosh' else .8))[:,None]
    P_.append(M_(p)); F_.append(f+c0); u=uvq(q)[f]
    if 'orqa' in q: # yuz bo'yicha uv
        o=q['orqa']; aa=np.degrees(o['a']).ravel(); yq=o['yq']; nn=o['a'].shape[1]; n0=len(aa); af=aa[np.minimum(f,n0-1)]; or_=((af.min(1)>=63.8)&(f.max(1)<n0)); t=q['tex']; uu=np.stack([(q['ox']+2+(af-64)/232*(t.shape[1]-5))/AW,1-((np.repeat(yq,nn)[np.minimum(f,n0-1)]-o['y'][0])*s).clip(2,t.shape[0]-3)/AH],-1); u=np.where(or_[:,None,None],uu,u)
    U_.append(u.reshape(-1,2)); c0+=len(p); q['n']=n; q['p']=p
A8=A_.clip(0,255); 
for i,c in enumerate(RANG): A8[hmax+4:,i*20:i*20+20]=np.array(c)[::-1]**(1/2.2)*255
D_=W0+'t/'+nom; os_=__import__('os'); os_.makedirs(W0+'t',exist_ok=True); os_.makedirs(W0+'m',exist_ok=True); kk_=min(1,2048/max(AW,AH)); rs=lambda a:cv2.resize(a.astype('u1'),None,fx=kk_,fy=kk_,interpolation=cv2.INTER_AREA) if kk_<1 else a.astype('u1')
cv2.imwrite(D_+'_r.jpg',rs(A8),[1,90]); cv2.imwrite(D_+'_n.jpg',rs((n_[...,::-1]*127.5+127.5)),[1,80]); cv2.imwrite(D_+'_o.jpg',rs(OR[...,::-1]),[1,85])
mk=mat('kiyim',im=D_+'_r.jpg',nor=D_+'_n.jpg',orm=D_+'_o.jpg',ikki=True); ko=obj('kiyim',np.concatenate(P_),np.concatenate(F_),mk,luv=np.concatenate(U_))
# --- yuz terisi: rasm yuzi MakeHuman teri rasmiga ko'chiriladi
OV=[10,338,297,332,284,251,389,356,454,323,361,288,397,365,379,378,400,377,152,148,176,149,150,136,172,58,132,93,234,127,162,21,54,103,67,109]
wm=np.zeros((H_*4,W_*4),'f'); cv2.fillPoly(wm,[((LM[OV]-[x0,y0])*4).round().astype('i4')],1.); to=cv2.dilate(np.isin(idm,[1,4,5,6]).astype('u1'),np.ones((3,3))); wm*=1-cv2.resize(to,(W_*4,H_*4),interpolation=cv2.INTER_NEAREST); wm=cv2.erode(wm,np.ones((9,9))); wm=cv2.GaussianBlur(wm,(0,0),5); wm=ss(.35,1,wm).astype('f')
def smp(im,X,Y): return cv2.remap(im,((X-x0)*4+1.5).astype('f'),((Y-y0)*4+1.5).astype('f'),cv2.INTER_LINEAR,borderMode=cv2.BORDER_REPLICATE)
IC=I4[y0*4:y1*4,x0*4:x1*4].astype('f'); te=cv2.imread(S0+'tn/t/teri.jpg'); TW=te.shape[0]; a_=huv.min(0)-.004; b_=huv.max(0)+.004; N_=1024; te=te[int((1-b_[1])*TW):int((1-a_[1])*TW),int(a_[0]*TW):int(b_[0]*TW)]; te=cv2.resize(te,(N_,int(N_*(b_[1]-a_[1])/(b_[0]-a_[0]))),interpolation=cv2.INTER_AREA).astype('f'); TH=te.shape[0]; h2=(huv-a_)/(b_-a_)
g_=(hn[li][:,1]<-.10)&(hp[li][:,1]<.0); _,ix=np.unique((huv[g_]*1e6).astype(int),axis=0,return_index=True); uu=h2[g_][ix]*[N_,TH]; vv=li[g_][ix]; X,Y=np.meshgrid(np.arange(N_)+.5,np.arange(TH)+.5); q=LinearNDInterpolator(uu,np.c_[HP[vv][:,:2],hn[vv][:,1]])(np.c_[X.ravel(),TH-Y.ravel()]); bor=~np.isnan(q[:,0]); q=np.nan_to_num(q,nan=0.); px_,py_=q[:,0].reshape(TH,N_),q[:,1].reshape(TH,N_)
dn=cKDTree(h2[~g_]*[N_,TH]).query(np.c_[X.ravel(),TH-Y.ravel()])[0]>cKDTree(uu).query(np.c_[X.ravel(),TH-Y.ravel()])[0]-3
ww=smp(wm,px_,py_)*ss(.18,.45,-q[:,2]).reshape(TH,N_)*bor.reshape(TH,N_)*dn.reshape(TH,N_); ww=ww*ww*(3-2*ww); rr=smp(IC,px_,py_)
lu=rr.mean(2); yn=np.r_[LM[[50,280,205,425,118,347]]]; ter=np.median(smp(IC,yn[:,0].reshape(-1,1),yn[:,1].reshape(-1,1)).reshape(-1,3),0); tn_=(ww>.4)&(np.abs(lu-ter.mean())<40); nis=.94*np.minimum(np.median(rr[tn_],0) if tn_.sum()>50 else ter,[100,128,172])/np.median(te[tn_] if tn_.sum()>50 else te.reshape(-1,3),axis=0); te=te*nis; te=te*(1-ww[...,None])+rr*ww[...,None]; te[-12:,:12]=ter*.95; cv2.imwrite(D_+'_t.jpg',te.clip(0,255).astype('u1'),[1,90])
mt=mat('teri',im=D_+'_t.jpg',r=.6); tt=mt.node_tree; bs=tt.nodes['Principled BSDF']; mx_=tt.nodes.new('ShaderNodeMix'); mx_.data_type='RGBA'; mx_.blend_type='MULTIPLY'; mx_.inputs[0].default_value=1; vc_=tt.nodes.new('ShaderNodeVertexColor'); vc_.layer_name='Col'; es_=bs.inputs['Base Color'].links[0].from_socket; tt.links.new(es_,mx_.inputs[6]); tt.links.new(vc_.outputs[0],mx_.inputs[7]); tt.links.new(mx_.outputs[2],bs.inputs['Base Color']); z0=hp0[:,2]-T; hx=np.abs(hp0[:,0]); hy=hp0[:,1]
VIS=smp(wm,HP[:,0].reshape(-1,1),HP[:,1].reshape(-1,1)).ravel()*ss(.18,.45,-hn[:,1]); ran=smp(IC,HP[:,0].reshape(-1,1),HP[:,1].reshape(-1,1)).reshape(-1,3); lum=ran.mean(1)
sj=bosh.soqol_joy(hp0,hn0,T)*~((hx>.068)&(hy>-.016)) if soq else 0*hx; mj=bosh.moylov_joy(hp0,hn0,T) if soq else 0*hx; qor=ss(ter.mean()*.78,ter.mean()*.45,lum); 
if soq=='q': f_v=VIS>.3; sj=np.where(f_v,np.maximum(sj,.0)*qor,sj*(1 if nom not in('xitoy','kamon','chavandoz','usmonli') else .0)); mj=mj*qor
elif soq: mj=mj*1.
soch=((z0>-.035)&(z0<.12)&(hx>.02)&~((hx>.0705)&(hy<-.010)&(z0<.026)&(hy>-.060))).astype(float)*ss(-.080-.2*np.clip(z0-.02,0,1),-.066-.2*np.clip(z0-.02,0,1),hy); soch=np.maximum(soch,(tur!='erkak')*ss(.050,.064,z0)*(hy<0)*ss(.02,.0,z0*0)); soch=np.where(hy>.0,ss(-.066,-.040,z0)*(z0<.12)*~((hx>.0705)&(z0<.026)),soch)
if soq is None: sj=sj*0; 
kul=soq in('oq','kul'); fq=np.array([.62,.60,.58]) if soq=='oq' else np.array([.42,.40,.38]) if soq=='kul' else np.array([.16,.14,.14]); C=np.ones((len(hp),3)); C*=1-(1-fq)*(np.maximum(sj,soch)*(1-VIS))[:,None]
bo=obj('teri',M_(HP),hf,mt,luv=h2,C=C); 
for p,f,_ in qollar: obj('qolb',M_(p),f,mt,luv=np.tile([6/N_,6/TH],(sum(len(a) for a in f),1)),C=np.ones((len(p),3)))
def qk(M): # teriga nuqta rangini ulash
    t=M.node_tree; x=t.nodes.new('ShaderNodeVertexColor'); x.layer_name='Col'
# --- tuklar
F3=np.array([[f[0],f[1],f[2]] for f in hf]+[[f[0],f[2],f[3]] for f in hf if len(f)>3]); HM=M_(HP); HNm=hn; TP=[];TF=[];TC=[];tc=0
def tukqo(p,Y,en,c0_,c1_,seg):
    global tc
    v,f,c=bosh.tola(p,Y,en,c0_,c1_,seg); TP.append(v); TF.append(f+tc); TC.append(c); tc+=len(v)
if soq:
    asos=np.median(ran[(VIS>.5)&(np.maximum(sj,mj)>.5)],0)[::-1]/255 if ((VIS>.5)&(np.maximum(sj,mj)>.5)).sum()>8 else np.array([.10,.08,.07]); asos=lin(asos)*(.85 if not kul else 1.); L_x=lambda X:np.interp(X,[0,.02,.045,.065,.075],[.013*uz**2.2,.011*uz**1.8,.007*uz,.005,.004]); kk=np.linspace(0,1,4); kg=1/sk/m
    def soqolla(w,n,uzl,D,E,ch,en):
        if w.sum()<1: return
        p,q=bosh.namuna(HM,F3,HNm,w,n); i=cKDTree(HM).query(p)[1]; X=hx[i]; sg=np.sign(hp0[i,0]); d=D(q,sg,X)+rn.normal(0,ch,(n,3)); d/=np.linalg.norm(d,axis=1,keepdims=True); l=uzl(X)*rn.uniform(.65,1.15,n); Y=p[:,None]-q[:,None]*.0004+l[:,None,None]*(d[:,None]*kk[None,:,None]+E(q,sg,X)[:,None]*(kk**2*.45)[None,:,None]); c=asos*rn.uniform(.6,1.5,(n,1)); 
        if soq=='kul': mq=rn.random(n)<.45; c[mq]=np.array([.38,.36,.33])*rn.uniform(.6,1.2,(mq.sum(),1))
        if soq=='oq': c=np.array([.62,.59,.54])*rn.uniform(.55,1.25,(n,1))
        tukqo(p,Y,rn.uniform(*en,n),c*.8,c*1.1,3)
    soqolla(sj,5200 if uz==1 else 6500,L_x,lambda q,s_,X:q*.55+np.c_[-s_*.02,np.where(X>.05,-.22,-.10),np.full(len(q),-.78)],lambda q,s_,X:np.c_[-s_*.5*np.clip(X/.04,0,1),np.full(len(q),.10),np.full(len(q),-.6)],.16,(.0005,.0009))
    soqolla(mj,1300,lambda X:np.interp(X,[0,.012,.03],[.007,.011,.014]),lambda q,s_,X:q*.25+np.c_[s_*np.interp(X,[0,.012,.032],[.35,.85,.55]),0*X,np.interp(X,[0,.012,.032],[-.95,-.60,-.95])],lambda q,s_,X:np.c_[s_*.05,.25+0*X,np.full(len(q),-.5)],.10,(.0005,.0008))
if tur!='erkak' and soch.sum()>5: # soch tolalari: farqdan ikki yonga
    n=3500; p,q=bosh.namuna(HM,F3,HNm,soch*(z0>.05)+1e-9,n); sg=np.sign(p[:,0]+1e-6); d=np.c_[sg*.9,np.full(n,.45),-.05+0*sg]; d-=q*(d*q).sum(1)[:,None]; d/=np.linalg.norm(d,axis=1,keepdims=True)+1e-9; k_=np.linspace(0,1,4); l=rn.uniform(.018,.034,n); Y=p[:,None]+q[:,None]*.0012+l[:,None,None]*(d[:,None]*k_[None,:,None]-q[:,None]*(k_**2*.17)[None,:,None]); c=np.array([.030,.018,.012])*rn.uniform(.6,1.7,(n,1)); tukqo(p,Y,rn.uniform(.0008,.0013,n),c*.8,c*1.2,3)
def moyna(q,m1,n,uz_,sark,th=1.):
    f=q['f'];p=q['p'];nn_=q['n']; T3=np.r_[f[:,[0,1,2]],f[:,[0,2,3]]]; w=m1(p).astype(float); a,b=bosh.namuna(p,T3,nn_,w,n); i=cKDTree(p).query(a)[1]; c=lin(rang_ol(q['lv'],q['uv'][i]+rn.normal(0,1.5,(n,2))))*rn.uniform(.75,1.5,(n,1)); d=b+rn.normal(0,.38,(n,3)); d/=np.linalg.norm(d,axis=1,keepdims=True); l=uz_*rn.uniform(.6,1.2,n); k_=np.linspace(0,1,3); Y=a[:,None]-b[:,None]*.5+l[:,None,None]*(d[:,None]*k_[None,:,None]+np.array([0,sark,0])*(k_**2)[None,:,None]); tukqo(M_(a),M_(Y.reshape(-1,3)).reshape(n,3,3),rn.uniform(.0010,.0019,n)*th,c*.65,c*1.25,2)
for q in QS:
    if q.get('nm')=='bosh' and 'moyna' in K: a,b=K['moyna']; moyna(q,lambda p:(p[:,1]>a)&(p[:,1]<b),6500,6,.35)
    if q.get('nm')=='yop' and len(K['yop'])>2: moyna(q,lambda p:p[:,1]>0,9000,8.5,.7,1.2)
    if q.get('nm')=='parda' and 'sochparda' in K: moyna(q,lambda p:p[:,1]>0,6000,K['sochparda'],3.5,.7)
    if q.get('j'): moyna(q,lambda p:p[:,1]>0,2600,3.4,.2,1.3)
if 'pat' in K:
    p=K['pat']; q=silliq_yol([(a,b,bosh_c+p.get('o',0),1) for a,b in p['q']],1.2)[:,:3]; n=2600; u=rn.uniform(.08,1,n)**.9; i=(u*(len(q)-1)).astype(int); t=np.gradient(q,axis=0); t/=np.linalg.norm(t,axis=1,keepdims=True)+1e-9; d=t[i]*.9+rn.normal(0,.42,(n,3)); d/=np.linalg.norm(d,axis=1,keepdims=True); l=p['k']*1.5*rn.uniform(.6,1.2,n)*np.interp(u,[0,.3,1],[.5,1,.8]); k_=np.linspace(0,1,4); Y=q[i][:,None]+l[:,None,None]*(d[:,None]*k_[None,:,None]+np.array([0,.45,0])*(k_**2)[None,:,None]); c=np.array(p['r'])*rn.uniform(.7,1.15,(n,1)); tukqo(M_(q[i]),M_(Y.reshape(-1,3)).reshape(n,4,3),rn.uniform(.0010,.0018,n),c*.75,c,3); quvur([(a,b,bosh_c+p.get('o',0),.9) for a,b in p['q']],4,n=6,c=p['r'])
if TP: obj('tuk',np.concatenate(TP),np.concatenate(TF),mat('tuk',r=.62,vc=True,ikki=True),C=np.concatenate(TC))
v,u,g=bosh.mhclo(V,S+'mh/a/eyes/high-poly/high-poly.mhclo',S+'mh/a/eyes/high-poly/high-poly.obj'); obj('koz',M_(px(P(v))),[[a for a,_ in f] for f in g['g']],mat('koz',im=S+'t/koz.png',r=.08,alfa=True),luv=[u[t] for f in g['g'] for _,t in f])
# hamma ob'ektlar normalini tashqariga
for o in bpy.data.objects:
    if o.name.split('.')[0] in('teri','koz','qolb'):
        p,n,f=olish(o); 
        if (n*(p-p.mean(0))).sum()<0: o.data.flip_normals()
    if o.name=='kiyim' : pass
json.dump(dict(nom=nom,kasb=K['kasb'],boy=round(float(max((sole-ey)*m,0)),3),bogim={**{f'{a}{s}':[round(float(v),4) for v in M_(np.array([sil(K[s])[i][:3]],float))[0]] for s in 'LR' for a,i in(('yelka',0),('tirsak',2),('bilak',-1))}}),open(W0+f'm/{nom}.json','w'))
if os_.environ.get('OYIN'): # o'yin uchun xom bo'laklar
    from xom import xom; ql=np.concatenate([np.full(len(q['p']),i) for i,q in enumerate(QS)]); xom(W0+'x/'+nom+'.npz',qid=ql,lv=np.array([q['lv'] for q in QS]),nm=np.array([str(q.get('nm') or '') for q in QS]),tosh=np.array([0]*len(QS)),L=M_(np.array([a[:3] for a in sil(K['L'])],float)),R=M_(np.array([a[:3] for a in sil(K['R'])],float)),oL=M_(np.array([[(r[1]+r[2])/2,r[0],0] for r in K['oL']],float)),oR=M_(np.array([[(r[1]+r[2])/2,r[0],0] for r in K['oR']],float)),kL=M_(qollar[0][0]),kR=M_(qollar[1][0]),bel=np.array([(sole-bel)*m,(sole-yb)*m,(sole-tk[0][0])*m,K['ko']]),atlas=np.array([AW,AH,hmax])); sys.exit()
n_uch=sum(len(f.vertices)-2 for o in bpy.data.objects if o.type=='MESH' for f in o.data.polygons); print('atlas',(AW,AH),'uchburchak',n_uch)
for n in('teri',): # nuqta rangi
    t=mt.node_tree; bs=t.nodes['Principled BSDF']
qb=[o for o in bpy.data.objects if o.name.startswith('qolb') or o.name=='teri']; bpy.ops.object.select_all(action='DESELECT'); [o.select_set(True) for o in qb]; bpy.context.view_layer.objects.active=bpy.data.objects['teri']; bpy.ops.object.join()
bpy.ops.export_scene.gltf(filepath=W0+f'm/{nom}0.glb',export_apply=True,export_yup=True,export_image_format='AUTO',export_vertex_color='ACTIVE',export_animations=False,export_cameras=False,export_lights=False)
import subprocess; subprocess.run([S0+'tn/gp/gltfpack','-i',W0+f'm/{nom}0.glb','-o',W0+f'm/{nom}.glb','-kn','-km','-vp','14','-vt','14','-vn','9','-vc','8','-cc'],stdout=subprocess.DEVNULL); print('MB',round(os_.path.getsize(W0+f'm/{nom}.glb')/1e6,2)); os_.remove(W0+f'm/{nom}0.glb')
if len(sys.argv)>2:
    C=yorug(.87,1.)
    for l in [o for o in bpy.data.objects if o.type=='LIGHT']: l.data.energy*=3.2; l.location=l.location*1.9-Vector((0,0,.95*.87))+Vector((0,0,.85)); l.data.size*=1.8; l.rotation_euler=(Vector((0,0,1.05))-l.location).to_track_quat('-Z','Y').to_euler()
    os_.makedirs(W0+'r',exist_ok=True); bpy.context.scene.render.threads_mode='FIXED'; bpy.context.scene.render.threads=int(sys.argv[3]) if len(sys.argv)>3 else 4
    for n,x in(('a',0),('b',38),('c',-80),('d',180)): surat(C,(0,0,.98),x,5.6,'../od/r/'+nom+'_'+n,360,700,95,8)
    surat(C,(0,0,K['ko']-.02),20,1.7,'../od/r/'+nom+'_y',360,700,85,10)
