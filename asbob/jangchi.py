"""Realistik ot va jangchi: ochiq (CC-BY) modellarni bitta atlasga yig'adi, egarga o'tqazadi, bo'g'im vaznlarini hisoblaydi.
python3 asbob/jangchi.py <vaqtinchalik papka>   (mualliflar: litsenziya.txt)
Bitta modelda hamma bosh, bosh kiyim, kiyim, qurol va ot jabdug'i turadi; shader har askarga o'zinikini tanlaydi, qolganini yig'ib qo'yadi.
UV2.x = qism + 16*ot tanasi + 32*to'plam (TOP), UV2.y = 4-bo'g'im vazni yoki soqol tolasidagi o'rni, COLOR.rgb = 1..3-bo'g'im vaznlari"""
import sys,os,json,struct,subprocess,gzip,numpy as np,trimesh
from PIL import Image
from scipy.ndimage import gaussian_filter
from scipy.spatial.transform import Rotation as Rot
S=sys.argv[1]; os.makedirs(S+'/glb',exist_ok=True)
MANBA=dict(ot='72506539',jabduq='98c3f1c4',tuya='44ef2ea4',qoy='67abff74',echki='2624ac2c',odam2='e9bccd39',dubulga2='5b082c77',jangchi='297c2536',yurish='b08743c2',qilich='ca2dff9c',kamon='0c583d23',dubulga='cb7f69c4',yuz='fe062abf',sigir='99d333e3',it='c421cc55',tovuq='98830a78',xoroz='f0acb761',yuz_e='ee452cc4',yuz_q='a2a64ad5',yuz_a='cf6dbd73',yuz_b='0c29ce1d',yuz_d='1c98bf4d')
BODY,FL,FR,BL,BR,NECK,TAIL,RARM,LARM,CLOAK,BOSH,SOCH=range(12)
TOP=dict(yuz=1,yuz2=2,yuz3=3,soqol=4,soqol2=5,soqol3=6,sovut_d=7,usmon=8,kamon_d=9,salla=10,telpak=11,doppi=12,sovut=13,chopon=14,qalqon=15,qilich=16,gurzi=17,tayoq=18,kigiz=19,gilam=20,zirh=21,niqob=22,xurjun=23,romol=24,koylak=25,ketmon=26,shlyapa=27,yuz4=28,soqol4=29,yuz_b=30)
def yukla(k):
    u=MANBA[k]; f=f'{S}/glb/{u}.glb'
    if not os.path.exists(f):
        B='https://huggingface.co/datasets/allenai/objaverse/resolve/main/'
        if not os.path.exists(S+'/paths.gz'): subprocess.run(['curl','-sfL','-o',S+'/paths.gz',B+'object-paths.json.gz'],check=True)
        p=next(v for q,v in json.load(gzip.open(S+'/paths.gz')).items() if q.startswith(u)); subprocess.run(['curl','-sfL','-o',f,B+p],check=True)
    s=trimesh.load(f,process=False); r=[]
    for n in s.graph.nodes_geometry:
        T,g=s.graph[n]; m=s.geometry[g]; v=trimesh.transform_points(m.vertices,T); N=np.asarray(m.vertex_normals)@np.linalg.inv(T[:3,:3]); r.append([v,N/np.linalg.norm(N,axis=1,keepdims=True).clip(1e-9),np.asarray(getattr(m.visual,'uv',None) if getattr(m.visual,'uv',None) is not None else np.zeros((len(v),2))),np.asarray(m.faces),getattr(m.visual,'material',None)])
    return r
# ---------- atlas ----------
AW,AH=3072,3072; A=np.zeros((AH,AW,3)); A[:]=.2; Nm=np.zeros((AH,AW,3)); Nm[:]=(.5,.5,1); O=np.zeros((AH,AW,3)); O[:]=(0,.8,0)
def rasm(im,n): return np.asarray(im.convert('RGB').resize((n,n),Image.LANCZOS),float)/255
def katak(x,y,n,mat=None,niqob=None,rang=None,orm=(0,.8,0),nor=None):
    """materialni atlasga qo'yadi; niqob = jamoa rangi tushadigan joy (ORM.r)"""
    if mat is not None:
        c=rasm(mat.baseColorTexture,n)*np.array((mat.baseColorFactor if mat.baseColorFactor is not None else [255]*4)[:3])/255
        if mat.normalTexture: Nm[y:y+n,x:x+n]=rasm(mat.normalTexture,n)
        o=np.zeros((n,n,3)); o[...,1]=.8; q=getattr(mat,'metallicRoughnessTexture',None)
        if q: q=rasm(q,n); o[...,1]=q[...,1]; o[...,2]=q[...,2]
        if getattr(mat,'occlusionTexture',None): c=c*(.35+.65*rasm(mat.occlusionTexture,n)[...,:1])
    else: c=rang; o=np.zeros((n,n,3)); o[:]=orm
    if nor is not None: Nm[y:y+n,x:x+n]=nor
    if niqob is not None:
        m=niqob(c); o[...,0]=m; l=c.mean(-1,keepdims=True); c=np.where(m[...,None]>.02,l/max(1e-6,np.median(l[m>.02]))*.5,c)
    A[y:y+n,x:x+n]=np.clip(c,0,1); O[y:y+n,x:x+n]=o
    return lambda uv:np.c_[(x+np.clip(uv[:,0],.002,.998)*n)/AW,(y+(1-np.clip(uv[:,1],.002,.998))*n)/AH]
def joylangan(P,f): return [[v,N,f(uv),F] for v,N,uv,F,_ in P]
ot=yukla('ot'); jb=yukla('jabduq'); jn=yukla('jangchi'); ql=yukla('qilich'); km=yukla('kamon'); db=yukla('dubulga'); db2=yukla('dubulga2'); o2=yukla('odam2'); ty=yukla('tuya'); qy=yukla('qoy'); ec=yukla('echki'); sg=yukla('sigir'); it=yukla('it'); tv=yukla('tovuq'); xr=yukla('xoroz')
def torso(c):
    n=len(c); m=np.where(c[...,0]>c[...,2]*1.22,.55,0.); m[:int(.34*n),int(.08*n):int(.62*n)]=1; return m
M={}
for v,N,uv,F,m in jb:
    if m.name=='08___Default': M['egar']=katak(2048,1024,512,m)
for v,N,uv,F,m in jn: M[m.name]={'Torso':lambda:katak(2048,0,1024,m,torso),'material':lambda:katak(0,1024,1024,m),'Helmet':lambda:katak(2048,1536,512,m)}[m.name]()
M['q']=katak(2560,1536,512,ql[0][4]); M['d']=katak(1024,1024,512,db[0][4]); M['tuya']=katak(1024,0,1024,ty[0][4]); M['d2']=katak(1024,2048,512,db2[0][4]); M['qoy']=katak(1024,2560,512,qy[0][4]); M['echki']=katak(1536,2560,512,ec[0][4]); M['sigir']=katak(512,2560,512,sg[0][4]); M['it']=katak(2560,2560,256,it[0][4]); M['tovuq']=katak(2816,2560,256,tv[0][4]); M['xoroz']=katak(2560,2816,256,xr[0][4])
A[2048:2560,1024:1536]=np.clip(A[2048:2560,1024:1536]*1.6+.04,0,1)
r=np.random.default_rng(3); yy,xx=np.mgrid[0:512,0:512]/511.; R=np.hypot(xx-.5,yy-.5)*2; T=np.arctan2(yy-.5,xx-.5)
sh=r.random((512,512))*.12-.06
def bal(h,k=3.): gy,gx=np.gradient(h); n=np.dstack([-gx*k,gy*k,np.ones_like(h)]); return n/np.linalg.norm(n,axis=2,keepdims=True)*.5+.5
# qalqon: teri, temir gardish, mixlar
mix=((np.abs(R-.8)<.03)&(np.abs((T*12/np.pi)%1-.5)<.2))|(R<.2)|(R>.93)|(np.abs(R-.5)<.015); c=np.where(mix[...,None],[.5,.47,.42],[.45,.2,.14])+sh[...,None]*.8
q=katak(1536,1024,512,rang=c,orm=(0,.55,.1),nor=bal(mix*.9+sh,2.)); O[1024:1536,1536:2048,0]=np.where(mix,0,1); O[1024:1536,1536:2048,2]=np.where(mix,.8,0); M['s']=q
# plash: to'q ko'k baxmal, zar hoshiya
z=(yy>.93)|(xx<.035)|(xx>.965); to=.5+.5*np.sin(xx*256*np.pi/2)*np.sin(yy*256*np.pi/2); c=np.where(z[...,None],[.62,.44,.15],[.03,.075,.24])*(.75+.5*to[...,None])+sh[...,None]*.1
M['p']=katak(1024,1536,512,rang=c,orm=(0,.75,0),nor=bal(to*.5+z*.6,2.))
def tola_shovqin(n,cho,seed): # bir tomonga cho'zilgan ingichka tolalar
    q=np.random.default_rng(seed).random((n,n)); a=gaussian_filter(q,(cho,.7),mode='wrap'); b=gaussian_filter(q,(cho*2,2.5),mode='wrap'); a=(a-a.mean())/a.std(); b=(b-b.mean())/b.std(); return a*.6+b*.5
# soch: soqol, yol va dum tolalari (kulrang, tusini shader beradi)
t=tola_shovqin(512,14,4); c=np.clip(.55+t*.16,.1,1)[...,None]*[1,1,1]; M['soch']=katak(2560,1024,512,rang=c,orm=(0,.5,0),nor=bal(t*.5,2.))
# mayda buyumlar: cho'p, charm, temir, mo'yna, do'ppi, salla matosi (128..256 li kataklar)
c=np.zeros((512,512,3)); h=np.zeros((512,512)); c[:]=(.16,.09,.05); w=tola_shovqin(512,18,6); c*=(1+w*.25)[...,None]; h+=w*.25
def bolak(x0,y0,n,rg,hh,o=None):
    c[y0:y0+n,x0:x0+n]=rg; h[y0:y0+n,x0:x0+n]=hh
    if o: orm_y[y0:y0+n,x0:x0+n]=o
orm_y=np.zeros((512,512,3)); orm_y[:]=(0,.7,0); g=np.mgrid[0:256,0:256]; Y2,X2=g/255.
z=gaussian_filter(r.random((256,256)),1.2,mode='wrap'); z=(z-z.mean())/z.std(); bolak(256,0,256,(np.array([.16,.1,.06])*(1+z[...,None]*.35)).clip(0,1),z*1.1,(0,.95,0)) # mo'yna
z=r.random((128,128)); bolak(0,0,128,np.array([.42,.41,.39])*(1+(z[...,None]-.5)*.12),z*.1,(0,.38,.95)) # temir
bolak(128,0,128,np.array([.2,.11,.06])*(1+(z[...,None]-.5)*.3),z*.5,(0,.55,0)) # charm
Y1,X1=np.mgrid[0:256,0:256]/255.; gul=((np.hypot((X1*12)%1-.5,(Y1*5)%1-.5)<.27)&(np.hypot((X1*12)%1-.42,(Y1*5)%1-.34)>.2))|(Y1<.05)|(np.abs(Y1-.94)<.02); bolak(256,256,256,np.where(gul[...,None],[.50,.47,.40],[.03,.032,.038]),gul*.6,(0,.8,0)) # do'ppi
bur=np.abs(((Y1*9+X1*1.5+.25*np.sin(X1*19))%1)-.5)*2; bolak(0,256,256,(.72+.2*bur)[...,None]*np.ones(3),bur*3.,(0,.85,0)) # salla burmalari
poxol=np.array([.40,.31,.16])*(1+.22*np.sin(X2*70)*np.sin(Y2*60))[...,None]; bolak(128,128,128,poxol[:128,:128],0.,(0,.9,0))
def kichik(x0,y0,n): f=M_y; return lambda uv:f(np.c_[(x0+np.clip(uv[:,0]%1.0001,.03,.97)*n)/512,1-(y0+(1-np.clip(uv[:,1]%1.0001,.03,.97))*n)/512])
M_y=katak(1536,1536,512,rang=np.clip(c,0,1),orm=(0,.7,0),nor=bal(h*.4,2.)); O[1536:2048,1536:2048]=orm_y
M['y']=lambda uv:kichik(0,128,128)(uv); M['moyna']=kichik(256,0,256); M['temir']=kichik(0,0,128); M['charm']=kichik(128,0,128); M['doppi']=kichik(256,256,256); M['salla']=kichik(0,256,256); M['yp']=kichik(128,128,128)
# qo'l terisi: o'z suratidan
def teri(x,y,mat,n=512,k=(1.0,.93,.86)):
    c=rasm(mat.baseColorTexture,n); l=c.mean(-1); s=(c[...,2]>c[...,0]*.80)&(l<.75); c=np.where(gaussian_filter(s.astype(float),1.2)[...,None]>.35,c.mean(-1,keepdims=True)*[.34,.27,.22],c); return katak(x,y,n,rang=c*k,orm=(0,.56,0),nor=bal(gaussian_filter(l,.7)*2.2,2.2))
