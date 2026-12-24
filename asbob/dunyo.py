"""Ochiq dunyo: NASA SRTM balandligi, NASA Blue Marble rangi, Natural Earth daryolari -> o'yin maydoni.
python3 asbob/dunyo.py <dem/xom.npz> <bmng.jpg> <ne papka> <gshhs papka>   (32000 x 13660 m, 1 m = haqiqiy 260 m, balandlik 7.8 marta bo'rttirilgan)
Chiqadi: malumot/bal.bin (balandlik, .04 m: r past, g yuqori bayt, webp), rasm/dunyo_n.png (rg qiyalik, b suv yo'li), rasm/dunyo_m.png (r suv, g yo'l, b ko'kat),
rasm/dunyo_r.jpg (yer rangi), rasm/viloyat.png (qaysi joyga qarashli), rasm/dunyo_x.jpg (xarita), malumot/orm.bin (o'rmon), malumot/joylar.json ga xz va yo'llar"""
import sys,json,numpy as np,pyarrow.parquet as pq,shapely
from scipy.ndimage import gaussian_filter as gf, map_coordinates as mc, zoom, distance_transform_edt as edt, binary_dilation
from skimage.graph import MCP_Geometric, route_through_array
from PIL import Image, ImageDraw
from numba import njit
Image.MAX_IMAGE_PIXELS=None
KX,KZ=337.,427.; K=5.; W,H=6400,2732; OX,OZ=2496,1878 # OX,OZ: dunyo markazi (0,0) turgan katak. G'arbga va shimolga kengaysa ham eski joylar siljimaydi
L0,T0=44.-1216*K/KX,48.+1024*K/KZ; X_=lambda i:(i+.5-OX)*K; Z_=lambda j:(j+.5-OZ)*K
r=np.random.default_rng(3)
d=np.load(sys.argv[1]); M=d['M'].astype('f4'); n=int(d['n']); E=M[...,0]*256+M[...,1]+M[...,2]/256-32768
lon=L0+(np.arange(W)+.5)*K/KX; lat=T0-(np.arange(H)+.5)*K/KZ
px=(lon+180)/360*128*n-int(d['X0'])*n-.5; la=np.radians(lat); py=(1-np.log(np.tan(la)+1/np.cos(la))/np.pi)/2*128*n-int(d['Y0'])*n-.5
E=mc(E,np.meshgrid(py,px,indexing='ij'),order=1); E=np.where(E<-60,-28,E)
xz=lambda x,y:((x-L0)*KX/K-.5,(T0-y)*KZ/K-.5) # -> piksel
# ---- suv
def chiz(im,g,f):
    for q in getattr(g,'geoms',[g]): f(im,q)
def ol(f):
    t=pq.read_table(f'{sys.argv[3]}/{f}.pq',columns=['name','scalerank','geometry']).to_pydict(); b=shapely.box(25,27,122,61)
    for a,s,g in zip(t['name'],t['scalerank'],shapely.from_wkb(t['geometry'])):
        if g is not None and g.intersects(b): yield a or '',s,g.intersection(b)
kol=Image.new('L',(W,H)); D=ImageDraw.Draw(kol)
YANGI=('Shardara','Aydar','Kapchagay','Gobind','Mingevir','Obanbori','Tarbela','Toktogul','Hammar','Ataturk','Buhayrat','Kakhovka','Keban','Kremenchuk','Lake Razazah','Saksak','Tsimlyansk','Danjiangkou','Xinanjiang','Guanting','Baidagang','Rybinsk','Samara Res','Saratov','Volgograd','Cheboksary','Nizhnekamsk','Votkinsk','Kama Res','Gorky','Kostroma','Uglich','Ivankovo','Kiev','Bratsk','Krasnoyarsk','Ust-Ilimsk','Novosibirsk') # 14-asrda bo'lmagan suv omborlari
for a,s,g in ol('lakes'):
    if a.startswith(YANGI) or s>6: continue
    for p in getattr(g,'geoms',[g]):
        D.polygon([xz(*c) for c in p.exterior.coords],fill=255)
        for i in p.interiors: D.polygon([xz(*c) for c in i.coords],fill=0)
