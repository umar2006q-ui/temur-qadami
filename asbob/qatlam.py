"""Bino va buyum materiallari: 24 qatlam 1024x1024 (rasm/bino.jpg rang, rasm/bino_n.jpg: r,g bo'rtma, b g'adirlik). python3 asbob/qatlam.py <vaqtinchalik papka>
Suratdan: Poly Haven (CC0), papkaga o'zi yuklaydi. Koshin, bannoiy, gumbaz, o'yma, panjara, adras, gilam shu yerda hisoblanadi. Tartibi asbob/usta.py QAT bilan bir xil"""
import sys,os,json,subprocess,numpy as np
from PIL import Image
from scipy.ndimage import gaussian_filter as gf0, zoom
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
def tish(e,w): return np.clip(1-np.abs(e)/w,0,1) # w kenglikdagi chiziq
surat('rough_plaster_broken',(188,160,122),.85,xr=.7)         # 0 loy suvoq
surat('clay_block_wall',(178,146,108),1.15,nk=1.3)      # 1 paxsa
surat('yellow_brick',(186,152,110),.75)                 # 2 pishiq g'isht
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
# 13 koshin: sakkiz qirrali yulduz va xoch, oq hoshiya
def koshin(t,yul,xoch,osh,gul):
    u,v=(X%t)/t-.5,(Y%t)/t-.5; s=lambda a,b,R:np.minimum(np.maximum(abs(a),abs(b)),(abs(a)+abs(b))/1.41421)-R; d1=s(u,v,.335); f=np.where(abs(u)<.5,1,1); ho=np.abs(d1)<.018
    R=np.hypot(u,v); A=np.arctan2(v,u); g1=R<.15+.055*np.cos(8*A); g2=np.abs(R-.245)<.012; u2,v2=(u+1)%1-.5,(v+1)%1-.5; R2=np.hypot(u2,v2); A2=np.arctan2(v2,u2); g3=R2<.085+.045*np.cos(4*A2)
    b=fbm(6,1.,)*.06+.05*fbm(60,.5); idx=((X//t)*7+(Y//t)*13)%5/5-.4; c=np.where((d1<0)[...,None],yul,xoch); c=np.where((ho|g2&(d1<0))[...,None],osh,c); c=np.where((g1&(d1<0))[...,None],gul,c); c=np.where((R<.05)[...,None],xoch,c); c=np.where((g3&(d1>0))[...,None],osh,c)
    chok=np.maximum(tish(np.minimum(X%t,t-X%t),2.5),tish(np.minimum(Y%t,t-Y%t),2.5)); kir=np.clip(fbm(3,1.4)-1.1,0,1)*.35; h=gf(-np.abs(np.minimum(np.abs(d1),.02)-.02)*18+(fbm(30,.8))*.12-chok*1.5,1.2)
    qosh(np.array(c)/255*(1+b+idx*.10)[...,None]*(1-.55*chok-kir)[...,None],nor(h,.9),.22+.5*chok+.5*kir)
koshin(256,[30,50,104],[36,112,120],[214,206,184],[182,146,72])
# 14 gumbaz: mayda firuza g'ishtchalar, har biri o'z tusida
bh,bw=32,64; q=Y//bh; xx=(X+(q%2)*bw//2)%n; rb=r.random((2,32,16)); idd=rb[0][q,xx//bw]; id2=rb[1][q,xx//bw]; chok=np.maximum(tish(np.minimum(xx%bw,bw-xx%bw),2.6),tish(np.minimum(Y%bh,bh-Y%bh),2.6)); ko=(id2>.965)*1.
c=np.array([46,116,120])/255*(.84+.28*idd+.05*fbm(4,1.2))[...,None]; c=np.where((idd>.86)[...,None],np.array([36,86,116])/255,c); c=c*(1-ko[...,None])+np.array([176,146,108])/255*ko[...,None]; c=c*(1-chok[...,None]*.75)+np.array([150,132,104])/255*chok[...,None]*.75; qosh(c,nor(gf(-chok*2.-ko*1.2+(idd-.5)*.5,1.1),.8),.2+.55*np.maximum(chok,ko))
# 15 o'yma eshik: girih kesishmalari va islimiy o'rta
wd,wN,wa=ol('rough_wood'); t=512; u,v=(X%t)/t-.5,(Y%t)/t-.5; s8=lambda R:np.minimum(np.maximum(abs(u),abs(v)),(abs(u)+abs(v))/1.41421)-R; A=np.arctan2(v,u); R=np.hypot(u,v); us=((u+1)%1-.5); vs=((v+1)%1-.5); R2=np.hypot(us,vs); A2=np.arctan2(vs,us)
h=np.zeros((n,n))
for ch in(np.abs(s8(.40)),np.abs(s8(.24)),np.abs(R2-.16),np.abs(abs(u)-abs(v))/1.41+np.where(R<.24,.1,0)): h=np.maximum(h,np.clip(1.6-ch/.012,0,1))
h=np.maximum(h,np.clip((.13+.05*np.cos(8*A)-R)*22,0,1)*.9); h=np.maximum(h,np.clip((.075+.035*np.cos(6*A2)-R2)*26,0,1)*.9); h=np.maximum(h,(np.abs(np.sin(26*u)*np.sin(26*v))>.72)*(R>.27)*(R2>.2)*.45); ram=np.maximum(np.abs(u),np.abs(v))>.468; h=np.where(ram,1.05,h); ao=np.clip(.35+.65*gf(h,1.2)+.9*(gf(h,1.)-gf(h,9)),.25,1.15); c=bosh(wd,(126,84,50),.9)*ao[...,None]; NN=nor(gf(h,1.6)*5.,.75); NN[...,:2]+=(wN[...,:2]-.5)*.5; qosh(c,NN,.62)
# 16 panjara: qiya va tik to'r, orqasi qorong'i
t=128; u,v=(X%t),(Y%t); d_=np.minimum.reduce([np.abs((X+Y)%t-t/2)/1.41,np.abs((X-Y)%t-t/2)/1.41]); d2=np.minimum(np.minimum(X%t,t-X%t),np.minimum(Y%t,t-Y%t)); q=np.maximum(np.clip((9.5-d_)/2.5,0,1),np.clip((7.5-d2)/2.5,0,1)); c=bosh(wd,(134,98,64),.9)*(.55+.45*gf(q,1.5))[...,None]*q[...,None]+np.array([16,13,11])/255*(1-q[...,None]); qosh(c,nor(gf(q,2.)*4.,.8),.75)
surat('rusty_metal_02',(74,64,56),.35)                  # 17 temir
# 18 sopol: pishgan loy, aylana izlari
d,N,a=ol('clay_plaster'); iz=.5*np.sin(Y/n*2*np.pi*46+fbm(2,1.6)*.8)+.35*fbm(2,1.,4.,.1); c=np.array([170,104,66])/255*(1+.05*iz+.09*fbm(2,1.3)+.04*fbm(40,.5))[...,None]; ok=np.clip(fbm(3,1.2)-.8,0,1)*.4; qosh(c*(1-ok[...,None])+np.array([206,176,140])/255*ok[...,None],nor(gf(iz*.6+fbm(60,.6)*.15,1.),.6),.72)
surat('wood_trunk_wall',(116,96,76),1.35,bur=1,nk=1.4)  # 19 xoda (yotiq)
kz=fbm(30,.55)*.5+fbm(4,1.2)*.5; qosh(np.array([206,196,174])/255*(1+.05*kz+.02*fbm(2,1.6))[...,None],nor(gf(fbm(24,.7),1.2)*.6,.9),.96) # 20 kigiz
# 21 bannoiy: pishiq g'isht ustida sirlangan g'ishtlardan qiya naqsh
bh,bw=32,64; q=Y//bh; m=((X+(q%2)*32)%n)//bw; e=(2*m-(q%2))%32; D=np.abs(e%16-8)+np.abs(q%16-8); kok=(D==8)|(D==0); fir=(D==4); xx=(X+(q%2)*32)%n; chok=np.maximum(tish(np.minimum(xx%bw,bw-xx%bw),2.8),tish(np.minimum(Y%bh,bh-Y%bh),2.8)); idd=r.random((32,16))[q,m]
c=np.array([190,154,112])/255*(.86+.26*idd+.07*fbm(30,.6))[...,None]; c=np.where(kok[...,None],np.array([24,52,122])/255*(.85+.35*idd[...,None]),c); c=np.where(fir[...,None],np.array([26,134,146])/255*(.85+.35*idd[...,None]),c); qosh(c*(1-.42*chok[...,None]),nor(gf(-chok*2.2+(idd-.5)*.5+fbm(40,.6)*.12,1.),.85),np.where(kok|fir,.25,.88)+.0*chok)
# 22 gilam: sakkizburchak gullar, hoshiya
t=256; u,v=np.abs((X%t)/t-.5),np.abs((Y%t)/t-.5); o8=np.maximum(np.maximum(u,v),(u+v)*.76); c=np.full((n,n,3),[126,28,30.]); st=lambda b,q: c.__setitem__(b,q)
st(o8<.42,[24,34,66]); st(o8<.385,[156,46,34]); st((o8<.385)&((u*16).astype(int)+(v*16).astype(int)<4),[214,186,132]); st(o8<.17,[26,58,84]); st((u+v)<.10,[214,164,72]); st((np.maximum(u,v)>.47),[206,176,122]); st((np.maximum(.5-u,.5-v)<.16)&((.5-u)+(.5-v)<.16),[208,150,66])
q=n//128; c=c[::q,::q].repeat(q,0).repeat(q,1); ip=.12*np.sin(X/n*2*np.pi*256)*np.sin(Y/n*2*np.pi*256); c=c*.75+c.mean(2,keepdims=True)*.25; qosh(c/255*(1+.07*fbm(3,1.2)+ip+.08*fbm(120,.3))[...,None],nor(ip*3.+fbm(60,.5)*.2,.5),.95)
surat('white_sandstone_bricks_03',(196,178,146),.8)     # 23 yo'nilgan tosh
assert len(Q)==24
for i,(yor,oq_) in {10:(.80,0),20:(.80,0),13:(.86,.14),14:(.92,.10),21:(.90,.16)}.items(): c,*q=Q[i]; Q[i]=((c*(1-oq_)+c.mean(2,keepdims=True)*oq_)*yor,*q) # sirlangan koshin va bo'z: chang bosgan, oftobda oqarib ketmaydi
for f,i in(('bino',0),('bino_n',1)): Image.fromarray((np.vstack([np.hstack([Q[a*4+b][i] for b in range(4)]) for a in range(6)])*255).astype('u1')).save(f'rasm/{f}.jpg',quality=93 if i==0 else 95,subsampling=0); print(f,os.path.getsize(f'rasm/{f}.jpg')>>10,'KB')