M['yuz2']=teri(0,2560,next(p[4] for p in o2 if p[4].name=='Bodymat.2'),k=(.86,.73,.62))
# yuzlar: hamma boshning to'ri va UV'si bitta (skullvez), shuning uchun shakli va terisi qo'shib aralashtiriladi: har juftlikdan yangi odam chiqadi
def bosh_ol(k):
    v,N,uv,F,m=yukla(k)[0]; u,j=np.unique(np.round(v/1e-5).astype(int),axis=0,return_inverse=True); j=j.ravel()
    import scipy.sparse as sp; from scipy.sparse.csgraph import connected_components as cc
    l=cc(sp.coo_matrix((np.ones(3*len(F)),(j[F].ravel(),j[np.roll(F,1,1)].ravel())),(len(u),)*2),False)[1][j]; k3=np.argsort(-np.bincount(l))[:3]
    return v,uv,F,[l==i for i in k3],np.asarray(m.baseColorTexture.convert('RGB').resize((1024,1024)),float)/255 # teri va ikki ko'z soqqasi
HB={k:bosh_ol(k) for k in('yuz','yuz_e','yuz_q','yuz_a','yuz_b','yuz_d')}; UVB,FB,QB=HB['yuz'][1:4]
XU,YU=UVB[:,0]*1024,(1-UVB[:,1])*1024; TY,TX=np.mgrid[0:1024,0:1024]; KES=(318,436,264) # surat ichidagi yuz bo'lagi: x, y, tomoni
def xira(c,s): return np.dstack([gaussian_filter(c[...,i],s,mode='nearest') for i in range(3)])
def tozala(c): # suratga yopishib qolgan yorug'lik va bo'yoq olib tashlanadi, hamma yuz bitta teri tusiga keladi
    c=c.copy(); c[:256]=c[257]; c[:,768:]=c[:,766:767]; ko=(c[...,2]>c[...,0]*.92)[...,None]; c=np.where(ko,c.mean(-1,keepdims=True)*[1.08,.98,.9],c); return c
ASL=tozala(HB['yuz_a'][4]); TERI=xira(ASL,40); TUS=TERI.mean((0,1)); TUS=TUS*.8+TUS.mean()*.2; ASL_=ASL*TUS/TERI
def yuz_surat(q): c=sum(w*tozala(HB[k][4]) for k,w in q.items()); return c*(TUS/xira(c,40))
def joy_surat(v): # har piksel boshning qaysi nuqtasi
    from scipy.interpolate import LinearNDInterpolator; k=QB[0]; return LinearNDInterpolator(np.c_[XU[k],YU[k]],v[k],fill_value=0)(np.c_[TX.ravel(),TY.ravel()]).reshape(1024,1024,3)
SOCHLI=joy_surat(HB['yuz_a'][0]); xs,ys,zs=np.moveaxis(SOCHLI,-1,0); shv=gaussian_filter(np.random.default_rng(12).standard_normal((1024,1024)),2.5); shv/=shv.std()
chiz=np.interp(zs,[-.13,-.055,-.032,-.022,.004,.012,.028,.040,.056,.078,.10],[-.058,-.048,-.030,.030,.034,-.010,-.012,.052,.072,.092,.104]) # soch chizig'i: ensa, quloq, chakka, peshona
SM=np.clip((ys-chiz)/.007+shv*.55+.5,0,1)
for cx,cy,r_ in((160,580,62),(442,852,64)): SM*=np.clip((np.hypot(TX-cx,TY-cy)-r_)/8,0,1) # quloq
SOQ=np.clip(1-(ys+.034-np.clip((np.abs(xs)-.03)*1.1,0,.06))/.012,0,1)*np.clip((zs-.004)/.02,0,1)*np.clip((ys+.105)/.012,0,1); SOQ=np.maximum(SOQ,np.clip(1-np.abs(ys+.026)/.007,0,1)*(np.abs(xs)<.03)*(zs>.05)) # qirtishlangan soqol o'rni
tolm=tola_shovqin(1024,7,14)
def yuz_yoz(c,x,y,n,kes=None,soq=0.,g=.52):
    m=np.maximum(SM,SOQ*soq); c=c*(1+shv*.012)[...,None]; c=np.where((SM>.02)[...,None],c*(1-SM[...,None])+np.clip(.5+tolm*.14,.12,.95)[...,None]*SM[...,None],c); l=c.mean(-1); pr=np.random.default_rng(6).standard_normal((1024,1024)); h=gaussian_filter(l,.6)*3.2+gaussian_filter(pr,.9)*.10+SM*tolm*.35
    x0,y0,s=kes or(0,256,768); q=lambda a:np.asarray(Image.fromarray((np.clip(a[y0:y0+s,x0:x0+s],0,1)*255).astype('uint8')).resize((n,n),Image.LANCZOS),float)/255
    katak(x,y,n,rang=q(c),orm=(0,g,0),nor=q(bal(h,2.4))); O[y:y+n,x:x+n,0]=q(m); O[y:y+n,x:x+n,1]=q(g-.12*np.clip(l-.6,0,.3)/.3*(1-m)+.1*SM); return lambda u:np.c_[(x+np.clip((u[:,0]*1024-x0)/s,.002,.998)*n)/AW,(y+np.clip(((1-u[:,1])*1024-y0)/s,.002,.998)*n)/AH]
M['bosh']=yuz_yoz(ASL_,0,2560,256)
_b=gaussian_filter(SM+SOQ,6)+np.abs(ys+.115)*20+(zs<.02)+(np.abs(xs)>.03); _i=np.unravel_index(np.argmin(np.where((TX<768)&(TY>256),_b,9)),SM.shape); BOYIN=[_i[1]/1024,1-_i[0]/1024]
def koz_yoz(x,y,n): # ko'z: oqi, jigarrang qorachiq, atrofida qora halqa
    b,a=np.mgrid[0:n,0:n]/(n-1.)*2-1; r_=np.hypot(a,b); t=np.arctan2(b,a); g=np.random.default_rng(3); ip=sum(np.sin(t*k+g.uniform(0,6))*.5 for k in(13,21,34))/2; c=np.array([.60,.545,.51])*(1-.35*cl_(r_*1.1-.25))[...,None]*(1-.55*cl_(-b*2.6-.25))[...,None]; ir=np.array([.20,.105,.045])*(1+ip*.35+.6*cl_(b*2))[...,None]; c=np.where((r_<.35)[...,None],ir,c); c=np.where((np.abs(r_-.34)<.03)[...,None],c*.3,c); c=np.where((r_<.14)[...,None],.008,c); c=np.where((np.hypot(a+.10,b+.12)<.045)[...,None],.95,c)
    katak(x,y,n,rang=xira(c,.6),orm=(0,.12,0),nor=np.ones((n,n,3))*[.5,.5,1]); return lambda d:np.c_[(x+(d[:,0]*.5+.5)*n)/AW,(y+(.5-d[:,1]*.5)*n)/AH]
cl_=lambda x:np.clip(x,0,1); M['koz']=koz_yoz(272,2576,96)
def bolalik(v): # kattaning yuzi -> bola yuzi: iyagi kalta, burni past, ko'zi va yuzi to'la
    v=v.copy(); x,y,z=v.T; k=ss_(-.115,-.075,y); y2=np.where(y<.034,.034+(y-.034)*(.86*k+(1-k)*.90),y); v[:,1]=y2; b=ss_(.082,.10,z)*ss_(-.040,-.028,y)*ss_(.03,.012,y); v[:,2]-=b*(z-.082)*.30; v[:,0]*=1+.07*np.exp(-((y+.03)/.03)**2)*ss_(0,.05,z)-.16*b; v[:,2]-=.004*np.exp(-((y+.09)/.02)**2)*(z>.05)
    for s in(1,-1): c=np.array([s*.030,.034,.06]); w=np.exp(-(((v-c)*[1,1,.6])**2).sum(1)/.018**2)[:,None]; v+=(v-c)*w*[.10,.16,0]
    return v
def qovoq(v,tus): # qovoqlar qisiladi (tus: yuqorisi necha gradus tushadi) -> v va shader uchun W: ko'z markazi, pirpirash vazni (ko'z soqqasida 2)
    v=v.copy(); W=np.zeros((len(v),4))
    for k in QB[1:]:
        w=v[k]; o=np.linalg.lstsq(np.c_[2*w,np.ones(len(w))],(w**2).sum(1),rcond=None)[0][:3]; mk=[(o[1]*1.04+1.73)*.95-1.6435,(o[2]*1.04+.005)*.95-.005,abs(o[0])*1.04*.95]
        d=v-o; f=np.degrees(np.arctan2(d[:,1],d[:,2])); y=QB[0]&(np.linalg.norm(d,axis=1)<.034)&(d[:,2]>0); en=np.clip(1-(d[:,0]/.0165)**2,0,1); a=y*en*np.clip(f/14,0,1)*np.clip((82-f)/52,0,1); b=y*en*np.clip(-f/14,0,1)*np.clip((70+f)/46,0,1)
        t=np.radians(-a*tus+b*4); c,s=np.cos(t),np.sin(t); v[:,1:]=np.where((a+b>0)[:,None],np.c_[d[:,1]*c+d[:,2]*s,d[:,2]*c-d[:,1]*s]+o[1:],v[:,1:]); W[a>.004,3]=a[a>.004]; W[k,3]=2; W[(a>.004)|k,:3]=np.array(mk)*10
    return v,W
def ss_(a,b,x): t=np.clip((x-a)/(b-a),0,1); return t*t*(3-2*t)
def bosh_yasa(shakl,surat,x,y,soq=0.,bola=False,g=.52,tus=11): # -> v,N,UV,F,W: yuzi o'z suratidan, qolgani umumiy terida
    v=sum(w*HB[k][0] for k,w in shakl.items()); v,W=qovoq(bolalik(v) if bola else v,tus); x0,y0,s=KES; e=np.minimum.reduce([TX-x0,TY-y0,x0+s-TX,y0+s-TY]); m=np.clip(e/34.,0,1); m=(m*m*(3-2*m))[...,None]; c=yuz_surat(surat); c=ASL_*(1-m)+c*m
    M_=yuz_yoz(c,x,y,256,KES,soq*m[...,0],g); mm=trimesh.Trimesh(v,FB,process=False); u,j=np.unique(np.round(v/1e-5).astype(int),axis=0,return_inverse=True); j=j.ravel(); N=np.zeros((len(u),3)); fn=np.cross(v[FB[:,1]]-v[FB[:,0]],v[FB[:,2]]-v[FB[:,0]])
    for q in range(3): np.add.at(N,j[FB[:,q]],fn)
    N=N[j]; N/=np.linalg.norm(N,axis=1,keepdims=True).clip(1e-12); P=[]; ich=(XU>x0+3)&(XU<x0+s-3)&(YU>y0+3)&(YU<y0+s-3); Ft=FB[QB[0][FB].all(1)]; t=ich[Ft].all(1)
    for F,m_ in((Ft[t],M_),(Ft[~t],M['bosh'])): k,i=np.unique(F,return_inverse=True); P.append([v[k],N[k],m_(UVB[k]),i.reshape(-1,3),W[k]])
    for k_ in QB[1:]:
        F=FB[k_[FB].all(1)]; k,i=np.unique(F,return_inverse=True); w=v[k]; W_=W[k]; A_=np.c_[2*w,np.ones(len(w))]; o=np.linalg.lstsq(A_,(w**2).sum(1),rcond=None)[0][:3]; d=w-o; d/=np.linalg.norm(d,axis=1,keepdims=True); i=i.reshape(-1,3); i=i[(d[i][:,:,2]>.25).all(1)]; r_=np.arccos(np.clip(d[:,2],-1,1))/(np.pi/2); xy=d[:,:2]/np.linalg.norm(d[:,:2],axis=1,keepdims=True).clip(1e-9); P.append([w,d,M['koz'](xy*r_[:,None]),i,W_])
    o=0; Fs=[]
    for p in P: Fs.append(p[3]+o); o+=len(p[0])
    ogz=v[np.argmin(np.hypot(XU-505,YU-512)+1e9*~QB[0])]; f_=QB[0]&(np.abs(v[:,0])<.012)&(v[:,2]>.05); iy=(ogz[1],v[f_&(v[:,1]<ogz[1]-.02)&(N[:,1]<-.6)][:,1].max(),ogz[2]); print('bosh',shakl,'og`iz, iyak',np.round(iy,3)); return [*(np.vstack([p[i] for p in P]) for i in(0,1,2)),np.vstack(Fs),np.vstack([p[4] for p in P])],iy