kol=np.array(kol)>0
LO=(np.arange(W)*K/KX+L0)[None]; LA=(T0-np.arange(H)*K/KZ)[:,None]
kasp=(E<-24)&(LO>46)&(np.arange(W)[None]*K/KX+L0<55)&(np.arange(H)[:,None]*-K/KZ+T0>36.4); kol|=kasp; kol|=(E<1.5)&(np.arange(W)[None]*K/KX+L0>47.5)&(np.arange(W)[None]*K/KX+L0<60)&(np.arange(H)[:,None]*-K/KZ+T0<30.6) # Kaspiy va Fors ko'rfazi
# g'arbiy dengizlar: GSHHS qirg'oq chizig'i (LGPL)
yer=Image.new('L',(W,H)); D=ImageDraw.Draw(yer); b=open(sys.argv[4]+'/gshhs_i.dat','rb').read()
for q in open(sys.argv[4]+'/gshhsmeta_i.dat'):
    q=q.split(); a=np.frombuffer(b[int(q[5]):int(q[5])+int(q[6])],'<f4').reshape(-1,2)
    if q[0]=='1' and a[:,0].max()>25 and a[:,0].min()<125 and a[:,1].max()>27 and a[:,1].min()<61: D.polygon([xz(*c) for c in a.astype(float)],fill=255)
deng=(np.array(yer)==0)&((LO<43)|(LO>117))&((LA<48)|(LO<30.5)); E=np.where(deng,-1,E); kol|=deng
bog=Image.new('L',(W,H)); ImageDraw.Draw(bog).line([xz(*c) for c in((29.2,41.32),(29.08,41.15),(29.0,41.0),(28.95,40.88))],fill=255,width=1); bog=edt(np.array(bog)==0); kol&=bog>7 # Bosfor: otda kechib o'tiladigan tor suv
kol=gf(kol.astype('f4'),1.2)>.5
dar=np.zeros((H,W),'f4'); 
for a,s,g in ol('rivers_lake_centerlines'):
    if 'Channel' in a or 'Canal' in a or s>8 or g.is_empty: continue
    q=2.0 if a in('Amu Darya','Syr Darya','Indus','Volga','Tigris','Euphrates','Dicle','Al Furat','Nile','Rosetta Branch','Damietta Branch','Danube','Dnipro','Don','Chang Jiang','Yangtze','Jinsha','Huang','Yarlung','Brahmaputra','Ertix','Ertis','Irtysh','Yenisey','Verkhniy Yenisey','Ob','Kama','Oka','Dnepre','Lena','Selenga') else 1.5 if s<7 else 1.05
    for p in getattr(g,'geoms',[g]): # uch barobar aniqlikda, silliqlangan va ilon izi: qirg'og'i siniq chiziq bo'lib qolmaydi
        if p.geom_type!='LineString' or len(p.coords)<2: continue
        c=np.array([xz(*c[:2]) for c in p.coords])
        for _ in range(3): c=np.vstack([c[:1],np.stack([c[:-1]*.75+c[1:]*.25,c[:-1]*.25+c[1:]*.75],1).reshape(-1,2),c[-1:]])
        l=np.r_[0,np.cumsum(np.hypot(*np.diff(c,axis=0).T))]
        if l[-1]<1: continue
        u=np.linspace(0,l[-1],int(l[-1]/1.5)+2); c=np.c_[np.interp(u,l,c[:,0]),np.interp(u,l,c[:,1])]; d=np.gradient(c,axis=0); d/=np.hypot(*d.T)[:,None].clip(1e-6); f=c[0].sum(); e=np.minimum(np.minimum(u,l[-1]-u)/12,1); c+=np.c_[-d[:,1],d[:,0]]*((np.sin(u/7.3+f)*1.1+np.sin(u/17.+f*2)*1.6+np.sin(u/3.4+f*3)*.35)*e)[:,None]
        x0,y0=np.floor(c.min(0)-6).astype(int).clip(0); x1,y1=np.ceil(c.max(0)+6).astype(int); x1,y1=min(x1,W),min(y1,H)
        if x1-x0<4 or y1-y0<4: continue
        im=Image.new('L',((x1-x0)*3,(y1-y0)*3)); ImageDraw.Draw(im).line([((x-x0+.5)*3,(y-y0+.5)*3) for x,y in c],fill=255,width=1); im=np.array(im)
        if im.any(): v=edt(im==0)[1::3,1::3]/3; s_=np.s_[y0:y1,x0:x1]; dar[s_]=np.maximum(dar[s_],np.clip(q+.6-v,0,1))
