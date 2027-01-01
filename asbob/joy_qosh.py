"""Mavjud xaritaga faqat yangi joy qo'shadi: eski shahar, yo'l, qishloq va ularning yeri himoyalangan, siljimaydi (dunyo.py esa hamma narsani qaytadan hisoblaydi).
Tartib: cp malumot/joylar.json ESKI; python3 asbob/joylar.py; python3 asbob/joy_qosh.py ESKI; import; xarita_qulf.gd -- yoz"""
import sys,json,re,numpy as np
from multiprocessing import Pool
from scipy.ndimage import gaussian_filter as gf, map_coordinates as mc, zoom, distance_transform_edt as edt, label
from skimage.graph import MCP_Geometric, route_through_array
from PIL import Image, ImageDraw
Image.MAX_IMAGE_PIXELS=None
K=5.; A=json.load(open(sys.argv[1])); J=json.load(open('malumot/joylar.json')); W,H=A['olcham']; OX,OZ=A['orta']; h0=A['h0']
X_=lambda i:(i+.5-OX)*K; Z_=lambda j:(j+.5-OZ)*K; pik=lambda q:(int(round(q[0]/K+OX-.5)),int(round(q[1]/K+OZ-.5)))
yangi=[k for k in J['joy'] if k not in A['joy']]; print('yangi joy',len(yangi))
b=np.asarray(Image.open('malumot/bal.bin').convert('RGB')).astype('u2'); u0=b[...,0]|b[...,1]<<8; h=u0*.04+h0; hE=h.copy()
def ikki_o(f): a=np.asarray(Image.open(f).convert('RGB')); return np.hstack([a[:H,8:3208],a[H:,8:3208]]).copy()
def ikki_y(p,f): a=np.pad(p,((0,0),(8,8),(0,0)),'edge'); Image.fromarray(np.vstack([a[:,:3216],a[:,3200:]])).save(f)
m=ikki_o('rasm/dunyo_m.png'); n=ikki_o('rasm/dunyo_n.png')
tr=np.asarray(Image.open('malumot/tur.bin').convert('RGB')).copy(); t2=tr[...,0].repeat(2,0).repeat(2,1)[:H,:W]; kol=t2>200; suv=t2>60; ds=edt(~suv); eyol=m[...,1]>25
yy,xx=np.mgrid[:H,:W]; ss=lambda a:a*a*(3-2*a)
# himoya: 0 = tegilmaydi, 1 = o'zgartirish mumkin
him=np.minimum(edt(~eyol)-5,9)/9
def yaqin(x,y,r,e): s=np.s_[max(0,y-r-e):y+r+e,max(0,x-r-e):x+r+e]; him[s]=np.minimum(him[s],(np.hypot(yy[s]-y,xx[s]-x)-r)/e)
P={k:pik(v['xz']) for k,v in A['joy'].items()}; Q0=json.load(open('asbob/xarita_qulf.json'))['qishloq']; QP=[pik([float(x) for x in re.findall(r'-?[\d.]+',v[0])]) for v in Q0.values()]
P0=dict(P)
for x,y in P.values(): yaqin(x,y,26,9)
for x,y in QP: yaqin(x,y,20,8)
him=ss(him.clip(0,1))
E=list(A['joy'].values()); az=np.polyfit([v['joy'][1] for v in E],[v['xz'][1] for v in E],1); ax=np.polyfit([v['joy'][0] for v in E],[v['xz'][0] for v in E],1)
R={'shahar':15.,'qala':11.,'orda':10.,'xaroba':12.}; band=np.array(list(P.values())+QP)
for k in yangi:
    j=J['joy'][k]; x,y=pik((np.polyval(ax,j['joy'][0]),np.polyval(az,j['joy'][1]))); q=R[j['tur']]; a=46; s=np.s_[max(0,y-a):y+a,max(0,x-a):x+a]
    u=np.hypot(yy[s]-y,xx[s]-x); g=gf(np.hypot(*np.gradient(gf(h[s],2))),3); uz=np.hypot(yy[s][...,None]-band[:,1],xx[s][...,None]-band[:,0]).min(-1)
    c=np.where(ds[s]<q+2,1e3-ds[s],0)+g*14+u*.35+np.where(uz<60,300-uz,0)+np.where(eyol[s],20,0)+np.where((xx[s]<30)|(xx[s]>W-30)|(yy[s]<30)|(yy[s]>H-30),5e3,0); i=np.unravel_index(c.argmin(),c.shape); x,y=int(xx[s][i]),int(yy[s][i]); P[k]=(x,y); band=np.vstack([band,[x,y]])
    if c[i]>60: print('noqulay',k,round(float(c[i])),'siljidi',round(float(u[i]*K)))
    s=np.s_[max(0,y-60):y+60,max(0,x-60):x+60]; u=np.hypot(yy[s]-y,xx[s]-x); a=ss(np.clip((u-q)/22,0,1)); a=1-(1-a)*him[s]; o=h[s][u<q].mean(); h[s]=np.where(suv[s]&(u>q),h[s],o*(1-a)+h[s]*a); j['xz']=[round(X_(x),1),round(Z_(y),1)]