ERKAK={'yuz':bosh_yasa({'yuz':.8,'yuz_a':.2},{'yuz':.85,'yuz_d':.15},0,2048,.5),'yuz2':bosh_yasa({'yuz':.45,'yuz_d':.55},{'yuz':.35,'yuz_d':.65},256,2048,.5),'yuz3':bosh_yasa({'yuz_q':.7,'yuz':.3},{'yuz_q':.8,'yuz':.2},0,2304,.4,g=.58,tus=15),'yuz4':bosh_yasa({'yuz_e':.75,'yuz':.25},{'yuz_e':.6,'yuz':.4},256,2304,.5,tus=8)}
AYOL={'yuz':bosh_yasa({'yuz_a':1},{'yuz_a':1},512,2048),'yuz2':bosh_yasa({'yuz_b':1},{'yuz_b':1},768,2048),'yuz3':bosh_yasa({'yuz_d':.8,'yuz_a':.2},{'yuz_d':1},512,2304),'yuz4':bosh_yasa({'yuz_a':.55,'yuz_q':.45},{'yuz_a':.5,'yuz_q':.5},768,2304,g=.58)}
BOLA=bosh_yasa({'yuz_a':.4,'yuz_b':.6},{'yuz_a':.6,'yuz_b':.4},384,2560,bola=True,tus=5)
M['yuz3']=lambda uv:M['bosh'](np.tile(BOYIN,(len(uv),1))) # bo'yin
# gilam: tuya ustidagi eron gilamidan, qizil dalasi jamoa tusiga moyil
g=np.asarray(ty[0][4].baseColorTexture.convert('RGB'),float)/255; g=g[int(.055*1024):int(.485*1024),int(.70*1024):int(.952*1024)]; g=np.asarray(Image.fromarray((g*255).astype('uint8')).resize((512,512),Image.LANCZOS),float)/255
M['gilam']=katak(1536,2048,512,rang=g,orm=(0,.92,0),nor=bal(np.random.default_rng(8).random((512,512))*.5,2.)); O[2048:2560,1536:2048,0]=np.where((g[...,0]>.3)&(g[...,1]<g[...,0]*.55),.75,0)
# zirh taxtachalari: qator-qator po'lat plastinka, orasida charm ip, chetida jamoa rangli jiyak
R_=26; Q_=22; qi=np.floor(yy*R_); u=(xx*Q_*1.0+(qi%2)*.5)%1; v_=(yy*R_)%1; pl=(np.abs(u-.5)<.44)&(v_<.9); bo=np.clip(1-np.maximum(np.abs(u-.5)*2,np.abs(v_-.45)*1.8)**4,0,1); ip=(np.abs(v_-.5)<.09)&(np.abs(np.abs(u-.5)-.2)<.07)
c=np.where(pl[...,None],np.array([.36,.35,.33])*(.7+.5*bo[...,None]),[.1,.05,.03]); c=np.where(ip[...,None],[.25,.05,.035],c)+sh[...,None]*.5; jy=(yy>.955)|(yy<.03); c=np.where(jy[...,None],[.45,.42,.38],c)
M['zirh']=katak(2048,2048,512,rang=np.clip(c,0,1),orm=(0,.42,.8),nor=bal(bo*pl*2.2+sh,2.)); O[2048:2560,2048:2560,2]=np.where(pl&~ip&~jy,.8,0); O[2048:2560,2048:2560,1]=np.where(pl&~jy,.42,.85); O[2048:2560,2048:2560,0]=jy
# chopon matosi: oqish to'qima, yo'l-yo'l (tusini shader beradi)
to=np.sin(xx*511*np.pi/2+.8)*np.sin(yy*511*np.pi/2+.8); q_=(xx*18)%1; yl=(q_<.20)|((q_>.34)&(q_<.40))|((q_>.80)&(q_<.86)); gj=gaussian_filter(np.random.default_rng(9).standard_normal((512,512)),(13,11),mode='wrap'); gj/=gj.std(); g2_=gaussian_filter(np.random.default_rng(10).standard_normal((512,512)),(5,3),mode='wrap'); g2_/=g2_.std()
c=(np.where(yl,.50,.84)+to*.05+gj*.02+g2_*.012)[...,None]*np.ones(3); M['mato']=katak(2560,2048,512,rang=np.clip(c,.05,1),orm=(0,.93,0),nor=bal(to*.30+gj*.7+g2_*.16,1.8)); O[2048:2560,2560:3072,0]=0
# kigiz: egar tagidagi jamoa rangli mato, zar hoshiyali
z=(yy<.05)|(yy>.95)|(xx<.045)|(xx>.955)|(np.abs(np.abs(yy-.5)-.41)<.008)|(np.abs(np.abs(xx-.5)-.41)<.008); c=np.where(z[...,None],[.6,.43,.17],[.42,.4,.38])+sh[...,None]*.6; M['kigiz']=katak(2048,2560,512,rang=np.clip(c,0,1),orm=(0,.93,0),nor=bal(z*.6+sh*2,2.)); O[2560:3072,2048:2560,0]=np.where(z,0,1)
# ---------- ot ----------
cl=lambda x:np.clip(x,0,1)
def ss(a,b,x): t=cl((x-a)/(b-a)); return t*t*(3-2*t)
def tola(P,r,n=5): # qil tutami
    P=np.array(P,float); V=[];N=[];F=[]
    for i,p in enumerate(P):
        for k in range(n): a=2*np.pi*k/n; q=np.array([np.cos(a),0,np.sin(a)]); V.append(p+q*r[i]); N.append(q)
    for i in range(len(P)-1):
        for k in range(n): a,b=i*n+k,i*n+(k+1)%n; F+=[(a,b,a+n),(b,b+n,a+n)]
    return np.array(V),np.array(N),np.array(F)
XK,ZK,ZS,YL=1.06,.93*1.1091,.17,-.83803 # manba otidan o'yin otiga: eni, bo'yi, suriish
otj=lambda v:np.c_[v[:,0]*XK,(v[:,1]-YL)*1.1091,v[:,2]*ZK+ZS]
tn=next(p for p in ot if p[4].name=='BASE_BODY' and len(p[0])>5000); M['ot']=katak(0,0,1024,tn[4])
q=tola_shovqin(1024,5,9); n_=Nm[0:1024,0:1024]*2-1; gy,gx=np.gradient(q*.07); n_[...,0]-=gx; n_[...,1]+=gy; Nm[0:1024,0:1024]=n_/np.linalg.norm(n_,axis=2,keepdims=True)*.5+.5 # yung
A[0:1024,0:1024]=np.clip(A[0:1024,0:1024]*(1+q*.035)[...,None],0,1); O[0:1024,0:1024]=(0,.72,0)
OV=otj(tn[0]); OF=tn[3]; OM=trimesh.Trimesh(OV,OF,process=False); ON=tn[1]/[XK,1.1091,ZK]; ON/=np.linalg.norm(ON,axis=1,keepdims=True); OUV=M['ot'](tn[2])
OY=trimesh.Trimesh(OV,OF,process=True); OY.merge_vertices(merge_tex=True,merge_norm=True)
def bogim(v,oyoq=True): # ot tanasi ustidagi nuqta qaysi bo'g'imga tegishli
    x,y,z=v.T; part=np.zeros(len(v)); w=np.zeros((len(v),4))
    if oyoq:
        old=(z<.10)&(z>-.62)&(y<1.12); orq=(z>.42)&(y<1.36); chap=x<0
        a=np.c_[(1-ss(.72,1.06,y))*(1-ss(-.08,.08,z)),1-ss(.42,.54,y),1-ss(.12,.20,y),0*y]
        b=np.c_[(1-ss(.92,1.32,y))*ss(.44,.72,z),(1-ss(.70,.92,y))*ss(.52,.74,z),1-ss(.50,.64,y),1-ss(.12,.21,y)]
        part[old]=np.where(chap,FL,FR)[old]; w[old]=a[old]; part[orq]=np.where(chap,BL,BR)[orq]; w[orq]=b[orq]
    t=-(z+.36)*.62+(y-1.18)*.78; bo=(z<-.28)&(y>.98)&(part==0)|(z<-.75)&(y>1.0); part[bo]=NECK; w[bo]=0; w[bo,0]=ss(.0,.5,t)[bo]; return part,w
def top(k,p): return p+16+(32*TOP[k] if k else 0) # +16: otga tegishli, egasiz qolganda ham ko'rinadi
def qatlam(tek,qalin,uvf,k,oyoq=False): # ot tanasidan tekisliklar bilan kesib olingan, ustiga ko'tarilgan qoplama
    m=OY.copy()
    for o_,n_ in tek: m=m.slice_plane(o_,n_)
    m=trimesh.Trimesh(m.vertices,m.faces,process=True); _,_,i=trimesh.proximity.closest_point(OY,m.vertices) if 0 else (0,0,0); N=np.asarray(m.vertex_normals); N=silliq(m,N); v=np.asarray(m.vertices)+N*qalin; p,w=bogim(v,oyoq); return [v,N,uvf(np.asarray(m.vertices)),np.asarray(m.faces),top(k,p),w]
def silliq(m,N,n=3):
    e=m.edges_unique
    for _ in range(n): S_=N.copy(); np.add.at(S_,e[:,0],N[e[:,1]]); np.add.at(S_,e[:,1],N[e[:,0]]); N=S_/np.linalg.norm(S_,axis=1,keepdims=True).clip(1e-9)
    return N
def kamar(o_,n_,eni,uvk='charm',qalin=.007,shart=None,k=None): # tananing kesimi bo'ylab yotgan tasma
    o_,n_=np.array(o_,float),np.array(n_,float); n_/=np.linalg.norm(n_); r=[]
    for P in OY.section(n_,o_).discrete:
        L=np.linalg.norm(np.diff(P,axis=0),axis=1).sum()
        if L<.12: continue
        t=np.r_[0,np.cumsum(np.linalg.norm(np.diff(P,axis=0),axis=1))]; m=max(8,int(L/.045)); P=np.c_[[np.interp(np.linspace(0,L,m),t,P[:,q]) for q in range(3)]].T; ok=np.ones(m,bool) if shart is None else shart(P)
        T_=np.gradient(P,axis=0); T_/=np.linalg.norm(T_,axis=1,keepdims=True).clip(1e-9); Nn=np.cross(T_,n_); Nn*=np.sign((Nn*(P-P.mean(0))).sum()) or 1
        V=np.vstack([P+Nn*qalin*.2+n_*eni*.6,P+Nn*qalin*1.6+n_*eni*.42,P+Nn*qalin*1.6-n_*eni*.42,P+Nn*qalin*.2-n_*eni*.6]); N=np.vstack([Nn+n_,Nn+n_*.3,Nn-n_*.3,Nn-n_]); N/=np.linalg.norm(N,axis=1,keepdims=True); F=[]
        for i in range(m-1):
            if ok[i] and ok[i+1]:
                for q in range(3): a,b=q*m+i,(q+1)*m+i; F+=[(a,b,a+1),(a+1,b,b+1)]
        if F: p,w=bogim(V,False); r.append([V,N,M[uvk](np.c_[np.tile(np.linspace(0,L*4,m),4),np.repeat([.05,.35,.65,.95],m)]),np.array(F),top(k,p),w])
    return r
def soch_lenta(P,eni,yon,uv0): # bir tutam soch: qirrasi pastga ingichkalashgan lenta, o'rtasi bo'rtgan
    P=np.array(P,float); n=len(P); t=np.linspace(0,1,n); e=eni*np.where(t<.75,1,1-(t-.75)*3.4)[:,None]; T_=np.gradient(P,axis=0); yon=np.array(yon,float); B=np.cross(T_,yon); B/=np.linalg.norm(B,axis=1,keepdims=True).clip(1e-9)
    V=np.vstack([P-yon*e,P+B*e*.35,P+yon*e]); N=np.vstack([B*.8-yon*.6,B,B*.8+yon*.6]); U=np.c_[np.repeat([uv0,uv0+.05,uv0+.1],n),np.tile(1-t*.95,3)]; F=[]
    for i in range(n-1):
        for q in(0,1): a,b=q*n+i,(q+1)*n+i; F+=[(a,b,a+1),(a+1,b,b+1)]
    return V,N/np.linalg.norm(N,axis=1,keepdims=True),M['soch'](U),np.array(F),t