dar=np.maximum(dar,np.clip(3.6-bog,0,1))
# ---- balandlik: baland tog'lar biroz siqiladi, tik joylarga mayda qirlar
e=np.maximum(E,-28); h=np.where(e<2500,e*.030,75+(e-2500)*.024)
gx=gf(h,6); tik=np.clip(gf(np.hypot(*np.gradient(gx))/K,5)*4.5,0,1)
def shovqin(k):
    a=r.normal(size=(int(H/k)+4,int(W/k)+4)).astype('f4'); a=zoom(a,k,order=3)[:H,:W]; return a/a.std()
qir=sum((1-np.minimum(abs(shovqin(k))*.8,1))**2*k*.35 for k in(28,14,7)); h=h+qir*tik*.9
h+=shovqin(26)*.55+shovqin(9)*.28 # tekislikda yengil to'lqin
@njit(cache=True)
def yuv(h,n,urug):
    np.random.seed(urug); A,B=h.shape; oq=np.zeros_like(h)
    for _ in range(n):
        x=np.random.random()*(B-4)+1; y=np.random.random()*(A-4)+1; dx=dy=0.; v=1.; w=1.; s=0.
        for q in range(42):
            i=int(x);j=int(y);u=x-i;t=y-j
            a,b,c,d=h[j,i],h[j,i+1],h[j+1,i],h[j+1,i+1]
            gx=(b-a)*(1-t)+(d-c)*t; gy=(c-a)*(1-u)+(d-b)*u; h0=a*(1-u)*(1-t)+b*u*(1-t)+c*(1-u)*t+d*u*t
            dx=dx*.08-gx*.92; dy=dy*.08-gy*.92; l=np.hypot(dx,dy)
            if l<1e-7: break
            dx/=l;dy/=l; x+=dx;y+=dy
            if x<1 or y<1 or x>B-3 or y>A-3: break
            i2=int(x);j2=int(y);u2=x-i2;t2=y-j2
            h1=h[j2,i2]*(1-u2)*(1-t2)+h[j2,i2+1]*u2*(1-t2)+h[j2+1,i2]*(1-u2)*t2+h[j2+1,i2+1]*u2*t2
            f=h1-h0; c0=max(-f,.02)*v*w*2.2; oq[j,i]+=w
            if s>c0 or f>0: m=min(f,s) if f>0 else (s-c0)*.25; s-=m; e=m
            else: m=min((c0-s)*.22,-f); s+=m; e=-m
            h[j,i]+=e*(1-u)*(1-t);h[j,i+1]+=e*u*(1-t);h[j+1,i]+=e*(1-u)*t;h[j+1,i+1]+=e*u*t
            v=np.sqrt(max(.01,v*v-f*.4)); w*=.972
    return oq
h=h.astype('f8'); oq=yuv(h,11800000,3)
@njit(cache=True)
def yumsht(h,m,n): # talus: juda tik joy pastga to'kiladi
    A,B=h.shape
    for _ in range(n):
        for j in range(1,A-1):
            for i in range(1,B-1):
                for a,b in((0,1),(1,0),(0,-1),(-1,0)):
                    f=h[j,i]-h[j+a,i+b]-m
                    if f>0: h[j,i]-=f*.22; h[j+a,i+b]+=f*.22
yumsht(h,K*.95,12); h=gf(h,.7)
# ---- ko'l va daryo o'zani
from scipy.ndimage import label, minimum_filter
lb,nl=label(kol)
for i,s in enumerate(__import__('scipy.ndimage',fromlist=['x']).find_objects(lb)):
    m=lb[s]==i+1
    if m.sum()<30: kol[s]&=~m; continue
    h[s][m]=np.percentile(h[s][m],12)
