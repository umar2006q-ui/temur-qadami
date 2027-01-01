"""Bino va buyum materiallari: 24 qatlam 1024x1024 (rasm/bino.jpg rang, rasm/bino_n.jpg: r,g bo'rtma, b g'adirlik). python3 asbob/qatlam.py <vaqtinchalik papka>
Suratdan: Poly Haven (CC0), papkaga o'zi yuklaydi. Koshin, bannoiy, gumbaz, o'yma, panjara, adras, gilam shu yerda hisoblanadi. Tartibi asbob/usta.py QAT bilan bir xil"""
import sys,os,json,subprocess,numpy as np
from PIL import Image,ImageDraw
from scipy.ndimage import gaussian_filter as gf0, zoom
sys.path.insert(0,'asbob'); from naqsh import girih,burama,gul,turkman
S=sys.argv[1]; os.makedirs(S,exist_ok=True); n=1024; r=np.random.default_rng(3); Y,X=np.mgrid[:n,:n]
gf=lambda a,s:gf0(np.asarray(a,float),s,mode="wrap")
def ol(k): # diffuse, normal, arm
    o=[]
    for t,q in(('Diffuse','d'),('nor_gl','n'),('arm','a')):
        f=f'{S}/{k}_{q}.jpg'
        if not os.path.exists(f):
            j=json.loads(subprocess.run(['curl','-sSf','https://api.polyhaven.com/files/'+k],capture_output=True,check=True).stdout); subprocess.run(['curl','-sSf','-o',f,j[t]['1k']['jpg']['url']],check=True)
        o.append(np.asarray(Image.open(f).convert('RGB').resize((n,n),Image.LANCZOS),float)/255)
    return o
def fbm(lo,p,ax=1.,ay=1.):
    q=np.hypot(*np.meshgrid(np.fft.fftfreq(n)*n*ax,np.fft.fftfreq(n)*n*ay)); a=np.where(q>=lo,1/np.maximum(q,1)**p,0); x=np.fft.ifft2(np.fft.fft2(r.standard_normal((n,n)))*a).real; return (x-x.mean())/x.std()
def nor(h,k): gy,gx=np.roll(h,-1,0)-np.roll(h,1,0),np.roll(h,-1,1)-np.roll(h,1,1); q=np.dstack([-gx*k,gy*k,np.ones_like(h)]); return q/np.linalg.norm(q,axis=2,keepdims=True)*.5+.5
def bosh(c,m,kon=1.,xr=0.): # o'rtacha rangi m (0..255) bo'ladi, naqshi qoladi
    m=np.array(m)/255.; c=c*(1-xr)+c.mean(2,keepdims=True)*xr; q=c.mean((0,1)); return (((c-q)*kon+q)*(m/q)).clip(0,1)
Q=[]
def qosh(c,N,g,ao=None): # g: g'adirlik
    if ao is not None: c=c*(.45+.55*ao[...,None])
    Q.append((c.clip(0,1),np.dstack([N[...,:2],np.broadcast_to(g,(n,n))]).clip(0,1)))
def surat(k,m,kon=1.,bur=0,nk=1.,g=None,xr=0.):
    d,N,a=ol(k)
    if bur: d,a=np.rot90(d),np.rot90(a); N=np.rot90(N); N=np.dstack([1-N[...,1],N[...,0],N[...,2]]) # 90 gradus buriladi: qiyalik ham
    N=N.copy(); N[...,:2]=.5+(N[...,:2]-.5)*nk; qosh(bosh(d,m,kon,xr),N,a[...,1] if g is None else g,a[...,0])