def yol_dum(k): # k: zichlik
    rr=np.random.default_rng(12); r=[]; e=OY.vertices[(np.abs(OY.vertices[:,0])<.02)&(OY.vertices[:,2]<-.30)&(OY.vertices[:,2]>-1.02)]; zz=np.linspace(-.99,-.34,24); yq=np.array([e[np.abs(e[:,2]-z)<.05][:,1].max() for z in zz])
    n=int(46*k)
    for i in range(n): # yol: bo'yin qirrasidan bir tomonga tushadi
        f=(i+rr.random()*.6)/n; z=-.80+.46*f; y=np.interp(z,zz,yq); L=(.20+.13*np.sin(min(1,f*1.25)*np.pi))*rr.uniform(.8,1.15); s=1 if rr.random()<.93 else -1; P=[(0,y+.012,z)]
        for q in range(1,6):
            t=q/5; w=np.array([[s*(.02+.10*min(1,t*2)),y+.025*(1-t)-L*t**1.25,z+.05*t+rr.normal()*.004]]); c,_,fi=OY.nearest.on_surface(w); nr=OY.face_normals[fi[0]]; P.append(c[0]+nr*(.018+.012*rr.random()) if np.linalg.norm(c[0]-w[0])<.12 else w[0])
        V,N,U,F,t=soch_lenta(P,(.030 if k>=.99 else .030/k**.8),[0,0,1],rr.random()*.88); N=N*np.sign((N*[s,.3,0]).sum(1,keepdims=True)+1e-6); p=np.full(len(V),float(NECK+16)); w=np.zeros((len(V),4)); w[:,0]=ss(0,.5,-(V[:,2]+.36)*.62+(V[:,1].clip(np.interp(V[:,2],zz,yq)-.12)-1.18)*.78); r.append([V,N,U,F,p,w])
    for i in range(int(7*k)+1): # peshona kokili
        x=rr.uniform(-.03,.03); P=[np.array([x*(1+q*.25),np.interp(z,zz,yq)+.02,z]) for q,z in enumerate(np.linspace(-.80,-.965,5)-.012*rr.random())]
        for q in range(5): c,_,fi=OY.nearest.on_surface(P[q][None]); P[q]=c[0]+OY.face_normals[fi[0]]*.014
        V,N,U,F,t=soch_lenta(P,.020/k**.5,[1,0,0],rr.random()*.88); N=N*np.sign((N*[0,.3,-1]).sum(1,keepdims=True)+1e-6); w=np.zeros((len(V),4)); w[:,0]=1; r.append([V,N,U,F,np.full(len(V),float(NECK+16)),w])
    zd=OY.vertices[(np.abs(OY.vertices[:,0])<.03)&(OY.vertices[:,1]>1.22)][:,2].max(); n=int(30*k)+3
    for i in range(n): # dum
        a=i*2.399; q=np.sqrt((i+.5)/n); x,z=.05*q*np.cos(a),.045*q*np.sin(a); L=rr.uniform(.82,1.02)*(1-.15*q); P=[(x*.3,1.36,zd-.03),(x*.7,1.36+z*.3,zd+.05+z*.4),(x*1.2,1.24,zd+.105+z),(x*1.7,1.36-L*.42,zd+.115+z*1.5),(x*1.8,1.36-L*.74,zd+.10+z*1.6),(x*1.2,1.36-L,zd+.085+z*1.2)]
        V,N,U,F,t=soch_lenta(P,.026/k**.6,[np.sin(a),0,-np.cos(a)] if q>.35 else [1,0,0],rr.random()*.88); N=N*.4+np.c_[V[:,0]*9,0*V[:,0],(V[:,2]-zd-.08)*9]; N/=np.linalg.norm(N,axis=1,keepdims=True).clip(1e-9); w=np.zeros((len(V),4)); w[:,0]=np.clip((1.37-V[:,1])/.5,0,1); r.append([V,N,U,F,np.full(len(V),float(TAIL+16)),w])
    return yigish(r)
def ot_bolak(): # nom -> bo'lak; har biri alohida soddalashtiriladi
    r={}; p,w=bogim(OV); r['ot']=[OV,ON,OUV,OF,p+16,w]
    e=[p_ for p_ in jb if p_[4].name=='08___Default']; V=np.vstack([np.c_[-v[:,0],v[:,1]+1.01,-v[:,2]] for v,*_ in e]); dy=OY.vertices[(np.abs(OY.vertices[:,0])<.04)&(np.abs(OY.vertices[:,2]-.24)<.08)][:,1].max()+.045-V[(np.abs(V[:,0])<.05)&(np.abs(V[:,2]-.24)<.1)][:,1].min()
    r['egar']=yigish([[np.c_[-v[:,0]*1.02,v[:,1]+1.01+dy,-v[:,2]],N*[-1,1,-1],M['egar'](uv),F,np.full(len(v),16.),np.zeros((len(v),4))] for v,N,uv,F,_ in e]); print('egar dy',dy)
    yon=lambda z0,z1,y0,L:(lambda v:np.c_[(v[:,2]-z0)/(z1-z0),.5+np.sign(v[:,0]+1e-9)*np.clip((1.47-v[:,1])*.92+np.abs(v[:,0])*.28,0,L)/L*.5])
    q=yon(-.12,.66,1.0,.52); r['kigiz']=qatlam([((0,0,-.12),(0,0,1)),((0,0,.66),(0,0,-1)),((0,.98,0),(0,1,0))],.022,lambda v:M['kigiz'](q(v)),'kigiz')
    q2=yon(-.06,.60,1.06,.46); r['gilam']=qatlam([((0,0,-.06),(0,0,1)),((0,0,.60),(0,0,-1)),((0,1.05,0),(0,1,0))],.030,lambda v:M['gilam'](q2(v)),'gilam')
    z=lambda v:M['zirh'](np.c_[(v[:,2]+1.0)/2.2,np.clip((v[:,1]-.62)/1.2,0,1)])
    r['zirh']=yigish([qatlam([((0,0,-.10),(0,0,-1)),((0,.80,0),(0,1,0)),((0,1.42,-.86),(0,-.25,1))],.03,z,'zirh',True),qatlam([((0,0,.62),(0,0,1)),((0,.80,0),(0,1,0))],.03,z,'zirh',True)])
    r['niqob']=qatlam([((0,1.62,-1.12),(0,.62,-.78)),((0,1.90,0),(0,-1,0)),((0,1.50,-1.2),(0,.9,.42))],.012,lambda v:M['temir'](np.c_[v[:,0]*4+.5,v[:,1]*3%1]),'niqob')
    t=[]; t+=kamar((0,1.2,.16),(0,0,1),.06); t+=kamar((0,1.10,-.45),(0,.94,-.34),.035,shart=lambda P:P[:,2]<-.02); t+=kamar((0,1.24,.7),(0,.985,-.17),.03,shart=lambda P:P[:,2]>.6)
    t+=kamar((0,1.56,-.95),(0,.84,.54),.024,shart=lambda P:P[:,2]<-.72); t+=kamar((0,1.42,-.98),(0,-.54,.84),.022,shart=lambda P:P[:,1]>1.41); t+=kamar((0,1.80,-.84),(0,.84,.54),.02,shart=lambda P:P[:,2]<-.70)
    for s_ in(-1,1): # jilov: og'izdan chap qo'lgacha
        A0,B0=np.array([s_*.066,1.43,-.985]),np.array([-.18,1.66,-.10]); mk=(A0+B0)/2+[s_*.13+.02,-.10,0]; P=[(1-u)**2*A0+2*u*(1-u)*mk+u*u*B0 for u in np.linspace(0,1,9)]; V,N,F=tola(P,[.007]*9,4); w=np.zeros((len(V),4)); w[:,0]=np.repeat((1-np.linspace(0,1,9))**1.2,4); t.append([V,N,M['charm'](np.tile([.5,.5],(len(V),1))),F,np.full(len(V),float(NECK+16)),w])
    r['jabduq']=yigish(t)
    x=[]
    for s_ in(-1,1):
        m=trimesh.creation.icosphere(3); v=m.vertices*1.0; v=np.sign(v)*np.abs(v)**.55*[.10,.20,.24]; v+=[s_*.36,1.14,.80]; v[:,0]+=s_*(1.14-v[:,1])*.12; x.append([v,np.asarray(m.vertex_normals),M['gilam'](np.c_[(v[:,2]-.56)/.48,(v[:,1]-.94)/.4]),np.asarray(m.faces),np.full(len(v),float(top('xurjun',0))),np.zeros((len(v),4))])
    r['xurjun']=yigish(x); return r
# ---------- jangchi: skeletga bog'lab, egarga o'tqazish ----------
def oz(a,b):
    a=np.array(a,float);b=np.array(b,float);a/=np.linalg.norm(a);b/=np.linalg.norm(b); c=np.cross(a,b); s=np.linalg.norm(c)
    return Rot.from_rotvec(c/max(s,1e-9)*np.arctan2(s,a@b)).as_matrix()
def J(s): return {k:np.array([s*a,b,c]) for k,(a,b,c) in dict(son=(.1,.93,.02),tiz=(.135,.52,.02),top=(.16,.1,.05),yel=(.2,1.5,.03),tir=(.33,1.2,.03),bil=(.42,.97,-.02),pan=(.44,.86,-.05)).items()}
def kaps(p,a,b): d=b-a; t=cl(((p-a)@d)/(d@d)); return np.linalg.norm(p-a-t[:,None]*d,axis=1)
def otqaz(P,piyoda,J=J):
    V=[];suyak=[('tana',None,None,np.eye(3),np.zeros(3))]
    def zanjir(s):
        j=J(s); r=[]
        yo=np.eye(3) if piyoda else oz(j['tiz']-j['son'],[s*.40,-.52,-.72]); bo=np.eye(3) if piyoda else oz(j['top']-j['tiz'],[s*.10,-.97,.10]); k=j['son']+yo@(j['tiz']-j['son'])
        r+=[('son',s,(j['son'],j['tiz'],.1),yo,j['son']-yo@j['son']),('boldir',s,(j['tiz'],j['top']+[0,-.05,0],.075),bo,k-bo@j['tiz'])]
        o=np.array([.34,-.86,-.2]) if s>0 else np.array([-.24,-.86,-.36]); i=np.array([-.02,.12,-1.]) if s>0 else np.array([.42,-.12,-.86])
        u=oz(j['tir']-j['yel'],o); f=oz(j['bil']-j['tir'],i); e=j['yel']+u@(j['tir']-j['yel'])
        return r+[('yelka',s,(j['yel'],j['tir'],.075),u,j['yel']-u@j['yel']),('bilak',s,(j['tir'],j['pan'],.06),f,e-f@j['tir'])]
    Z=zanjir(1)+zanjir(-1); out=[]
    for v,N,uv,F,*_ in P:
        D=[np.minimum(kaps(v,np.array([0,1.0,.03]),np.array([0,1.45,.03]))-.17,kaps(v,np.array([0,1.6,0]),np.array([0,1.9,0]))-.12)]
        for n,s,(a,b,rr),_,_ in Z:
            d=kaps(v,a,b)-rr; d=np.where(v[:,0]*s<-.02,9,d)
            if n in('son','boldir'): d=np.where(v[:,1]>1.0,9,d)
            else: d=np.where((v[:,1]>1.62)|(np.abs(v[:,0])<.1),9,d)
            D.append(d)
        D=np.array(D); W=np.exp(-(D-D.min(0))/.022); W/=W.sum(0); nv=W[0][:,None]*v; nn=W[0][:,None]*N
        for w,(n,s,_,Rm,t) in zip(W[1:],Z): nv=nv+w[:,None]*(v@Rm.T+t); nn=nn+w[:,None]*(N@Rm.T)
        nn/=np.linalg.norm(nn,axis=1,keepdims=True).clip(1e-9)
        part=np.zeros(len(v)); w=np.zeros((len(v),4))
        for s,q,i in((1,RARM,3),(-1,LARM,7)): a=W[i]+W[i+1]; k=a>.03; part[k]=q; w[k,0]=a[k]; w[k,1]=W[i+1][k]
        for s,q,i in ((1,FR,1),(-1,FL,5)) if piyoda else (): a=W[i]+W[i+1]; k=(a>.03)&(part==0); part[k]=q; w[k,0]=a[k]; w[k,1]=W[i+1][k]
        out.append([nv,nn,uv,F,part,w])
    H=np.vstack([v for v,*_ in P]); kaft=lambda s:(lambda h:(h.min(0)+h.max(0))/2 if len(h) else J(s)['pan'])(H[(H[:,0]*s>.36)&(H[:,1]<.93)&(H[:,1]>.7)]) # qo'lqopning o'rtasi
    pan={s:next(Rm@kaft(s)+t for n,q,_,Rm,t in Z if n=='bilak' and q==s) for s in(1,-1)}; print('kaft',pan)
    return out,pan