uz=edt(~kol); sath=h[tuple(edt(~kol,return_distances=False,return_indices=True))]; a=np.clip((uz-1)/9,0,1); a=a*a*(3-2*a); h=np.where(uz<10,np.maximum(sath+.25*np.minimum(uz,6)*(uz>0),sath*(1-a)+h*a),h)
past=gf(minimum_filter(gf(h,1.5),9),3); dw=np.clip(gf(dar,2.2)*2.6,0,1); h=h*(1-dw)+np.minimum(h,past-.5)*dw
# ---- joylar maydonchasi
J=json.load(open('malumot/joylar.json')); J.pop('yol',0); P={}
R={'shahar':15.,'qala':11.,'orda':10.,'xaroba':12.}
yy,xx=np.mgrid[:H,:W]
suv=kol|(dar>.4)
ds=edt(~suv)
for k,j in J['joy'].items():
    x,y=xz(*j['joy']); q=R[j['tur']]; a=int(max(q+18,24)); s=np.s_[max(0,int(y)-a):int(y)+a,max(0,int(x)-a):int(x)+a]
    if 'xz' in j: x,y=int(round(j['xz'][0]/K+OX-.5)),int(round(j['xz'][1]/K+OZ-.5)); P[k]=(x,y) # eski joy o'rnida qoladi
    # suvdan va tikdan qochib, yaqin atrofdan eng qulay joy
    v=ds[s]; g=gf(np.hypot(*np.gradient(gf(h,2)[s])),3); u=np.hypot(yy[s]-y,xx[s]-x); b=np.where(v<q+2,1e3-v,0)+g*14+u*.35; i=np.unravel_index(b.argmin(),b.shape); x,y=P.setdefault(k,(int(xx[s][i]),int(yy[s][i])))
    s=np.s_[max(0,y-60):y+60,max(0,x-60):x+60]; u=np.hypot(yy[s]-y,xx[s]-x); a=np.clip((u-q)/22,0,1); a=a*a*(3-2*a); o=h[s][u<q].mean(); h[s]=np.where(suv[s]&(u>q),h[s],o*(1-a)+h[s]*a)
    j['xz']=[round(X_(x),1),round(Z_(y),1)]
# ---- yo'llar: qo'shni joylar orasidagi eng qulay yo'l
F=2; hk=gf(h,2)[::F,::F]; tk=np.hypot(*np.gradient(hk))/(K*F); sk=zoom(suv.astype('f4'),1/F,order=1)[:hk.shape[0],:hk.shape[1]]; kk=kol[::F,::F]
narx=1+(tk*7)**2+sk*14+kk*900; ks=list(P); Q=np.array([P[k] for k in ks])/F; dd=np.hypot(*(Q[:,None]-Q[None]).transpose(2,0,1))
yol=[]; nk=narx.astype('f8').copy(); juft=sorted((dd[i,j],i,j) for i in range(len(ks)) for j in range(i) if not any(max(dd[i,q],dd[j,q])<dd[i,j]*.94 for q in range(len(ks)) if q not in(i,j)))
for _,i,j in juft:
    a,b=Q[i][::-1].astype(int),Q[j][::-1].astype(int); z=int(np.hypot(*(a-b))*.6+120); o=(np.minimum(a,b)-z).clip(0); s=np.s_[o[0]:max(a[0],b[0])+z,o[1]:max(a[1],b[1])+z]; p,c=route_through_array(nk[s],a-o,b-o,fully_connected=True,geometric=True); p=np.array(p)+o
    if kk[tuple(p.T)].any(): continue
    nk[tuple(p.T)]=np.minimum(nk[tuple(p.T)],.45); yol.append((ks[i],ks[j],p*F))
yk=Image.new('L',(W*2,H*2)); D=ImageDraw.Draw(yk); ym=np.zeros((H,W),'f4'); yh=np.zeros((H,W)); yw=np.zeros((H,W)); J['yol']=[]
for a,b,p in yol:
    f=p.astype(float); f=np.r_[f[:1].repeat(6,0),f,f[-1:].repeat(6,0)]; f=np.stack([np.convolve(f[:,i],np.ones(9)/9,'valid') for i in(0,1)],1)
    z=mc(h,f.T,order=1); z=gf(z,5,mode='nearest'); 
    for (y,x),q in zip(f,z):
        i,j=int(y+.5),int(x+.5)
        if 0<=i<H and 0<=j<W: yh[i,j]+=q; yw[i,j]+=1
    D.line([(x*2+1,y*2+1) for y,x in f],fill=255,width=2)
    J['yol'].append([a,b]+[[round(X_(float(x))),round(Z_(float(y)))] for y,x in f[::7]]+[[round(X_(float(f[-1,1]))),round(Z_(float(f[-1,0])))]])