def mx(c,d,m): return c*(1-m[...,None])+np.asarray(d,float)*m[...,None]
def tish(e,w): return np.clip(1-np.abs(e)/w,0,1) # w kenglikdagi chiziq
def somonli(k,m,kon,nk,xr,qatlar=0): # loy: suratdagi sirt ustiga somon tolalari, kaft izlari, paxsada qatlam choklari
    d,N,a=ol(k); c=bosh(d,m,kon,xr); g=np.random.default_rng(len(k)); im=Image.new('L',(n*2,n*2)); dr=ImageDraw.Draw(im)
    for _ in range(1500):
        x,y=g.random(2)*n*2; b=g.normal(0,.9); l=g.uniform(8,30); e=(np.cos(b)*l,np.sin(b)*l)
        for ox in(-2*n,0,2*n):
            for oy in(-2*n,0,2*n): dr.line([x+ox,y+oy,x+ox+e[0],y+oy+e[1]],fill=int(g.uniform(70,255)),width=int(g.integers(2,4)))
    som=np.asarray(im.resize((n,n),Image.LANCZOS),float)/255; kaft=fbm(4,1.1,.45,1.); h=som*.9+kaft*.9+fbm(20,.9)*.35
    if qatlar: # har ko'tarimi ~90 sm, tik choklari siljigan
        t=n//qatlar; yy=(Y+6*fbm(3,1.6))%n; q=(yy//t).astype(int); xx=(X+5*fbm(4,1.4)+q*n*.37)%(n//2); ck=np.maximum(tish(np.minimum(yy%t,t-yy%t),7.),tish(np.minimum(xx,n//2-xx),4.)*.8); h=h-gf(ck,1.5)*7+np.sin(yy%t/t*np.pi)*2.2; c=c*(1-.42*ck)[...,None]*(1+.05*np.array([.8,-.6,.3,-.3])[q%4])[...,None]
    c=c*(1+.045*kaft)[...,None]; c=mx(c,np.array([.83,.72,.48]),som*.42); M=nor(gf(h,1.),.55); M=np.dstack([np.clip(.5+(N[...,:2]-.5)*nk+(M[...,:2]-.5),0,1),N[...,2]]); qosh(c,M,np.clip(a[...,1],.75,1),a[...,0])
somonli('rough_plaster_broken',(192,162,122),.80,.9,.7)         # 0 loy suvoq
somonli('clay_block_wall',(180,146,106),1.0,1.0,0.,3)      # 1 paxsa
# 2 pishiq g'isht: O'rta Osiyoning yupqa kvadrat g'ishti (24 x 6 sm), har biri o'z tusida, cheti yemirilgan
def gisht(bw,bh,chk,f=None): # -> chok 0..1, har g'ishtga tasodif a,b, balandlik
    q=Y//bh; xx=(X+(q%2)*bw//2)%n; rb=r.random((3,n//bh,n//bw)); a,b,c_=(k[q,xx//bw] for k in rb); ex,ey=np.minimum(xx%bw,bw-1-xx%bw),np.minimum(Y%bh,bh-1-Y%bh); e=np.minimum(ex,ey)+gf(fbm(20,.9),1.2)*.55+(c_-.5)*1.2
    ck=1-np.clip((e-chk)/2.2,0,1); h=(1-ck)*(1+.25*np.clip((e-chk)/7,0,1))+(a-.5)*.30+(xx%bw/bw-.5)*(b-.5)*.35; return ck,a,b,h