def disk(n=20):
    V=[[0,0,0]];F=[]
    for k,(q,h) in enumerate([(.35,.012),(.7,.05),(1,.11)]):
        for j in range(n): a=2*np.pi*j/n; V.append([h,np.sin(a)*q*.3,np.cos(a)*q*.3])
        for j in range(n): a,b=1+k*n+j,1+k*n+(j+1)%n; F+=[(0,a,b)] if k==0 else [(a-n,a,b),(a-n,b,b-n)]
    V=np.array(V); N=V*[0,1.6,1.6]+[-1,0,0]; N/=np.linalg.norm(N,axis=1,keepdims=True); return V,N,np.c_[V[:,2]/.6+.5,V[:,1]/.6+.5],np.array(F)
def plash(nx=16,ny=18):
    V=[];U=[];F=[]
    for i in range(ny+1):
        t=i/ny
        for j in range(nx+1): s=j/nx*2-1; V.append([s*(.23+.3*t**.8),1.53-1.0*t,.16+.36*t**1.2-.16*s*s*(1-t*.2)+.035*np.sin(s*8+1)*t]); U.append([j/nx,1-t])
    for i in range(ny):
        for j in range(nx): a=i*(nx+1)+j; F+=[(a,a+1,a+nx+1),(a+1,a+nx+2,a+nx+1)]
    m=trimesh.Trimesh(V,F,process=False); N=m.vertex_normals; N=N if N[:,2].mean()>0 else -N; return np.array(V),np.array(N),np.array(U),np.array(F)
def quvur(a,b,r,uv,n=8):
    a,b=np.array(a,float),np.array(b,float); m=trimesh.creation.capsule(np.linalg.norm(b-a),r,count=[n,n]); Q=oz([0,0,1],b-a); return (m.vertices-[0,0,m.vertices[:,2].min()+r])@Q.T+a,m.vertex_normals@Q.T,np.tile(uv,(len(m.vertices),1)),np.asarray(m.faces)
EGAR=np.array([0,1.60-.93*.95,.22])
BOY=lambda p:(np.asarray(p)*[-1,1,-1]*1.04+[0,1.73,-.005]) # bosh fazosi -> tana fazosi
def J2(s): return {k:np.array(v,float) for k,v in (dict(son=(.1,.93,.02),tiz=(.135,.52,.02),top=(.16,.1,.05),yel=(.2,1.5,.02),tir=(.285,1.2,.10),bil=(.31,.99,.23),pan=(.31,.91,.30)) if s>0 else dict(son=(-.1,.93,.02),tiz=(-.135,.52,.02),top=(-.16,.1,.05),yel=(-.2,1.5,.0),tir=(-.29,1.2,-.05),bil=(-.30,.96,-.06),pan=(-.29,.87,-.07))).items()}
def odam2(): # ikkinchi tana: qomatini J2 skeletga moslab
    r=[]
    for v,N,uv,F,m in o2:
        v=(v-[3.0,0,0])*.0104+[0,-.02,0]; v[:,2]-=ss(-.03,.07,v[:,0])*np.clip(1.02-v[:,1],0,1)*.40; r.append([v,N,uv,F,m.name]) # oldinga tashlangan oyoq joyiga qaytariladi
    return r
def boklarga(F,n):
    import scipy.sparse as sp; from scipy.sparse.csgraph import connected_components as cc
    return cc(sp.coo_matrix((np.ones(len(F)*2),(np.r_[F[:,0],F[:,1]],np.r_[F[:,1],F[:,2]])),(n,n)),False)
def kes(v,N,uv,F,ok): F=F[ok[F].all(1)]; k,i=np.unique(F,return_inverse=True); return [v[k],N[k],uv[k],i.reshape(-1,3)]
def aylanma(P,n=24): # (radius, balandlik) chizig'ini aylantirish
    P=np.array(P,float); m=len(P); a=np.linspace(0,2*np.pi,n+1); V=np.array([[r*np.cos(q),y,r*1.16*np.sin(q)] for r,y in P for q in a]); U=np.array([[q/2/np.pi,i/(m-1)] for i in range(m) for q in a]); F=[]
    for i in range(m-1):
        for j in range(n): q=i*(n+1)+j; F+=[(q,q+1,q+n+1),(q+1,q+n+2,q+n+1)]
    t=trimesh.Trimesh(V,F,process=False); N=np.asarray(t.vertex_normals).copy(); N[:: n+1]=N[n::n+1]=(N[::n+1]+N[n::n+1]); N/=np.linalg.norm(N,axis=1,keepdims=True).clip(1e-9); N*=np.sign((N*(V-[0,P[:,1].mean()-.03,0])).sum(1,keepdims=True)); return V,N,U,np.array(F)
def libos(P,burma,seed,n=112,qad=.03,old=0.): # P: (y, yarim en, yarim qalinlik); burmalar etakka qarab chuqurlashadi, belda yig'iladi
    P=np.array(P,float); y=np.arange(P[0,0],P[-1,0],-qad); R1=np.interp(-y,-P[:,0],P[:,1]); R2=np.interp(-y,-P[:,0],P[:,2]); bel=burma[0]; g=np.random.default_rng(seed); a=np.linspace(0,2*np.pi,n+1); W=[(k,g.uniform(0,6.28),g.uniform(.6,1.1)/k**.35) for k in(5,7,9,11,14,17)]
    V=[];U=[]
    for yy_,rx,rz in zip(y,R1,R2):
        e=cl((bel-yy_)/max(.05,bel-P[-1,0])); t=cl((yy_-bel)/.4); h=sum(w*np.cos(k*a+f+np.sin(yy_*5+f)*.5*(1-e)) for k,f,w in W)/2.2; am=burma[1]*e**.7*(1-.15*e)+burma[2]*np.exp(-((yy_-bel)/.09)**2)+burma[3]*t*(1-t)*2
        q=1+am*h/((rx+rz)/2); c,s_=np.cos(a),np.sin(a); pw=1-.18*ss(1.30,1.46,np.array([yy_]))[0]; V+=[[rx*q[i]*np.sign(c[i])*abs(c[i])**pw,yy_,.02+rz*q[i]*s_[i]*(1.05 if s_[i]<0 else 1)] for i in range(n+1)]; U+=[[.02+.96*abs(((a[i]*3/np.pi)+.5)%2-1),.02+.96*abs((1.55-yy_)*1.6%2-1)] for i in range(n+1)]
    V=np.array(V); m=len(y); I=np.arange((m-1)*(n+1)).reshape(m-1,n+1)[:,:-1].ravel(); F=np.vstack([np.c_[I,I+1,I+n+1],np.c_[I+1,I+n+2,I+n+1]]); N=np.asarray(trimesh.Trimesh(V,F,process=False).vertex_normals).copy(); N[::n+1]=N[n::n+1]=N[::n+1]+N[n::n+1]; N/=np.linalg.norm(N,axis=1,keepdims=True).clip(1e-9); N*=np.sign((N*(V-[0,0,.02])*[1,0,1]).sum(1,keepdims=True)+1e-9); return V,N,np.array(U),F
def naycha(P,R,n=16,burma=0.,seed=0,uv=.5): # egri naycha: yeng, shalvar, etik. R: har nuqtada (en, qalinlik)
    P=np.array(P,float); R=np.array(R,float).reshape(len(P),-1); R=R if R.shape[1]>1 else np.c_[R,R]; g=np.random.default_rng(seed); a=np.linspace(0,2*np.pi,n+1); V=[];U=[]; T=np.gradient(P,axis=0); T/=np.linalg.norm(T,axis=1,keepdims=True); L=np.r_[0,np.cumsum(np.linalg.norm(np.diff(P,axis=0),axis=1))]; x=np.cross(T[0],[0,0,1.])
    for i,(p,t) in enumerate(zip(P,T)):
        x=x-t*(x@t); x/=np.linalg.norm(x); z=np.cross(x,t); f=1+burma*(np.sin(i*2.1+a*1.+g.uniform(0,.8))*.6+np.sin(a*3+i*1.3)*.4)
        V+=list(p+(np.cos(a)*R[i,0]*f)[:,None]*x+(np.sin(a)*R[i,1]*f)[:,None]*z); U+=[[.02+.9*(k/n),(L[i]*uv)%.96+.02] for k in range(n+1)]
    V=np.array(V); m=len(P); I=np.arange((m-1)*(n+1)).reshape(m-1,n+1)[:,:-1].ravel(); F=np.vstack([np.c_[I,I+1,I+n+1],np.c_[I+1,I+n+2,I+n+1]]); N=np.asarray(trimesh.Trimesh(V,F,process=False).vertex_normals).copy(); N[::n+1]=N[n::n+1]=N[::n+1]+N[n::n+1]; N/=np.linalg.norm(N,axis=1,keepdims=True).clip(1e-9); c=np.repeat(P,n+1,0); N*=np.sign((N*(V-c)).sum(1,keepdims=True)+1e-9); return V,N,np.array(U),F
def silliq_yol(P,k=5): # nuqtalar orasini egri chiziq bilan to'ldiradi
    from scipy.interpolate import CubicSpline; P=np.array(P,float); t=np.r_[0,np.cumsum(np.linalg.norm(np.diff(P[:,:3],axis=0),axis=1))]; return CubicSpline(t,P)(np.linspace(0,t[-1],(len(P)-1)*k+1))