ym=gf(np.array(yk).astype('f4')/255,.8); ym=(ym[::2,::2]+ym[1::2,::2]+ym[::2,1::2]+ym[1::2,1::2])/4; yd,ix=edt(yw==0,return_indices=True); q=(yh/np.maximum(yw,1))[tuple(ix)]; q=gf(q,1.5); a=np.clip((yd-1.2)/5,0,1); a=a*a*(3-2*a); h=np.where(yd<6.2,q*(1-a)+h*a,h)
kech=kol&(yd<5); kol&=~kech; dar=np.where(kech,.95,dar) # yo'l tegib o'tgan dengiz cheti: otda kechuv, aks holda ot to'xtab qoladi
# ---- tekshiruv: har joyga otda yetib borsa bo'ladimi (tiklik < 0.9, dengizsiz)
o=gf(h,.8); t=np.hypot(*np.gradient(o))/K; ok=(t<.9)&~kol; lb,_=label(ok); s=lb[P['kesh'][1],P['kesh'][0]]; yet=[k for k,(x,y) in P.items() if lb[y,x]!=s]; print('yetib bo\'lmaydi:',yet,'yollar',len(yol),'tik ulush',(t>.9).mean().round(3),'h',h.min().round(1),h.max().round(1))
# ---- chiqarish
h0=h.min(); u=np.round((h-h0)/.04).astype('<u2'); assert u.max()<65535; J['h0']=round(float(h0),3); J['olcham']=[W,H]; J['orta']=[OX,OZ]
Image.fromarray(np.dstack([u&255,u>>8,u*0]).astype('u1')).save('malumot/bal.bin',format='webp',lossless=True,quality=80,method=5,exact=True) # .bin: Godot uni siqib buzmasin
json.dump(J,open('malumot/joylar.json','w'),ensure_ascii=False)
det=gf(r.normal(size=(H,W)),1)*np.clip(t*1.6-.25,0,1)*3.2; gz,gx=np.gradient(gf(h,.5)+det*.5,K); N=np.dstack([-gx,np.ones_like(gx),-gz]); N/=np.linalg.norm(N,axis=2,keepdims=True)
su=np.clip(np.log1p(gf(oq,.6))/5,0,1)
def ikki(p,f): # 6400 piksel ko'p telefonning chegarasidan (4096) katta: ustma-ust ikki qatlam, chetida 8 piksel zaxira. shader/dunyo_bal.gdshaderinc qatlam()
    a=np.pad((np.dstack(p).clip(0,1)*255).astype('u1'),((0,0),(8,8),(0,0)),'edge'); Image.fromarray(np.vstack([a[:,:3216],a[:,3200:]])).save(f)
ikki([N[...,0]*.5+.5,N[...,2]*.5+.5,su],'rasm/dunyo_n.png')
# rang: sun'iy yo'ldosh surati
bm=Image.open(sys.argv[2]).convert('RGB'); s=bm.width/360; bm=np.array(bm.crop((int((L0-1+180)*s),int((90-T0-1)*s),int((L0+W*K/KX+1+180)*s),int((90-T0+H*K/KZ+1)*s)))).astype('f4')
cx=(lon-L0+1)*s-.5; cy=(T0+1-lat)*s-.5; C=np.dstack([mc(bm[...,i],np.meshgrid(cy,cx,indexing='ij'),order=1,mode='nearest') for i in range(3)])
# suv piksellari qirg'oqqa oqib chiqmasin
sv=(C[...,2]>C[...,0]*1.15)&(C.sum(2)<200)|kol; ix=edt(sv,return_distances=False,return_indices=True); C=C[tuple(ix)]; C=np.dstack([gf(C[...,i],3) for i in range(3)])
yash=np.clip((C[...,1]-C[...,0])/22+.35+np.clip(1-ds/26,0,1)*.5*(e<1800),0,1); vo=np.zeros((H,W))
for x,y in P.values(): vo=np.maximum(vo,np.exp(-(np.hypot(yy-y,xx-x)/26)**2))
yash=np.clip(yash+vo*.45*(e<2600),0,1)*np.maximum(np.clip((3600-e)/900,0,1),.42*np.clip((5100-e)/500,0,1)*(LO>79)) # Tibet yaylovi baland bo'lsa ham o'tloq
# vohalar: shahar va daryolar atrofi yashil
vq=np.ones(yash.shape,bool)
for v in J['joy'].values():
    if v['tur']!='xaroba': vq[int(v['xz'][1]/K+OZ),int(v['xz'][0]/K+OX)]=False