cd,cN,ca=ol('clay_plaster'); dag=cd.mean(2); dag=dag/dag.mean(); mayd=.07*fbm(40,.5)+.06*fbm(5,1.1)
ck,a,b,h=gisht(128,32,1.6); c=np.array([196,162,120])/255*(.86+.24*a+mayd)[...,None]*(1+(b-.5)[...,None]*np.array([.06,0,-.07])); c=np.where((b>.95)[...,None],c*[.88,.78,.70],c); c=c*(1-ck[...,None])+np.array([172,152,124])/255*(.86+mayd*1.3)[...,None]*ck[...,None]; h=gf(h*2.4+fbm(60,.6)*.20+fbm(14,.9)*.22,.8)
qosh(c*(.62+.38*np.clip(1-(gf(h,5)-h)*.9,0,1))[...,None],nor(h,.95),.86+.08*ck)                 # 2
surat('worn_brick_wall',(128,125,118),.9,xr=.5)               # 3 kulrang g'isht (Xitoy)
surat('old_planks_02',(120,94,68),1.2)                  # 4 taxta
surat('rough_wood',(124,98,72),1.1)                     # 5 yog'och
surat('thatch_roof_angled',(176,146,92),1.1)            # 6 somon va qamish
d,N,a=ol('dry_mud_field_001'); som=(gf(r.random((n,n))>.9985,(0.6,5))+gf(r.random((n,n))>.9985,(5,.6))+gf(r.random((n,n))>.9988,2.2)*.7); som=(som/som.max()*2.2).clip(0,1); c=bosh(d,(172,146,110),.8); qosh(c*(1-som[...,None]*.5)+np.array([.86,.76,.52])*som[...,None]*.5,N,a[...,1],a[...,0]) # 7 somonli loy tom
surat('grey_roof_tiles',(104,108,106),.7,xr=.6)               # 8 sopol cherepitsa
surat('red_plaster_weathered',(146,62,44),1.)           # 9 qizil devor
d,N,a=ol('rough_linen'); ln=d.mean(2); ln=ln/ln.mean(); chan=1+.022*fbm(2,1.5); qosh((np.array([222,208,180])/255*(ln*chan)[...,None]),N,a[...,1]) # 10 bo'z mato
# 11 adras: patli qirrali yo'llar
x=(X+14*fbm(3,1.6,1.,.4)*np.exp(-((Y%256-128)/70.)**2)+3*np.sin(Y/n*2*np.pi*24))/n*10; k=np.floor(x).astype(int)%5; P=np.array([[150,36,34],[214,184,116],[28,62,104],[206,196,172],[38,96,78]])/255; c=P[k]; e=np.abs(x%1-.5)*2; oy=np.abs((Y+128*(k%2))%256-128)/128; naq=(e*.9+oy*1.25+.09*fbm(20,.6)<.86); ich=(e*.9+oy*1.25+.09*fbm(20,.6)<.45); c=np.where(naq[...,None],P[(k+3)%5]*.95,c); c=np.where(ich[...,None],P[(k+1)%5],c); qosh((gf0(c,(1.2,1.2,0),mode='wrap')*.62+.38*c.mean(2,keepdims=True)*np.array([1.06,1.,.9]))*(ln*chan)[...,None],N,a[...,1])
surat('rustic_stone_wall_02',(150,134,110),.9)          # 12 tosh terma
# 13 koshin: girih (4.8.8 to'rida sakkiz yulduz), ichida gullar va islimiy, oq tasma
NV=lambda a:np.array(a)/255.
def koshin(t):
    e,sf=girih(t); tas=np.clip(1-e/.0035,0,1); ich=np.clip((e-.010)/.004,0,1); og=np.clip(1-np.abs(e-.017)/.0035,0,1); c=np.where((sf==0)[...,None],NV([22,40,104]),np.where((sf==2)[...,None],NV([190,142,58]),NV([24,118,130])))
    il=burama(t//2,k=2)*(e>.022); c=mx(c,NV([214,206,184]),il*(sf==0)*.0); c=mx(c,NV([150,196,182]),il*(sf==1)*.80)
    for k,r1,r2,q in((8,.150,.050,[212,204,182]),(8,.135,.045,[28,126,140]),(8,.085,.035,[196,150,66]),(8,.060,.020,[20,34,92]),(8,.026,.0,[214,206,184])): c=mx(c,NV(q),np.clip(gul(X,Y,t,k,r1,r2)*t/2,0,1)*(sf==0))
    for k,r1,r2,q in((4,.050,.030,[214,206,184]),(4,.030,.018,[150,52,40])): c=mx(c,NV(q),np.clip(gul(X+t/2,Y+t/2,t,k,r1,r2)*t/2,0,1))
    c=mx(c,NV([30,30,34]),np.clip(1-np.abs(e-.006)/.003,0,1)*.8); c=mx(c,NV([212,206,188]),og*(sf==0)*.55); c=mx(c,NV([218,210,190]),tas)
    k=t//2; chok=np.maximum(tish(np.minimum(X%k,k-X%k),1.9),tish(np.minimum(Y%k,k-Y%k),1.9)); idx=r.random((n//k,n//k))[Y//k,X//k]-.5; kir=np.clip(fbm(3,1.6)-1.0,0,1)*.28; sin_=np.clip(fbm(9,1.1)-2.1,0,1); c=c*(1+.05*fbm(6,1.)+.035*fbm(70,.4)+idx*.16)[...,None]*(1-.5*chok-kir)[...,None]; c=mx(c,NV([178,150,116]),np.clip(sin_*3,0,1))
    h=gf(tas*1.1+.5*(e<.006)*0-chok*1.6+fbm(30,.8)*.10-np.clip(sin_*3,0,1)*2.2+idx*.4,1.); qosh(c,nor(h,.85),np.clip(.20+.45*chok+.5*kir+np.clip(sin_*3,0,1)*.6,0,1))
koshin(512)
# 14 gumbaz: tik firuza g'ishtchalar, sirtida suvdek yaltiroq to'lqin, orasida ko'k zanjir naqsh
ck,a,b,h=gisht(64,32,1.3); q=Y//32; m=((X+(q%2)*32)%n)//64; zan=(np.abs(((2*m-(q%2))%16)-8)+np.abs(q%16-8)); kb=zan==8; oq2=zan==0; yo=b>.975
c=NV([34,132,138])*(.74+.44*a+.05*fbm(4,1.2)+.05*fbm(50,.5))[...,None]*(1+(b-.5)[...,None]*np.array([-.25,.02,.10])); c=np.where(kb[...,None],NV([24,62,124])*(.85+.35*a)[...,None],c); c=np.where(oq2[...,None],NV([196,188,162])*(.9+.15*a)[...,None],c); c=np.where(yo[...,None],NV([176,146,108])*(.8+.3*a)[...,None],c)
qosh(mx(c,NV([128,116,96]),ck*.85),nor(gf(h*1.9+fbm(18,1.)*.30,.8),.9),np.where(yo,.85,.16+.10*b)+.6*ck)
# 15 o'yma eshik: chuqur girih, oraliqlarida islimiy, qirrali rom; soyasi balandlikdan
wd,wN,wa=ol('rough_wood'); t=512; u,v=np.abs((X%t)/t-.5),np.abs((Y%t)/t-.5); e,sf=(np.roll(z,(t//2,t//2),(0,1)) for z in girih(t,67.5,.014)); tas=np.clip(1-e/.008,0,1); il=burama(256,k=2)*np.clip((e-.018)/.006,0,1); g8=np.clip(gul(X+t/2,Y+t/2,t,8,.120,.055)*26,0,1); g4=np.clip(gul(X,Y,t,4,.050,.035)*40,0,1)
h=np.maximum(tas,.10+.55*il*(sf!=0)); h=np.maximum(h,np.where(sf==0,.15+.60*g8-.35*np.clip(gul(X+t/2,Y+t/2,t,8,.055,.02)*40,0,1),0)); h=np.maximum(h,g4*.8); ram=np.maximum(u,v); h=np.where(ram>.455,1.05-.45*tish(ram-.463,.006)-.9*tish(.5-ram,.0045),h); hg=gf(h,1.1)
soy=np.clip(1-(gf(h,9)-h)*1.1,.25,1.15)*np.clip(.45+.75*gf(h,1.5),0,1.1); c=bosh(wd,(150,102,62),1.)*soy[...,None]; c=mx(c,NV([44,24,14]),np.clip(1-hg*2.2,0,1)*.55); N2=nor(hg*9,.55); N2[...,:2]=np.clip(N2[...,:2]+(wN[...,:2]-.5)*.5,0,1); qosh(c,N2,.80-.22*np.clip(hg,0,1))
# 16 panjara: qiya va tik to'r, orqasi qorong'i
t=128; u,v=(X%t),(Y%t); d_=np.minimum.reduce([np.abs((X+Y)%t-t/2)/1.41,np.abs((X-Y)%t-t/2)/1.41]); d2=np.minimum(np.minimum(X%t,t-X%t),np.minimum(Y%t,t-Y%t)); q=np.maximum(np.clip((9.5-d_)/2.5,0,1),np.clip((7.5-d2)/2.5,0,1)); c=bosh(wd,(134,98,64),.9)*(.55+.45*gf(q,1.5))[...,None]*q[...,None]+np.array([16,13,11])/255*(1-q[...,None]); qosh(c,nor(gf(q,2.)*4.,.8),.75)
surat('rusty_metal_02',(74,64,56),.35)                  # 17 temir
# 18 sopol: pishgan loy, aylana izlari
d,N,a=ol('clay_plaster'); iz=.5*np.sin(Y/n*2*np.pi*46+fbm(2,1.6)*.8)+.35*fbm(2,1.,4.,.1); c=np.array([170,104,66])/255*(1+.05*iz+.09*fbm(2,1.3)+.04*fbm(40,.5))[...,None]; ok=np.clip(fbm(3,1.2)-.8,0,1)*.4; qosh(c*(1-ok[...,None])+np.array([206,176,140])/255*ok[...,None],nor(gf(iz*.6+fbm(60,.6)*.15,1.),.6),.72)
surat('wood_trunk_wall',(116,96,76),1.35,bur=1,nk=1.4)  # 19 xoda (yotiq)
# 20 kigiz: bosilgan jun - mayda tolalar, yo'l-yo'l choklar, dog' va burma
tol=np.zeros((n,n))
for ax,ay in((1.,.16),(.16,1.),(.5,.35)): tol+=np.abs(fbm(40,.55,ax,ay))
tol=(tol-tol.mean())/tol.std(); bur=fbm(3,1.5,1.,.45); chk=tish(np.minimum(Y%512,512-Y%512)+fbm(5,1.2)*2.,3.); tik_=chk*((X//14)%2); dog=np.clip(fbm(3,1.4)-.6,0,1)
c=NV([218,204,174])*(1+.055*tol+.05*bur+.03*fbm(2,1.6))[...,None]; c=mx(c,NV([150,134,108]),dog*.35); c=mx(c,NV([96,74,54]),tik_*.75); qosh(c*(1-.25*chk[...,None]),nor(gf(tol*.45+bur*1.6-chk*2.5,1.),.9),.96)
# 21 bannoiy: pishiq g'isht ustida sirlangan g'ishtlardan qiya naqsh
ck,idd,b2,h=gisht(64,32,1.5); q=Y//32; m=((X+(q%2)*32)%n)//64; gx=(2*m-(q%2))%32; A8=np.abs(gx%16-8); B8=np.abs(q%16-8); D=A8+B8; kok=(D==8)|(D==0); fir=(D==4); oq3=(D==2)|((np.abs(A8-8)+np.abs(B8-8))==0) # bannoiy: qo'sh romb, o'rtasida gul
c=NV([196,160,116])*(.82+.30*idd+mayd)[...,None]; c=np.where(kok[...,None],NV([22,48,120])*(.8+.45*idd[...,None]),c); c=np.where(fir[...,None],NV([30,140,148])*(.8+.4*idd[...,None]),c); c=np.where(oq3[...,None],NV([214,206,186])*(.9+.15*idd[...,None]),c); sir=kok|fir|oq3
qosh(mx(c,NV([168,148,120])*.9,ck*.85),nor(gf(h*2.2+sir*.5+fbm(40,.6)*.14*(~sir),.85),.95),np.where(sir,.20,.86)+.4*ck*sir)
# 22 gilam: turkman guli, tugunlari ko'rinadi
k=128; q=n//(k*2); g=turkman(k); g=np.tile(g,(2,2)).repeat(q,0).repeat(q,1); P=NV([[132,30,28],[26,32,60],[218,200,160],[170,58,36],[30,84,92],[206,152,66]]); c=P[g]; tg=np.minimum(1,np.abs(np.sin(X/n*np.pi*k*2))*.55+.6)*np.minimum(1,np.abs(np.sin(Y/n*np.pi*k*2))*.55+.6); abr=fbm(2,1.2,.05,1.)*.07 # abrash: bo'yoq tusi qator bo'ylab o'zgaradi
c=c*.86+c.mean(2,keepdims=True)*.14; qosh(c*(tg*(1+abr+.06*fbm(110,.3)))[...,None],nor(gf(tg*2.2+fbm(60,.5)*.25,.7),.7),.95)
surat('white_sandstone_bricks_03',(196,178,146),.8)     # 23 yo'nilgan tosh
assert len(Q)==24
for i,(yor,oq_) in {10:(.80,0),20:(.84,0),13:(.92,.10),14:(.94,.08),21:(.94,.10)}.items(): c,*q=Q[i]; Q[i]=((c*(1-oq_)+c.mean(2,keepdims=True)*oq_)*yor,*q) # sirlangan koshin va bo'z: chang bosgan, oftobda oqarib ketmaydi
for f,i in(('bino',0),('bino_n',1)): Image.fromarray((np.vstack([np.hstack([Q[a*4+b][i] for b in range(4)]) for a in range(6)])*255).astype('u1')).save(f'rasm/{f}.jpg',quality=93 if i==0 else 95,subsampling=0); print(f,os.path.getsize(f'rasm/{f}.jpg')>>10,'KB')