def oddiy_odam(ayol): # tinch aholi: to'n yoki ko'ylak, shalvar, etik, ro'mol, bosh kiyimlar; bo'g'imlari askarnikidek (J2)
    P=odam_bolak('otliq',np.zeros(3)); r={}
    def q(k,v,N,uv,F,p=0,w=0,w2=0,nom=None): W=np.zeros((len(v),4)); W[:,0]=w; W[:,1]=w2; r.setdefault(nom or k,[]).append([v*.95,N,uv,F,np.full(len(v),0.)+p+32*TOP.get(k,0),W])
    kiy='koylak' if ayol else 'chopon'
    if ayol: V,N,U,F=libos([(1.57,.062,.062),(1.52,.10,.082),(1.475,.178,.100),(1.42,.202,.120),(1.30,.178,.138),(1.12,.166,.128),(.95,.205,.165),(.6,.262,.215),(.3,.305,.255),(.06,.335,.285)],(1.14,.030,.006,.006),3)
    else: V,N,U,F=libos(TON:=[(1.57,.068,.066),(1.525,.105,.084),(1.485,.165,.100),(1.42,.208,.124),(1.28,.205,.142),(1.10,.178,.138),(1.05,.180,.140),(.92,.215,.170),(.65,.245,.200),(.36,.268,.225)],(1.08,.024,.010,.008),5)
    q(kiy,V,N,M['mato'](U),F)
    for s_,A_ in((1,RARM),(-1,LARM)): # yenglar J2 suyaklari bo'ylab, tirsakda g'ijimlanadi
        j=J2(s_); br=lambda v:np.array(v)/np.linalg.norm(v); o_=br([.34,-.86,-.2]) if s_>0 else br([-.30,-.90,-.22]); i_=br([-.02,.12,-1.]) if s_>0 else br([-.04,.04,-1.]); tir=j['yel']+o_*np.linalg.norm(j['tir']-j['yel']); bil=tir+i_*np.linalg.norm(j['bil']-j['tir']); eb=tir+br([.42,-.12,-.86])*np.linalg.norm(j['bil']-j['tir'])
        if s_<0: d=[x.copy() for x in P['panja']]; d[0][d[4]%32==LARM]+=(bil-eb)*.95; P['panja']=d # chap qo'l yonboshda: jilov ushlamaydi
        y0=j['yel']+[-s_*.085,-.035,.0]; L=silliq_yol([[*y0,.058],[*(j['yel']+[s_*.004,-.070,0]),.070],[*(j['yel']*.45+tir*.55),.063],[*tir,.059],[*(tir*.45+bil*.55),.055],[*(bil+(bil-tir)*.16),.060]],6); V,N,U,F=naycha(L[:,:3],L[:,3]*(1.12 if ayol else 1.),18,.045,int(s_)+5,.8)
        u=np.repeat(np.linspace(0,1,len(L)),19); q(kiy,V,N,M['mato'](U),F,A_,ss(.05,.32,u),ss(.44,.70,u))
    r['panja']=[P['panja']]; V,N,U,F=naycha([[0,1.47,.035],[0,1.55,.022],[0,1.64,.012]],[(.082,.078),(.066,.064),(.060,.060)],16); q('panja',V,N,M['yuz3'](np.tile([.5,.62],(len(V),1))),F); V,N,U,F=naycha([[0,1.50,.03],[0,1.585,.018]],[(.090,.086),(.070,.069)],16); q('panja',V,N,M['salla'](U),F)
    if ayol: # etak ostidan ko'rinadigan kovush
        for s_,A_ in((1,FR),(-1,FL)):
            V,N,U,F=naycha([[s_*.11,.09,.08],[s_*.115,.07,.02],[s_*.125,.05,-.07],[s_*.13,.035,-.145],[s_*.13,.03,-.17]],[(.045,.05),(.05,.055),(.05,.045),(.035,.028),(.004,.006)],12); q('etik',V,N,M['charm'](U),F,A_,1,1)
        for V,N,U,F in romol(): q('romol',V,N*np.sign((N*(V-V.mean(0))).sum()),M['mato'](U),F)
    else:
        for s_,A_ in((1,FR),(-1,FL)):
            L=silliq_yol([[s_*.095,.95,.03,.105],[s_*.115,.74,.025,.10],[s_*.135,.52,.02,.088],[s_*.142,.40,.028,.085],[s_*.145,.33,.03,.07]],4); V,N,U,F=naycha(L[:,:3],L[:,3],16,.06,3,1.); u=1-ss(.45,.60,V[:,1]); q('shalvar',V,N,M['salla'](U*[1,1.]),F,A_,1-ss(.80,.95,V[:,1]),u)
            L=silliq_yol([[s_*.142,.44,.03,.094,.096],[s_*.150,.27,.035,.069,.073],[s_*.158,.13,.045,.050,.060],[s_*.162,.075,.012,.048,.062],[s_*.168,.052,-.07,.050,.046],[s_*.172,.045,-.145,.040,.036],[s_*.172,.055,-.195,.010,.012]],4); V,N,U,F=naycha(L[:,:3],L[:,3:],14,.02,4,1.); V[:,1]=np.maximum(V[:,1],.004); q('etik',V,N,M['charm'](U),F,A_,1,1)
        sirt=lambda x,y,k: .02-1.05*np.interp(-y,[-p[0] for p in TON],[p[2] for p in TON])*np.sqrt(np.clip(1-(x/np.interp(-y,[-p[0] for p in TON],[p[1] for p in TON]))**2,.02,1))-k # to'nning old sirti
        for s_,z_ in((-1,.004),(1,.009)): # to'n o'miz jiyagi
            K=silliq_yol([[s_*.066,1.565,.055],[s_*.080,1.54,-.03],[s_*.050,1.46,-.106-z_],[-s_*.0,1.33,-.150-z_],[-s_*.03,1.14,-.142-z_]],6); V=np.vstack([K+[0,0,0],K+[s_*.026,.010,0]]); V[:,2]=np.where(V[:,1]<1.47,sirt(V[:,0],V[:,1],.006+z_),V[:,2]); n_=len(K); I=np.arange(n_-1); F=np.vstack([np.c_[I,I+1,I+n_],np.c_[I+1,I+n_+1,I+n_]]); N=np.tile([0,.2,-1.],(len(V),1)); N/=np.linalg.norm(N,axis=1,keepdims=True); q('chopon',V,N,M['mato'](np.tile([.075/18*10,.5],(len(V),1))),F)
        V,N,U,F=libos([(1.135,.186,.148),(1.12,.196,.158),(1.08,.200,.162),(1.04,.196,.158),(1.025,.186,.148)],(1.3,0,.0,0),8,48,.022); V[:,1]+=V[:,0]*.05+np.sin(np.arctan2(V[:,2],V[:,0])*2)*.006; q('chopon',V,N,M['salla'](np.c_[U[:,0]*3%1,(V[:,1]-1.02)*8%1]),F)
        for k_,dx in((0,.02),(1,-.045)): V=np.array([[-.03+dx+x*(.022+.03*t),1.10-t*(.20-.05*k_) ,sirt(-.03+dx+x*(.022+.03*t),1.10-t*(.20-.05*k_),.012+.020*(1-t)**2+.008*k_)] for t in np.linspace(0,1,5) for x in(-1,0,1)]); F=np.array([(c,c+1,c+3) for i in range(4) for c in(i*3,i*3+1)]+[(c+1,c+4,c+3) for i in range(4) for c in(i*3,i*3+1)]); q('chopon',V,np.tile([0,.1,-1.],(15,1)),M['salla'](np.c_[V[:,0]*6%1,V[:,1]*3%1]),F)
        for k in('salla','telpak','doppi','tayoq'): r[k]=[P[k]]
        ph=np.zeros(3)+P['tayoq'][0].mean(0)/.95; V,N,U,F=quvur(ph-[0,.40,.0],ph+[0,.85,0],.017,[.5,.5]); q('ketmon',V,N,M['y'](U),F,RARM,1,1); m=trimesh.creation.box((.17,.02,.21)); q('ketmon',np.asarray(m.vertices[m.faces].reshape(-1,3))@Rot.from_euler('x',-25,degrees=True).as_matrix().T+ph+[0,.80,-.10],np.repeat(np.asarray(m.face_normals),3,0),M['temir'](np.tile([.5,.5],(36,1))),np.arange(36).reshape(-1,3),RARM,1,1)
        V,N,U,F=aylanma([(.27,1.775),(.17,1.83),(.09,1.885),(.02,1.94),(0,1.945)],26); q('shlyapa',V+[0,0,.005],N,M['yp'](U*[4,1]),F); q('shlyapa',V-[0,.006,-.005],-N,M['yp'](U*[4,1]),F[:,::-1])
    return {k:yigish(v) for k,v in r.items()}
def odam_bolak(tur,b=EGAR): # nom -> bo'lak
    py=not b.any(); r={}
    def q(k,v,N,uv,F,p=0,w=0,w2=0,nom=None): W=np.zeros((len(v),4)); W[:,0]=w; W[:,1]=w2; r.setdefault(nom or k,[]).append([v*.95+b,N,uv,F,np.full(len(v),float(p))+32*TOP.get(k,0),W])
    P=joylangan([p for p in jn if p[4].name=='Torso'],M['Torso'])+joylangan([p for p in jn if p[4].name=='material'],M['material']); P=[[v+[0,1,0],N,uv,F] for v,N,uv,F in P]
    mt=P[-1]; oy=mt[0][:,1]<1.0; oy&=np.abs(mt[0][:,0])<.32
    c_,l_=boklarga(P[0][3],len(P[0][0])); y_=P[0][0][:,1]; print('torso bo`laklari',[(int((l_==i).sum()),y_[l_==i].min().round(2),y_[l_==i].max().round(2)) for i in range(c_) if (l_==i).sum()>80 and y_[l_==i].min()<.9][:14]); sh_=np.isin(l_,[i for i in range(c_) if y_[l_==i].max()<1.4 and y_[l_==i].min()<.62]); print('shalvar nuqtalari',sh_.sum(),'/',len(sh_))
    bir=[kes(*mt,oy),kes(*P[0],sh_),kes(*P[0],~sh_),kes(*mt,~oy)]; o,pan=otqaz(bir,py)
    for (v,N,uv,F,p,w),k in zip(o,('oyoq','oyoq','sovut','sovut')): r.setdefault(k,[]).append([v*.95+b,N,uv,F,p+32*TOP.get(k,0),w])
    if tur!='temur': # chopon: ikkinchi tananing ko'ylagi, belbog'i va panjasi
        D2=odam2(); X=[]; K=[]
        for v,N,uv,F,nm in D2:
            if 'Copy_2' in nm or 'Copy_3' in nm:
                c,l=boklarga(F,len(v))
                for i in range(c):
                    j=l==i; e=v[j]
                    if j.sum()>200 and e[:,1].max()<1.75 and np.ptp(e[:,1])>.5: q_=kes(v,N,uv,F,j); K.append((q_[0],q_[3],np.ptp(e[:,1])<.8))
        for yeng in(0,1): # bichiq bo'laklari chokidan ulanadi, normallar qaytadan tashqariga qaratiladi
            V=np.vstack([k[0] for k in K if k[2]==yeng]); o=0; Fs=[]
            for k in K:
                if k[2]==yeng: Fs.append(k[1]+o); o+=len(k[0])
            u,ix=np.unique(np.round(V/.006).astype(int),axis=0,return_inverse=True); ix=ix.ravel(); W_=np.zeros((len(u),3)); np.add.at(W_,ix,V); W_/=np.bincount(ix)[:,None]; F=ix[np.vstack(Fs)]; F=F[(F[:,0]!=F[:,1])&(F[:,1]!=F[:,2])&(F[:,0]!=F[:,2])]
            if not yeng: continue
            if not yeng: k_=1-ss(.72,1.14,W_[:,1]); W_[:,0]*=1+.26*k_; W_[:,2]=(W_[:,2]-.03)*(1+.55*k_)+.03+.02*k_ # etagi shalvardan keng
            if yeng: s_=np.sign(W_[:,0]); c0=np.zeros_like(W_); 
            else: c0=np.c_[W_[:,0]*0,W_[:,1],np.full(len(W_),.03)]
            if yeng:
                for q_ in(1,-1):
                    k=s_==q_; j_=J2(q_); y_=W_[k,1:2]; c0[k]=np.where(y_>j_['tir'][1],j_['yel']+(j_['tir']-j_['yel'])*(j_['yel'][1]-y_)/(j_['yel'][1]-j_['tir'][1]),j_['tir']+(j_['bil']-j_['tir'])*(j_['tir'][1]-y_)/(j_['tir'][1]-j_['bil'][1]))
            fn=np.cross(W_[F[:,1]]-W_[F[:,0]],W_[F[:,2]]-W_[F[:,0]]); m=W_[F].mean(1)-c0[F].mean(1); t=(fn*m).sum(1)<0; F[t]=F[t][:,::-1]; fn[t]*=-1; N=np.zeros_like(W_)
            for q_ in range(3): np.add.at(N,F[:,q_],fn)
            N/=np.linalg.norm(N,axis=1,keepdims=True).clip(1e-9); N=silliq(trimesh.Trimesh(W_,F,process=False),N,2); U=np.c_[np.clip(W_[:,0]*.9+.5,.01,.99) if not yeng else np.clip((W_[:,2]-c0[:,2])*3+.5,.01,.99),np.clip((W_[:,1]-.5)/1.2,.01,.99)]; X.append([W_,N,M['mato'](U),F])
        V_,N_,U_,F_=libos([(1.57,.068,.066),(1.52,.115,.088),(1.475,.18,.104),(1.41,.208,.128),(1.28,.202,.145),(1.10,.182,.142),(1.05,.184,.144),(.92,.215,.170),(.72,.245,.200),(.58,.262,.215)],(1.08,.022,.010,.008),5); X.insert(0,[V_,N_,M['mato'](U_),F_])
        for v,N,uv,F,nm in D2:
            if nm=='Bodymat.2': X.append(kes(v,N,M['yuz2'](uv),F,(v[:,1]<1.02)&(np.abs(v[:,0])>.2)))
        o_,pan2=otqaz(X,py,J2)
        for i_,(v,N,uv,F,p,w) in enumerate(o_):
            for s_,A_ in((1,RARM),(-1,LARM)): # panja qurol ushlagan joyga tushadi
                k_=(p==A_); v[k_]+=(pan[s_]-pan2[s_])*w[k_,1:2]
            if i_>=2: ok=(p==RARM)|(p==LARM); F=F[ok[F].all(1)] # panjadan ajralib qolgan bo'lakcha oyoq yonida uchib yurmasin
            r.setdefault('chopon' if i_<2 else 'panja',[]).append([v*.95+b,N,uv,F,p+32*TOP['chopon'],w])
        a_=np.linspace(0,2*np.pi,25); V=np.array([[.226*np.cos(t),1.12+.032*k,-.03+.178*np.sin(t)] for k in(-1,0,1) for t in a_]); F=[]
        V[25:50]=(V[25:50]-[0,0,-.03])*[1.04,1,1.04]+[0,0,-.03]
        for k in(0,1):
            for i in range(24): c=k*25+i; F+=[(c,c+1,c+25),(c+1,c+26,c+25)]
        q('chopon',V,V*[1,0,1]/np.linalg.norm(V*[1,0,1],axis=1,keepdims=True),M['salla'](np.c_[np.tile(a_*2,3)%1,np.repeat([.1,.5,.9],25)]),np.array(F))
    if tur!='temur': # bosh kiyimlar
        for v,N,uv,F,m in jn:
            if m.name=='Helmet': q('sovut_d',v+[0,1,0],N,M['Helmet'](uv),F)
        v,N,uv,F,_=db2[0]; k=.140; c_=(v.min(0)+v.max(0))/2; F=np.asarray(F); F=F[((v[F].mean(1)-c_)*N[F].mean(1)).sum(1)>0]; q('kamon_d',v*k*[-1,1,-1]+[0,1.795,.005],N*[-1,1,-1],M['d2'](uv),F)
        V,N,U,F=naycha([[0,1.44,.035],[0,1.55,.022],[0,1.64,.012]],[(.082,.078),(.066,.064),(.060,.060)],16); q('panja',V,N,M['yuz3'](np.tile([.5,.62],(len(V),1))),F); V,N,U,F=naycha([[0,1.47,.03],[0,1.585,.018]],[(.094,.090),(.070,.069)],16); q('chopon',V,N,M['salla'](U),F) # bo'yin va yoqa
        ay=lambda k,P,mk,n=24,y=0:(lambda V,N,U,F:q(k,V+[0,0,.005],N,M[mk](np.c_[np.abs(U[:,0]*4%2-1),U[:,1]] if mk=='doppi' else U*[3 if mk=='moyna' else 1,1]),F))(*aylanma(P,n))
        ay('doppi',[(.098,1.785),(.100,1.80),(.096,1.845),(.084,1.872),(.045,1.886),(0,1.890)],'doppi')
        ay('telpak',[(.108,1.84),(.106,1.90),(.088,1.965),(.048,2.02),(0,2.035)],'charm'); V,N,U,F=aylanma([(.098,1.768),(.115,1.757),(.127,1.775),(.132,1.81),(.126,1.85),(.112,1.872),(.09,1.87)],30); rr=np.random.default_rng(3); q_=rr.normal(size=(len(V),1))*.006; q_[30::31]=q_[::31]; q('telpak',V+N*q_+[0,0,.005],N,M['moyna'](U*[4,1]),F)
        for i in range(6): # salla: ustma-ust, qiya o'ralgan burmalar
            y=1.800+.021*i; R1=.118+.010*np.sin((i+.6)/5.6*np.pi)-.004*i*(i>3); V,N,U,F=aylanma([(R1-.03,y-.026),(R1-.004,y-.020),(R1+.016,y-.004),(R1+.016,y+.010),(R1,y+.024),(R1-.03,y+.030)],26); a_=i*2.6+.4; V[:,1]+=V[:,0]*np.cos(a_)*.13+V[:,2]*np.sin(a_)*.10; q('salla',V+[0,0,.008],N,M['salla'](U*[3,1]),F)
        ay('salla',[(.112,1.898),(.085,1.948),(.04,1.97),(0,1.974)],'salla',18); V=np.array([[x*(.035+.01*t),1.80-.26*t,.135+.035*np.sin(t*2.2)] for t in np.linspace(0,1,5) for x in(-1,0,1)]); F=[]
        for i in range(4):
            for j in(0,1): c=i*3+j; F+=[(c,c+1,c+3),(c+1,c+4,c+3)]
        q('salla',V,np.tile([0,.1,1.],(15,1)),M['salla'](np.c_[V[:,0]*8+.5,V[:,1]*3%1]),np.array(F))
    lo=np.min([d[0].min(0) for d in db],0); hi=np.max([d[0].max(0) for d in db],0); k=.47/(hi-lo)[1]; mk=(lo+hi)/2
    for v,N,uv,F,m in db: q('usmon' if tur!='temur' else 'dub',(v-[mk[0],lo[1],mk[2]])*k*[-1,1,-1]+[0,1.60,.0],N*[-1,1,-1],M['d'](uv),F)
    if tur=='temur': V,N,U,F=plash(); q('plash',V,N,M['p'](U),F,CLOAK)
    if tur=='kamonchi':
        for v,N,uv,F,m in km:
            k=1.25/24.2; v=np.c_[-v[:,2]+.57,v[:,1]+1.,v[:,0]]*k; N=np.c_[-N[:,2],N[:,1],N[:,0]]; q('yoy',v*[1,1,-1]+pan[-1]+[0,0,-.02],N*[1,1,-1],M['y'](np.tile([.4,.6],(len(v),1))),F,LARM,1,1)
        V,N,U,F=quvur([.24,.82,.16],[.27,1.2,.24],.07,[.5,.5]); q('sadoq',V,N,M['charm'](U),F)
        for i in range(7): V,N,F=tola([[.262+.03*np.cos(i*2.4),1.2,.236+.03*np.sin(i*2.4)],[.272+.04*np.cos(i*2.4),1.38,.258+.04*np.sin(i*2.4)]],[.006,.012],3); q('sadoq',V,N,M['salla'](np.tile([.4,.4],(len(V),1))),F)
    else:
        v,N,uv,F,_=ql[0]; v=np.c_[v[:,2],v[:,1]-13,-v[:,0]]*.0088; N=np.c_[N[:,2],N[:,1],-N[:,0]]; yn=np.array([.12,.93,-.2]); Q=oz([0,1,0],yn); q('qilich',v@Q.T+pan[1],N@Q.T,M['q'](uv),F,RARM,1,1); yn=yn/np.linalg.norm(yn)
        if tur!='temur':
            V,N,U,F=quvur(pan[1]-yn*.12,pan[1]+yn*.52,.014,[.5,.5]); q('gurzi',V,N,M['y'](U),F,RARM,1,1)
            m=trimesh.creation.icosphere(3); a_=np.arctan2(m.vertices[:,2],m.vertices[:,0]); v=m.vertices*[.036,.052,.036]*(1+.35*np.cos(a_*6)*(1-m.vertices[:,1]**2))[:,None]; q('gurzi',v@Q.T+pan[1]+yn*.55,np.asarray(m.vertex_normals)@Q.T,M['temir'](np.c_[a_/6.3+.5,m.vertices[:,1]*.4+.5]),np.asarray(m.faces),RARM,1,1)
            V,N,U,F=quvur(pan[1]-[0,.84,0.02],pan[1]+[0,.62,0],.015,[.5,.5]); q('tayoq',V,N,M['y'](U),F,RARM,1,1)
        v,N,uv,F=disk(28); q('qalqon',v+pan[-1]+[-.17,.02,.14],N,M['s'](uv),F,LARM,1,1)
    return {k:yigish(v) for k,v in r.items()}