from scipy.ndimage import distance_transform_edt as uzq
vn=gf(np.random.default_rng(4).standard_normal(yash.shape),9); vn/=vn.std(); yash=np.maximum(yash,gf(np.maximum(np.clip(1.15-uzq(vq)*5/330+vn*.16,0,.95),np.clip(.8-uzq(np.maximum(kol,dar)<.42)*5/150+vn*.16,0,.8)),2))
m=[gf(np.maximum(kol,dar*.62),.5),np.clip(ym*2.2,0,1),yash]; ikki(m,'rasm/dunyo_m.png')
m[0]=np.where(kol,1,m[0]*.6) # protsessor uchun: 1 = dengiz va ko'l, ~0.6 = daryo
Image.fromarray((np.dstack(m).clip(0,1)*255).astype('u1')[::2,::2]).save('malumot/tur.bin',format='webp',lossless=True,quality=80,method=5,exact=True)
Image.fromarray(C.clip(0,255).astype('u1')).resize((1600,683),Image.LANCZOS).save('rasm/dunyo_r.jpg',quality=94) # manba 22 m/piksel: kattasi foydasiz
# o'rmon: suratdagi to'q yashil joylar
l=C.mean(2); orm=np.clip((62-l)/22,0,1)*np.clip((C[...,1]-C[...,0]*.98)/6+.3,0,1)*np.clip(1-ym*2,0,1); print('orm',[(round(float(LA[y,0])),round(orm[y].mean(),2)) for y in range(0,H,250)]); Image.fromarray((gf(orm,3)*255).astype('u1')[::8,::8]).save('malumot/orm.bin',format='png',optimize=True)
# viloyatlar: eng tez yetib boriladigan joy qaysi bo'lsa
nk=1+(tk*5)**2+sk*6+kk*40; m=MCP_Geometric(nk[::2,::2]); q=[(int(y/2),int(x/2)) for x,y in Q if 1]; ks2=[i for i,k in enumerate(ks) if k not in('qaroqchi','soliqchi','ilyos')]
eng=np.full(nk[::2,::2].shape,1e18); vi=np.zeros(eng.shape,'u1')
for i in ks2: c,_=MCP_Geometric(nk[::2,::2]).find_costs([q[i]]); b=c<eng; eng=np.where(b,c,eng); vi[b]=i+1
vi[kol[::4,::4][:vi.shape[0],:vi.shape[1]]]=0; Image.fromarray(vi).save('rasm/viloyat.png')
# xarita: qog'oz uslubidagi soya
az=N[...,0]*-.6+N[...,1]*.55+N[...,2]*-.58; so=np.clip(.62+(az-.55)*1.15,.25,1.25); g=C.mean(2,keepdims=True); T=np.dstack([np.full((H,W),v) for v in(232,212,168)]).astype('f4'); X=(T*.62+(C*.75+g*.25)*.62)*so[...,None]
s_=gf(np.maximum(kol,dar*.95),.6)[...,None]; X=X*(1-s_)+np.array([112,150,160])*s_; q=np.clip(ym*1.6,0,1)[...,None]*.6; X=X*(1-q)+np.array([120,74,36])*q; Image.fromarray(X.clip(0,255).astype('u1')).resize((4096,1748),Image.LANCZOS).save('rasm/dunyo_x.jpg',quality=88)