# yo'llar: dunyo.py dagi qoida, lekin faqat yangi joyga tegishli juftlar
F=2; hk=gf(h,2)[::F,::F]; tk=np.hypot(*np.gradient(hk))/(K*F); sk=zoom(gf(suv.astype('f4'),.5),1/F,order=1)[:hk.shape[0],:hk.shape[1]]; kk=kol[::F,::F]; nk=1+(tk*7)**2+sk*14+kk*900.; 
for q,r,c in((P0.values(),45,3.),(QP,16,40.)): # eski shaharga eski yo'ldan kiriladi, qishloqdan aylanib o'tiladi
    for x,y in q: s=np.s_[max(0,(y-r)//F):(y+r)//F,max(0,(x-r)//F):(x+r)//F]; nk[s]=np.where(np.hypot(yy[::F,::F][s]-y,xx[::F,::F][s]-x)<r,nk[s]*c,nk[s])
nk[eyol[::F,::F]]=.45
ks=list(P); Q=np.array([P[k] for k in ks])/F; dd=np.hypot(*(Q[:,None]-Q[None]).transpose(2,0,1)); ny=len(A['joy']); yol=[]; N=len(ks)
for k_ in yangi: x,y=(np.array(P[k_])/F).astype(int); nk[y-6:y+7,x-6:x+7]=np.minimum(nk[y-6:y+7,x-6:x+7],1)
juft=sorted((dd[i,j],i,j) for i in range(ny,N) for j in range(i) if not any(max(dd[i,q],dd[j,q])<dd[i,j]*.94 for q in range(N) if q not in(i,j)))
for _,i,j in juft:
    a,c=Q[i][::-1].astype(int),Q[j][::-1].astype(int); z=int(np.hypot(*(a-c))*.6+120); o=(np.minimum(a,c)-z).clip(0); s=np.s_[o[0]:max(a[0],c[0])+z,o[1]:max(a[1],c[1])+z]
    p,_=route_through_array(nk[s],a-o,c-o,fully_connected=True,geometric=True); p=np.array(p)+o
    if kk[tuple(p.T)].any(): print('dengiz orqali, tashlandi',ks[i],ks[j]); continue
    v=np.r_[p[::4],p[-1:]]*F; u=np.linspace(0,1,24)[:,None,None]; v=(v[:-1]*(1-u)+v[1:]*u).reshape(-1,2).astype(int) # joylar.json dagi siniq chiziq ham dengizga tegmasin
    if (t2[v[:,0],v[:,1]]>190).any(): print('dengizga tegadi, tashlandi',ks[i],ks[j]); continue
    nk[tuple(p.T)]=np.minimum(nk[tuple(p.T)],.45); yol.append((ks[i],ks[j],p*F))
yk=Image.new('L',(W*2,H*2)); D=ImageDraw.Draw(yk); yh=np.zeros((H,W)); yw=np.zeros((H,W)); J['yol']=list(A['yol'])
for a,c,p in yol:
    f=p.astype(float); f=np.r_[f[:1].repeat(6,0),f,f[-1:].repeat(6,0)]; f=np.stack([np.convolve(f[:,i],np.ones(9)/9,'valid') for i in(0,1)],1); z=gf(mc(h,f.T,order=1),5,mode='nearest')
    for (y,x),q in zip(f,z):
        i,j=int(y+.5),int(x+.5)
        if 0<=i<H and 0<=j<W: yh[i,j]+=q; yw[i,j]+=1
    D.line([(x*2+1,y*2+1) for y,x in f],fill=255,width=2); J['yol'].append([a,c]+[[round(X_(float(x))),round(Z_(float(y)))] for y,x in f[::7]]+[[round(X_(float(f[-1,1]))),round(Z_(float(f[-1,0])))]])
ym=gf(np.array(yk).astype('f4')/255,.8); ym=(ym[::2,::2]+ym[1::2,::2]+ym[::2,1::2]+ym[1::2,1::2])/4
for x,y in QP: s=np.s_[max(0,y-8):y+9,max(0,x-8):x+9]; ym[s]=np.where(eyol[s],ym[s],0) # eski qishloq ustiga yo'l chizilmaydi
yd,ix=edt(yw==0,return_indices=True); q=gf((yh/np.maximum(yw,1))[tuple(ix)],1.5); a=ss(np.clip((yd-1.2)/5,0,1)); a=1-(1-a)*him; h=np.where((yd<6.2)&~kol,q*(1-a)+h*a,h)
u=np.round((h-h0)/.04).clip(0,65534).astype('u2'); u[abs(h-hE)<.021]=u0[abs(h-hE)<.021]; h=u*.04+h0; oz=gf((u!=u0).astype('f4'),2)>.004
# tekshiruv: har joyga otda yetib borsa bo'ladimi
o=gf(h,.8); t=np.hypot(*np.gradient(o))/K; lb,_=label((t<.9)&~kol); s=lb[P['kesh'][1],P['kesh'][0]]; print("yetib bo'lmaydi:",[k for k,(x,y) in P.items() if lb[y,x]!=s],"yangi yo'l",len(yol),'yolsiz',[k for k in yangi if not any(k in y[:2] for y in yol)],"o'zgargan katak",int((u!=u0).sum()))
Image.fromarray(np.dstack([u&255,u>>8,u*0]).astype('u1')).save('malumot/bal.bin',format='webp',lossless=True,quality=80,method=5,exact=True)
d={k:J[k] for k in('joy','davlat')}; d.update({k:A[k] for k in('h0','olcham','orta')}); d['yol']=J['yol']; d['eski']=A.get('eski',[len(A['joy']),len(A['yol']),list(Q0)]); json.dump(d,open('malumot/joylar.json','w'),ensure_ascii=False)
gz,gx=np.gradient(gf(h,.5),K); l=np.sqrt(gx*gx+gz*gz+1)
for c,g in((0,gx),(1,gz)): n[...,c]=np.where(oz,((-g/l*.5+.5)*255).round(),n[...,c])
ikki_y(n,'rasm/dunyo_n.png')
yash=m[...,2]/255.; vo=np.zeros((H,W))
for k in yangi:
    if J['joy'][k]['tur']!='xaroba': x,y=P[k]; s=np.s_[max(0,y-110):y+110,max(0,x-110):x+110]; r=np.hypot(yy[s]-y,xx[s]-x); vo[s]=np.maximum(vo[s],np.maximum(np.clip(1.15-r*K/330,0,.95),.45*np.exp(-(r/26)**2)))
sov=np.clip((100-hE)/25,.3,1); m[...,2]=np.maximum(m[...,2],(gf(vo*sov,2)*255).astype('u1')); yg=(np.clip(ym*2.2,0,1)*255).astype('u1'); m[...,1]=np.maximum(m[...,1],yg); ikki_y(m,'rasm/dunyo_m.png')
tr[...,1]=np.maximum(tr[...,1],yg[::2,::2]); tr[...,2]=np.maximum(tr[...,2],m[::2,::2,2]); Image.fromarray(tr).save('malumot/tur.bin',format='webp',lossless=True,quality=80,method=5,exact=True)
orm=np.asarray(Image.open('malumot/orm.bin').convert('L')).astype('f4'); mo=Image.open('malumot/orm.bin').format; Image.fromarray((orm*(1-gf(np.clip(ym*2,0,1),3))[::8,::8][:orm.shape[0],:orm.shape[1]]).astype('u1')).save('malumot/orm.bin',format=mo)
X=np.asarray(Image.open('rasm/dunyo_x.jpg').convert('RGB')).astype('f4'); q=np.asarray(Image.fromarray(np.clip(ym*1.6,0,1)).resize((X.shape[1],X.shape[0]),Image.LANCZOS)).clip(0,1)[...,None]*.6; Image.fromarray((X*(1-q)+np.array([120,74,36])*q).clip(0,255).astype('u1')).save('rasm/dunyo_x.jpg',quality=92,subsampling=0)
# viloyat: yangi joyga eski markazlardan tezroq yetib borilsa, yer o'shaniki
nv=(1+(tk*5)**2+sk*6+kk*40.)[::2,::2]; ish=[(int(Q[i][1]/2),int(Q[i][0]/2)) for i in range(N)]; vi=np.asarray(Image.open('rasm/viloyat.png')).copy(); vi=(vi if vi.ndim==2 else vi[...,0]).astype('u2'); S=nv.shape
def narx(i): return (MCP_Geometric(nv).find_costs(ish[:ny] if i<0 else [ish[i]])[0] if i<0 else MCP_Geometric(nv).find_costs([ish[i]])[0]).astype('f4')
if __name__=='__main__':
    yax=[i for i in range(ny) if ks[i] not in('qaroqchi','soliqchi','ilyos')]
    eng=MCP_Geometric(nv).find_costs([ish[i] for i in yax])[0].astype('f4')
    with Pool(4) as p:
        for i,c in zip(range(ny,N),p.imap(narx,range(ny,N))): b=(c<eng)&(vi[:S[0],:S[1]]>0); eng=np.where(b,c,eng); vi[:S[0],:S[1]][b]=i+1
    Image.fromarray(np.dstack([vi&255,vi>>8,vi*0]).astype('u1')).save('rasm/viloyat.png'); print('viloyat',len(np.unique(vi)))