def hajm(v,N,F,J_,L,f,k,n,soqolmi): # tolalar ostidagi yumshoq hajm: teri nusxasi tashqariga va pastga shishadi, chetida teriga singadi
    m=np.zeros(len(v)); m[J_]=1; F=np.asarray(F); F=F[m[F].sum(1)>=2]; j,i=np.unique(F,return_inverse=True); F=i.reshape(-1,3); p=v[j]; nr=N[j]; t=m[j]
    A_=trimesh.Trimesh(p,F,process=False).edges_unique
    for _ in range(6): s=np.zeros(len(j)); c=np.zeros(len(j)); [np.add.at(s,A_[:,a],t[A_[:,1-a]]) or np.add.at(c,A_[:,a],1) for a in(0,1)]; t=np.minimum(m[j],.5*t+.5*s/c.clip(1))
    y0,y1=p[:,1].min(),p[:,1].max(); q=1-(p[:,1]-y0)/(y1-y0); a=np.arctan2(p[:,0],p[:,2]+.02); jg=1+.13*np.sin(a*31+p[:,1]*60)+.09*np.sin(a*67-p[:,1]*90)
    d=(L*t*jg*((.35+.9*q) if soqolmi else 1.))[:,None]; V=p+nr*(d*.55+.0004)+np.array([0,-1.,.12])*d*(.75 if soqolmi else .3); n_=np.asarray(trimesh.Trimesh(V,F,process=False).vertex_normals)*.7+nr*.3
    w=np.zeros((len(V),4)); w[:,3]=(t*q*.8 if soqolmi else 0); r=yigish([[f(V),n_*[-1,1,-1]/np.linalg.norm(n_,axis=1,keepdims=True),M['soch'](np.c_[(a*.28+.5)%1*.96+.02,.95-.8*q]),F,np.full(len(V),float(SOCH))+32*TOP[k],w]])
    r=soddala((r[0]*5,)+tuple(r[1:]),n); return [r[0]/5,*r[1:]]
def bosh_bolak(nech,B,ayol=False): # nech: soqol tolasi soni; {yuz:bo'lak, soqol:bo'lak}
    out={}
    for i,(nm,((v,N,U,F,W),(my,cy,wz))) in enumerate(B.items()):
        rr=np.random.default_rng(5+i); f=lambda V:BOY(V)*.95; out[nm]=yigish([[f(v),N*[-1,1,-1],U,F,np.full(len(v),float(BOSH))+32*TOP[nm],W]])
        if ayol or nm=='yuz_b': out[nm+'_m']=None; continue
        x,y,z=v.T; soq=np.where((y>cy-.010)&(y<my-.018+np.clip((np.abs(x)-.03)*1.15,0,.055))&(z>.012)&(N[:,2]>-.35)&(N[:,1]>-.97)&(np.abs(x)<.082))[0]; moy=np.where((y>my+.007)&(y<my+.020)&(np.abs(x)<.034)&(z>wz-.03))[0]
        for J_,k,m,L,e in((soq,'soqol'+nm[3:],nech,(.034,.030,.050,.040)[i],.0019),(moy,nm,max(6,nech//3),.018,.0014)):
            o=[hajm(v,N,F,J_,L*.55 if k!=nm else .0065,f,k,60 if nech<99 else 420 if k!=nm else 110,k!=nm)]
            for j in rr.choice(J_,m,replace=len(J_)<m):
                p=v[j]-N[j]*.002; s_=np.sign(x[j])*min(1,abs(x[j])/.015); d=np.array([s_*.8,-1.,.12]) if k==nm else np.array([-x[j]*2.0,-1.,.22+rr.normal()*.08]); d=d+rr.normal(size=3)*.06; l=L*rr.uniform(.8,1.1)*(1 if k==nm else .55+.45*ss(.07,.0,np.array([abs(x[j])]))[0]); q=e*max(1,(170/m)**.5)
                V_,N_,F_=tola([p,p+(N[j]*.45+d*.5)*l*.45,p+(N[j]*.25+d)*l],[q*1.25,q,.0004],3); N_=N_*.45+N[j]; t=np.repeat([0,.45,1],3); w=np.zeros((len(V_),4)); w[:,3]=t if k!=nm else 0
                o.append([f(V_),N_*[-1,1,-1]/np.linalg.norm(N_,axis=1,keepdims=True),M['soch'](np.c_[np.tile(rr.random()*.9+np.array([0,.03,.06]),3),1-t*.9]),F_,np.full(len(V_),float(SOCH))+32*TOP[k],w])
            out[nm+'_m' if k==nm else k]=yigish(o)
    return out
def halqa(H): # halqalardan mato: H [m,n,3], n bo'ylab yopiq
    m,n,_=H.shape; H=np.concatenate([H,H[:,:1]],1); I=np.arange((m-1)*(n+1)).reshape(m-1,n+1)[:,:-1].ravel(); F=np.vstack([np.c_[I,I+1,I+n+1],np.c_[I+1,I+n+2,I+n+1]]); V=H.reshape(-1,3); N=np.asarray(trimesh.Trimesh(V,F,process=False).vertex_normals).copy().reshape(m,n+1,3); N[:,0]=N[:,-1]=N[:,0]+N[:,-1]; N/=np.linalg.norm(N,axis=2,keepdims=True).clip(1e-9); return V,N.reshape(-1,3),np.c_[np.tile(.02+.96*np.abs(np.linspace(0,6,n+1)%2-1),m),np.repeat(np.linspace(.02,.98,m),n+1)],F
def romol(): # ro'mol: yuzni o'ragan qalpoq va yelkaga tushgan qat-qat etagi (tana fazosi, .95 dan oldin)
    n=72; a=np.linspace(0,2*np.pi,n,endpoint=False); s,c=np.sin(a),np.cos(a); H=[] # a=0 peshona tepasi, pi iyak osti
    for t,(rx,rt,rb,z,yc) in ((t_,q) for t_,q in zip(range(10),((.058,.080,.088,-.050,1.742),(.071,.097,.100,-.074,1.742),(.079,.108,.107,-.076,1.742),(.090,.117,.112,-.066,1.742),(.099,.128,.118,-.035,1.742),(.105,.136,.125,.010,1.742),(.104,.133,.130,.055,1.738),(.092,.116,.128,.093,1.73),(.062,.078,.105,.120,1.72),(.004,.005,.006,.132,1.71)))):
        y=np.where(c>0,rt*c,rb*c); q=1+.012*np.sin(a*9+t*1.3)*(t>2)*(t<9); H.append(np.c_[rx*s*q,yc+y*q,z-.018*np.cos(a)*(t<5)+.004*np.sin(a*5+t)+np.where(c<0,-c*.012*(t<5),0)])
    V1=halqa(np.array(H)); H=[]
    for t,(y,rx,rz,z) in enumerate(((1.655,.084,.088,-.005),(1.61,.106,.102,.0),(1.572,.138,.114,.008),(1.545,.180,.126,.014),(1.51,.238,.142,.018),(1.465,.292,.160,.020),(1.41,.316,.174,.020),(1.35,.326,.184,.020),(1.29,.330,.190,.020))):
        e=max(0,(t-2)/6); bu=.022*e*(np.sin(a*7+1.1)+.6*np.sin(a*11+2.+t*.15)+.5*np.sin(a*4+.4)); pas=e**2*(.10*np.abs(c)**3-.055*np.abs(s)**2); H.append(np.c_[(rx+bu)*np.sign(s)*np.abs(s)**.9,y-pas+.012*e*np.sin(a*3+1),z-(rz+bu*.8)*c])
    return V1,halqa(np.array(H))
def yigish(P):
    V,N,U,F,p,W=[],[],[],[],[],[];o=0
    for v,n,u,f,q,w in P: V.append(v);N.append(n);U.append(u);F.append(np.asarray(f)+o);p.append(q);W.append(w);o+=len(v)
    V,N,U,F,p,W=np.vstack(V),np.vstack(N),np.vstack(U),np.vstack(F),np.hstack(p),np.vstack(W)
    fn=np.cross(V[F[:,1]]-V[F[:,0]],V[F[:,2]]-V[F[:,0]]); q=(fn*N[F].mean(1)).sum(1)<0; F[q]=F[q][:,::-1]; return V,N,U,F,p,W
def soddala(D,n):
    V,N,U,F,p,W=D
    if len(F)<=n: return D
    X=np.c_[V,N*.35,U*2.5,W*.5,p*.5].astype('<f4'); open(S+'/x.v','wb').write(X.tobytes()); open(S+'/x.i','wb').write(F.astype('<u4').tobytes())
    js="""const fs=require('fs');const {MeshoptSimplifier:M}=require(process.argv[1]);(async()=>{await M.ready;const S=process.argv[2],n=+process.argv[3];const b=fs.readFileSync(S+'/x.v'),i=fs.readFileSync(S+'/x.i');const X=new Float32Array(b.buffer.slice(b.byteOffset,b.byteOffset+b.length)),I=new Uint32Array(i.buffer.slice(i.byteOffset,i.byteOffset+i.length));const q=X.length/13;const P=new Float32Array(q*3),A=new Float32Array(q*10);for(let k=0;k<q;k++){P.set(X.subarray(k*13,k*13+3),k*3);A.set(X.subarray(k*13+3,k*13+13),k*10)}
    let [r,e]=M.simplifyWithAttributes(I,P,3,A,10,Array(10).fill(1),null,n*3,1);if(r.length>n*3*1.15)[r,e]=M.simplify(I,P,3,n*3,1);for(let k=n;(r.length>n*3*1.3||r.length<n*1.2)&&k<n*6;k*=1.4)[r,e]=M.simplifySloppy(I,P,3,null,Math.round(k)*3,1);fs.writeFileSync(S+'/x.o',Buffer.from(r.buffer,r.byteOffset,r.byteLength))})()"""
    subprocess.run(['node','-e',js,S+'/view/node_modules/meshoptimizer',S,str(n)],check=True)
    F=np.fromfile(S+'/x.o','<u4').reshape(-1,3); k,i=np.unique(F,return_inverse=True); return V[k],N[k],U[k],i.reshape(-1,3),p[k],W[k]
def yoz(nom,D):
    V,N,U,F,p,W=D
    ch=[(V,'VEC3','POSITION'),(N,'VEC3','NORMAL'),(np.c_[W[:,:3],np.ones(len(V))],'VEC4','COLOR_0'),(U,'VEC2','TEXCOORD_0'),(np.c_[p,W[:,3]],'VEC2','TEXCOORD_1')]
    b=b'';vw=[];ac=[];at={}
    for d,t,k in ch:
        d=d.astype('<f4'); a={'bufferView':len(vw),'componentType':5126,'count':len(d),'type':t}
        if k=='POSITION': a.update(min=d.min(0).tolist(),max=d.max(0).tolist())
        at[k]=len(ac);ac.append(a);r=d.tobytes();vw.append({'buffer':0,'byteOffset':len(b),'byteLength':len(r)});b+=r
    F=F[:,::1]; r=F.astype('<u4').tobytes();ac.append({'bufferView':len(vw),'componentType':5125,'count':F.size,'type':'SCALAR'});vw.append({'buffer':0,'byteOffset':len(b),'byteLength':len(r)});b+=r
    j=json.dumps({'asset':{'version':'2.0'},'scene':0,'scenes':[{'nodes':[0]}],'nodes':[{'mesh':0,'name':nom}],'meshes':[{'name':nom,'primitives':[{'attributes':at,'indices':len(ac)-1}]}],'buffers':[{'byteLength':len(b)}],'bufferViews':vw,'accessors':ac}).encode(); j+=b' '*(-len(j)%4)
    open(f'model/{nom}.glb','wb').write(struct.pack('<4sIIII',b'glTF',2,28+len(j)+len(b),len(j),0x4E4F534A)+j+struct.pack('<II',len(b),0x004E4942)+b); print(nom,len(F),'uchburchak',len(V),'nuqta',V.min(0).round(2),V.max(0).round(2))
if __name__=='__main__':
    Image.fromarray((A*255).astype('uint8')).save('rasm/jangchi.png'); Image.fromarray((np.clip(Nm,0,1)*255).astype('uint8')).save('rasm/jangchi_n.png'); Image.fromarray((np.clip(O,0,1)*255).astype('uint8')).save('rasm/jangchi_o.png')
    # bo'lak -> har daraja uchun uchburchak soni (yaqin, o'rta, uzoq, juda uzoq)
    B_=dict(ot=(5200,1300,380,150),egar=(800,150,30,0),kigiz=(420,90,24,12),gilam=(420,80,20,0),jabduq=(900,200,0,0),zirh=(900,240,60,0),niqob=(130,30,0,0),xurjun=(300,80,24,0),
        oyoq=(1300,330,90,36),sovut=(3000,1000,170,56),chopon=(2700,620,130,46),romol=(2400,600,60,18),koylak=(4200,1000,150,56),shalvar=(560,140,36,0),etik=(620,150,40,16),ketmon=(110,40,8,0),shlyapa=(200,60,16,8),panja=(780,100,0,0),sovut_d=(420,90,18,8),usmon=(1900,110,20,8),kamon_d=(420,80,16,8),salla=(520,190,36,8),telpak=(380,90,20,8),doppi=(200,50,12,0),
        yoy=(300,60,14,0),sadoq=(150,40,8,0),qilich=(320,50,8,0),gurzi=(260,50,8,0),tayoq=(80,24,6,0),qalqon=(110,48,16,8),yuz=(1900,200,40,16),yuz2=(1900,200,0,0),yuz3=(1900,200,0,0),yuz4=(1900,200,0,0),yuz_b=(1500,170,0,0),dub=(2500,),plash=(600,))
    BO=bosh_bolak(190,{**ERKAK,'yuz_b':BOLA}); BOo=bosh_bolak(26,{**ERKAK,'yuz_b':BOLA}); BA=bosh_bolak(0,{**AYOL,'yuz_b':BOLA},True); OT=ot_bolak(); YD=[yol_dum(1.),yol_dum(.34),yol_dum(.12)]; SH={}
    def bosh_qosh(D,u,b,temur=False,ayol=False,oddiy=False):
        BX=BA if ayol else BO if u==0 else BOo
        for k,v in BX.items():
            if k.endswith('_m') or (temur and k not in('yuz','soqol')) or (k=='yuz_b' and not oddiy) or (u>1 and k!='yuz'): continue
            key=(k,u,temur,ayol)
            if key not in SH:
                q=v
                if k.startswith('yuz'): # yuz teri qismi soddalashadi, mo'ylov tolalari butun qoladi
                    q=soddala((v[0]*5,)+tuple(v[1:]),6000 if temur else B_[k][u]); q=[q[0]/5,*q[1:]]
                    if u>1: q[4]=np.full(len(q[0]),float(BOSH))
                    elif BX[k+'_m']: q=yigish([q,list(BX[k+'_m'])])
                SH[key]=q
            x=[y.copy() for y in SH[key]]; x[0]=x[0]+b; D.append(x)
    for nom,tur,otli in(('temur','temur',1),('temurp','temur',0),('otliq','otliq',1),('kamonchi','kamonchi',1),('piyoda','otliq',0),('piyodak','kamonchi',0)):
        P=odam_bolak(tur,EGAR if otli else np.zeros(3)); P={**(OT if otli else {}),**P}
        for u in range(1 if tur=='temur' else 4):
            D=[]
            for k,v in P.items():
                if tur=='temur' and k in('xurjun','zirh','gilam'): continue
                n=B_[k][u]*(3 if tur=='temur' and k in('sovut','ot','oyoq') else 1)
                if n: D.append(list(soddala(v,n)))
            if otli: D.append(list(YD[min(u,2)]) if u<3 else list(soddala(YD[2],24)))
            bosh_qosh(D,u,EGAR if otli else np.zeros(3),tur=='temur'); yoz(nom+['','_orta','_uzoq','_olis'][u],yigish(D))
    for nom,ay in(('dehqon',0),('ayol',1)):
        P=oddiy_odam(ay)
        for u in range(4):
            D=[list(soddala(v,int(B_[k][u]*(1.5 if k=='chopon' else 1)))) for k,v in P.items() if B_[k][u]]; bosh_qosh(D,u,np.zeros(3),ayol=bool(ay),oddiy=True); yoz(nom+['','_orta','_uzoq','_olis'][u],yigish(D))
    # hayvonlar: tuya, qo'y, echki; oyoqlari ot bo'g'imlari o'rniga oddiy qadam bilan yuradi
    def hayvon(nom,src,mk,boy,yon,t):
        v,N,uv,F,_=src[0]; F=np.asarray(F); v=v-[0,v[:,1].min(),0]; R_=Rot.from_euler('y',yon,degrees=True).as_matrix(); v=v@R_.T; N=N@R_.T; k=boy/v[:,1].max(); v*=k
        if nom=='tuya': ok=~((v[:,2]<-1.2)&(v[:,1]<1.45)); v,N,uv,F=kes(v,N,uv,F,ok) # osilib yotgan arqon tashlanadi
        z0,z1=np.percentile(v[v[:,1]<boy*.12][:,2],[2,98]); v[:,2]-=(z0+z1)/2; v[:,0]-=np.median(v[:,0]); h=(z1-z0)/2; x,y,z=v.T; o=y<boy*(.52 if nom=='tuya' else .42); p=np.zeros(len(v)); p[o]=np.where(z<0,np.where(x<0,FL,FR),np.where(x<0,BL,BR))[o]; w=np.zeros((len(v),4)); yq=boy*(.52 if nom=='tuya' else .42); w[:,0]=np.where(o,1-ss(yq*.72,yq,y),0); w[:,1]=np.where(o,1-ss(yq*.42,yq*.56,y),0); b_=(z<-h*1.05)&(y>yq); p[b_]=NECK; w[b_,0]=ss(h*1.05,h*1.9,-z)[b_]
        if nom in('tovuq','xoroz'): o=y<boy*.24; p[:]=0; w[:]=0; p[o]=np.where(x<0,FL,FR)[o]; w[o,0]=1-ss(boy*.2,boy*.27,y[o]); b_=(z<0)&(y>boy*.5); p[b_]=NECK; w[b_,0]=ss(boy*.5,boy*.72,y)[b_]
        print(nom,'oyoq z',-h,h,'son',yq,'boy',boy)
        for u,n in enumerate(t): yoz(nom+['','_orta','_uzoq','_olis'][u],soddala(yigish([[v,N,M[mk](uv),F,p,w]]),n))
    hayvon('tuya',ty,'tuya',2.35,90,(6000,1500,400,160)); hayvon('qoy',qy,'qoy',.86,180,(1500,420,130,60)); hayvon('echki',ec,'echki',.98,180,(1700,420,130,60)); hayvon('sigir',sg,'sigir',1.42,180,(4800,1200,300,120)); L_=np.cumsum([0]+[len(k[0]) for k in it]); hayvon('it',[[*(np.vstack([k[i] for k in it]) for i in(0,1,2)),np.vstack([np.asarray(k[3])+l for k,l in zip(it,L_)]),it[0][4]]],'it',.78,0,(4200,900,200,80)); hayvon('tovuq',tv,'tovuq',.40,90,(1500,360,90,40)); hayvon('xoroz',xr,'xoroz',.52,180,(2300,500,110,40))
