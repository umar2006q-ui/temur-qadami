"""Binolar, qamal qurollari va buyumlar noldan qayta yasalgan modellari (0.36). Joylashuv, o'lcham va to'siqlar asbob/qala.py dagidek qoladi: o'sha tasodif bilan qayta yuradi, geometriyasini asbob/usta.py quradi.
python3 asbob/meros.py [nom ...] : model/*.glb. qala.py, tabiat.py, ichkari.py, ibodat.py dan KEYIN. Darvoza +z da"""
import ast,json,sys,numpy as np
sys.path.insert(0,'asbob'); import usta; from usta import U,J,yoz,shov,nrm,QAT
rr=usta.rr; tanlov=set(sys.argv[1:]); ker=lambda n:not tanlov or any(n==t or n.startswith(t) for t in tanlov)
def ol(f,*nom): t=open(f).read(); return '\n'.join(ast.get_source_segment(t,n) for n in ast.parse(t).body if getattr(n,'name','') in nom)
def urug(n): rr.bit_generator.state=np.random.default_rng(n).bit_generator.state
T0=(np.zeros((3,3)),np.zeros((3,3)),np.zeros((3,2)),np.array([[0,1,2]])); UY=[('uy',k) for k in range(3)]
class Belgi(tuple): pass # yuklangan model o'rniga belgi: Q.qoy yangisini quradi
def belgi(nom): b=Belgi(T0); b.nom=nom; return b
G=dict(np=np,r=np.random.default_rng(5),rav=belgi('rav'),gum=belgi('gum'),uy=[belgi(f'uy{k}') for k in range(3)],ARV=belgi('arava'),ARU=belgi('arava_uzoq'),kes=lambda D,n:D,yoz=None)
exec(ol('asbob/qala.py','Q','birlash','devor','darvoza','uycha','otov','tomx','saroy','xitoy','shahar','kuza','otin','yog','soyabon','dor','poy','panjara','quduq','loyuy','xuy','qishloq','xirmon','tandir','sori','chorpoya','hovdevor','hovli','bozor','yolxirmon'),G)
QA=G['Q']; ICH=json.load(open('malumot/ichkari.json')); TOS=json.load(open('malumot/tosiq.json'))
XAR={0:'loy',1:'gisht',2:'koshin',3:'tom',4:'gumbaz',5:'yog',7:'yog',8:'loy',9:'loy',10:'loy',11:'gisht',12:'gisht',13:'tom',14:'kigiz',16:'cherep',17:'xgisht',18:'qizil',19:'qizil',20:'somon',21:'sopol',22:'adras',23:'yog'}
RANG={'yog':(1.,.95,.9),'cherep':(1.05,1.05,1.05)}
class Q(QA):
    XAR=XAR; RANG=RANG; fasadli=0; sodda=None # sodda(x,z): yaqin modelda ham kam qirrali quriladigan joy
    def __init__(s): super().__init__(); s.u=U(); s.jim=0; s.uz=0; s.chek=None
    def eski(s,f,*a,**k): # eski hisob (tasodif va to'siqlar) geometriyasiz yuradi
        L=s.L; s.L=[]; s.jim+=1
        try: return f(s,*a,**k)
        finally: s.jim-=1; s.L=L
    def yop(s,x,z): return s.jim or s.chek and s.chek(x,z)
    def qt(s,i): return s.XAR[i]
    def rg(s,q): return s.RANG.get(q,1.)
    def p(s,P,i,m=6.,uv=None):
        QA.p(s,P,i,m,uv)
        if s.jim: return
        s.L.pop(); q=s.qt(i)
        for a in np.asarray(P,float).reshape(-1,4,3): s.u.yuz(a,q,rang=s.rg(q),buk=q in('yog','taxta'))
    def quti(s,x,z,w,d,h,y=0.,a=0.,i=0,tom=3,m=6.,kes=0.):
        s.eski(QA.quti,x,z,w,d,h,y,a,i,tom,m,kes)
        if (w,h,i)==(8.8,6.6,5) and not s.uz: return # Xitoy darvozasining yopiq taxtasi: tabaqalari alohida ochiladi (kod/dunyo.gd ESHIK)
        if s.yop(x,z) or min(w,d)<.02 and h<.02: return
        q=s.qt(i); t=None if tom is None else s.qt(tom); u=s.u
        if i in(0,8,9,10) and tom==3 and min(w,d)>2.2 and h>=2.2 and not kes:
            with u.joy(x,y,z,a): (ark if h>=8 and not s.uz else xona)(s,w,d,h,y)
            return
        with u.joy(x,y,z,a):
            if h<=.03: u.yuz([(-w/2,h,d/2),(w/2,h,d/2),(w/2,h,-d/2),(-w/2,h,-d/2)],t or q); return
            if s.uz or kes: # yon yuzlari va usti
                b=[(-w/2,d/2),(w/2,d/2),(w/2,-d/2),(-w/2,-d/2)]; K=1-kes
                for k in range(4): A,B=b[k],b[(k+1)%4]; u.yuz([(A[0],0,A[1]),(B[0],0,B[1]),(B[0]*K,h,B[1]*K),(A[0]*K,h,A[1]*K)],q,rang=s.rg(q))
                if t: u.yuz([(A[0]*K,h,A[1]*K) for A in b],t)
            else: u.blok(w,h,d,q,min(.03 if q in('yog','taxta','qizil') else .06,min(w,h,d)*.2),s.rg(q),past=y>.5,tomq=t)
    def dum(s,x,z,prof,i,seg=12,m=6.,ur=None):
        s.eski(QA.dum,x,z,prof,i,seg,m,ur)
        if s.yop(x,z): return
        q=s.qt(i)
        with s.u.joy(x,0,z):
            if i==4: r0=max(p[0] for p in prof); y0,y1=prof[0][1],prof[-1][1]; # firuza gumbaz
            if i==4 and r0>1.: s.u.t[1]+=y0; s.u.gumbaz(r0,(y1-y0)*.86,(40 if r0>3 else 20) if not s.uz else 12,qov=24 if r0>3 else 14,uz=s.uz); return
            if seg==8: # sakkiz qirrali minora (pagoda): derazali qavatlar
                s.u.R=s.u.R@J([[np.cos(np.pi/8),0,np.sin(np.pi/8)],[0,1,0],[-np.sin(np.pi/8),0,np.cos(np.pi/8)]]); s.u.chark(prof,q,8,s.rg(q),qirra=1); H=prof[-1][1]-prof[0][1]
                if i==18 and H>2 and not s.uz:
                    for k in range(8):
                        with s.u.joy(a=(k+.5)*np.pi/4): 
                            with s.u.joy(0,prof[0][1]+.25*H,prof[0][0]*.924-.03),usta.sodda(k%2): s.u.deraza(prof[0][0]*.44,H*.48,k=J([1.25,.62,.48]))
                return
            s.u.chark(prof,q,seg if s.uz else max(seg,16) if prof[0][0]>1 else seg,s.rg(q))
    def qoy(s,D,x,z,a=0.,b=1.,y=0.):
        n=getattr(D,'nom',''); 
        if s.yop(x,z): return
        with s.u.joy(x,y,z,a): model_qoy(s,n,b)
def model_qoy(s,n,b):
    u=s.u
    if n=='gum': u.chark([(2.55*b,0),(2.6*b,.3*b),(2.5*b,1.2*b),(2.1*b,2.2*b),(1.4*b,3.*b),(.6*b,3.5*b),(.02,3.65*b)],'loy',14 if not s.uz else 7,qir=None)
    elif n.startswith('arava'): u.arava() if not s.uz else u.blok(1.5,1.7,2.4,'yog',0)
    elif n.startswith('uy'): k=int(n[2]); w,d,h=((9.2,7.4,4.2),(7.8,6.6,3.6),(8.6,7.2,6.2))[k]; uy_(s,w,d,h,0 if k!=2 else 1,toliq=not s.uz,ayv=k!=2)
def xona(s,w,d,h,y=0.): # ichki uy, boloxona: derazasi devorda
    if s.uz: return uy_(s,w,d,h,0)
    u=s.u; tr,eb=tus(); u.tana(w,d,h,'loy',qad=3.,rang=rr.uniform(.9,1.04)*tr)
    for k in range(4):
        W,D=(w,d) if k%2==0 else (d,w); n=max(1,int(W/2.6))
        with u.joy(a=k*np.pi/2):
            u.tosinlar(W,h-.62,D/2,1.2)
            for j in range(n):
                with u.joy((j-(n-1)/2)*W/n,.75 if h<3.4 else h*.4,D/2-.1),usta.sodda(): u.deraza(.85,min(1.2,h-1.6),k=.95*eb)
def ark(s,w,d,h,y=0.): # hokim qo'rg'oni: qiya loy asos, ustida ravoqli g'isht qavat va kungura
    u=s.u; h0=h*.52
    for k in range(4):
        W,D=(w,d) if k%2==0 else (d,w); n=int(W/2.7)
        with u.joy(a=k*np.pi/2):
            x=np.linspace(-1,1,7); u.tor([[(a*(W/2+o),yy,D/2+o) for a in x] for yy,o in((-.6,.75),(.5,.68),(h0*.5,.34),(h0,.05))],'paxsa'); u.tor([[(a*(W/2+o),yy,D/2+o) for a in(-1,1)] for yy,o in((-.6,.95),(.75,.86),(.9,.6))],'tosh',sil=0)
            for v in np.arange(-W/2+1.2,W/2-.6,2.4): u.chark([(.62,-.3),(.5,h0*.6),(.42,h0)],'paxsa',9) if 0 else u.gola((v,-.3,D/2+.55),(v,h0,D/2+.02),.55,.4,n=10,q='paxsa',uch=0)
            u.yuz([(-W/2,h0,D/2-.1),(W/2,h0,D/2-.1),(W/2,h,D/2-.1),(-W/2,h,D/2-.1)],'gisht')
            for yy,hh,o in((h0-.08,.3,.1),(h-.3,.3,.12)):
                with u.joy(0,yy,D/2+.0): u.blok(W+.3,hh,.36,'gisht',.03,past=1)
            for j in range(n):
                with u.joy((j-(n-1)/2)*W/n,h0+.22,D/2+.06):
                    u.ravoqli(W/n+.01,h-h0-.5,min(.85,W/n*.33),(h-h0)*.45,.75,0,.16,'gisht',5)
                    with u.joy(0,.35,-.15): u.deraza(1.1,(h-h0)*.42)
            for v in np.arange(-W/2+.6,W/2-.3,1.35):
                with u.joy(v,h,D/2-.12): u.kungura(1.,1.05,.4,'gisht',5)
    u.yuz([(-w/2,h-.02,d/2),(w/2,h-.02,d/2),(w/2,h-.02,-d/2),(-w/2,h-.02,-d/2)],'tom')
    with u.joy(0,0,d/2+.5): u.t[1]+=0; peshtoq(s,4.6,h0*.95,1.25,2.5,.95,1.1,0)
    with u.joy(0,0,d/2+.55): u.eshik(1.9,2.7,0.)
def ustma(nom): # eski quruvchi tasodif va to'siqni hisoblaydi, ko'rinishini yangisi quradi
    asl=G[nom]
    def d(yangi):
        def f(s,*a,**k):
            if s.jim: return asl(s,*a,**k)
            if s.uz and nom not in('devor','darvoza','uycha','xirmon'): return asl(s,*a,**k)
            r=s.eski(asl,*a,**k)
            urug(int(sum(map(ord,nom))*7919+sum(round(float(v)*100)*p for v,p in zip([v for v in a if isinstance(v,(int,float,np.floating))],(31,1009,37))))%(2**31)) # har masofa modelida bir xil tasodif: uy almashganda sakramaydi
            with usta.sodda(int(bool(s.sodda and nom in('uycha','saroy','tomx','otov') and s.sodda(a[0],a[1])))): yangi(s,*a,**k)
            return r
        G[nom]=f; return yangi
    return d
G['Q']=Q
# ---------------- uylar
def tus(): # har uyning o'z tusi va eshik bo'yog'i. Tasodif holati qaytariladi: qolgan qismlar o'zgarmaydi, yaqin va uzoq nusxada bir xil
    h=rr.bit_generator.state; a,b=rr.random(2); rr.bit_generator.state=h
    return J([(1,1,1),(1.20,1.25,1.34),(1.05,.93,.83),(.83,.80,.77),(1.08,1.05,.98),(1.16,1.18,1.20)][int(a*6)],float),J([(1,1,1),(.58,.98,1.25),(1,1,1),(.62,1.0,.80),(1.15,.72,.55)][int(b*5)],float)
def hoshiya(u,x,y,en,by,z,e=.11): # deraza atrofidagi oq ganch
    o=[(-en/2,0),(en/2,0),(en/2,by),(-en/2,by),(-en/2,0)]; t=[(-en/2-e,-e),(en/2+e,-e),(en/2+e,by+e),(-en/2-e,by+e),(-en/2-e,-e)]
    for k in range(4): u.yuz([(x+t[k][0],y+t[k][1],z),(x+t[k+1][0],y+t[k+1][1],z),(x+o[k+1][0],y+o[k+1][1],z),(x+o[k][0],y+o[k][1],z)],'boz',rang=(1.28,1.30,1.36))
def uy_(s,w,d,h,i,toliq=1,ayv=0,teshik=1,poy=.35): # mahalliy: old tomoni +z, markazi 0
    u=s.u; q='loy' if i==0 else 'gisht'; ik=h>=5; tr,eb=tus(); tr=tr if i==0 else 1.
    if s.uz: # uzoqdan: quti, tomi chuqurroq, eshik-derazasi bo'yalgan
        for k in range(4):
            W,D=(w,d) if k%2==0 else (d,w)
            with u.joy(a=k*np.pi/2):
                u.yuz([(-W/2,-.4,D/2),(W/2,-.4,D/2),(W/2,h,D/2),(-W/2,h,D/2)],q,rang=tr)
                if k==0: u.yuz([(-.6,0,D/2+.02),(.6,0,D/2+.02),(.6,2.1,D/2+.02),(-.6,2.1,D/2+.02)],'oyma',rang=eb)
                for x in np.arange(-W/2+1.5,W/2-1.,2.3):
                    if k==0 and abs(x)<1.1: continue
                    for y in (1.35,4.1)[:1+ik]: u.yuz([(x-.42,y,D/2+.02),(x+.42,y,D/2+.02),(x+.42,y+1.05,D/2+.02),(x-.42,y+1.05,D/2+.02)],'panjara')
        u.yuz([(-w/2,h,d/2),(w/2,h,d/2),(w/2,h,-d/2),(-w/2,h,-d/2)],'tom'); return
    oc=[]; dr=[]
    if toliq and teshik:
        oc.append((0,0.,0.,1.25,2.15,.14)); 
        for k in range(4):
            W=w if k%2==0 else d
            if k and rr.random()<(.35 if k!=2 else .6): continue
            for x in np.arange(-W/2+1.5,W/2-1.,2.3):
                for y in (1.3,4.05)[:1+ik]:
                    if k==0 and abs(x)<1.15 and y<2: continue
                    en=.85 if y<2 else .8; by=1.05 if y<2 else 1.2; oc.append((k,float(x),y,en,by,.2)); dr.append((k,x,y,en,by))
        if ik and not any(o[0]==0 and abs(o[1])<.6 and o[2]>2 for o in oc): oc.append((0,0.,4.05,.8,1.2,.2)); dr.append((0,0.,4.05,.8,1.2))
    kk=rr.uniform(.86,1.06)*J([1,rr.uniform(.97,1.),rr.uniform(.92,1.)]); u.tana(w,d,h,q,oc,poy=poy if toliq else None,qad=2.2 if toliq else 5.5,rang=kk*tr,nois=(.05 if i==0 else .015)*toliq,R=.13 if i==0 else .05)
    if toliq and teshik:
        with u.joy(0,0,d/2-.14): u.eshik(boy=rr.uniform(.85,1.05)*eb)
        for k,x,y,en,by in dr:
            D=d if k%2==0 else w
            with u.joy(a=k*np.pi/2):
                with u.joy(x,y,D/2-.2): u.deraza(en,by,qanot=rr.random()<.3,k=rr.uniform(.8,1.05)*eb)
                if i==0 and eb[2]>1: hoshiya(u,x,y,en,by,D/2+.012)
                with u.joy(x,y+by,D/2-.02): u.blok(en+.35,.12,.1,'yog',.02,.85)
        with u.joy(0,2.15,d/2-.03): u.blok(1.75,.15,.12,'yog',.025,.85)
        if rr.random()<.5: # suv tarnovi
            with u.joy(w/2-.05,h-.42,rr.uniform(-.3,.3)*d,np.pi/2): u.blok(.18,.1,.9,'yog',.02,.8,past=1)
    for k in range(4):
        W,D=(w,d) if k%2==0 else (d,w)
        if not toliq and k%2: continue
        with u.joy(a=k*np.pi/2): u.tosinlar(W,h-.62,D/2,.95 if toliq else 1.5)
        if ik and toliq and k==0:
            with u.joy(a=0): u.tosinlar(W,3.15,D/2,.95)
    if i==1 and toliq: # g'isht karnizi
        for k in range(4):
            W,D=(w,d) if k%2==0 else (d,w)
            with u.joy(0,0,0,k*np.pi/2):
                with u.joy(0,h-.28,D/2+.02): u.blok(W+.12,.1,.1,'gisht',.0,past=1)
    if toliq and not ik and rr.random()<.3: # tomda xum va o'tin bog'i
        with u.joy(rr.uniform(-.25,.25)*w,h-.42,rr.uniform(-.2,.2)*d): u.kuza(.9)
    if ayv and toliq:
        with u.joy(0,0,d/2-.02): u.ayvon(min(w*.84,5.6),2.05,2.62,2 if w<7.5 else 3)
@ustma('uycha')
def _(s,x,z,w,d,h,a,i,uz,y0=0.):
    if s.yop(x,z): return
    if uz and not s.uz and not s.fasadli: # ustiga fasad modeli tushmaydigan uy
        with s.u.joy(x,y0,z,a):
            xona(s,w,d,h)
            with s.u.joy(0,0,d/2-.06),usta.sodda(): s.u.eshik()
        return
    with s.u.joy(x,y0,z,a): uy_(s,w,d,h,int(i),toliq=not uz,ayv=not uz and h<5 and s.ayvon_bor())
Q.ayvon_bor=lambda s:rr.random()<.45
G['poy']=lambda s,x,z,w,d,a:s.uz or s.eski(lambda s_:QA.quti(s_,x,z,w+.5,d+.5,1.75,-1.6,a,0,3)) or poy_(s,x,z,w,d,a)
def poy_(s,x,z,w,d,a):
    if s.yop(x,z): return
    with s.u.joy(x,0,z,a): # tosh va loy supa
        for k in range(4):
            W,D=(w,d) if k%2==0 else (d,w)
            with s.u.joy(a=k*np.pi/2): s.u.tor([[(-W/2-.34,-1.6,D/2+.34),(W/2+.34,-1.6,D/2+.34)],[(-W/2-.3,.1,D/2+.3),(W/2+.3,.1,D/2+.3)],[(-W/2-.2,.15,D/2+.2),(W/2+.2,.15,D/2+.2)],[(-W/2+.1,.16,D/2-.1),(W/2-.1,.16,D/2-.1)]],'tosh',sil=0)
# ---------------- o'tov
@ustma('otov')
def _(s,x,z,b,a,seg):
    with s.u.joy(x,0,z,a): otov(s.u,b)
def otov(u,b,ichi=0): # keraga, kigiz, belbog'lar, chang'aroq, eshik
    n=24 if ichi else 20; kx=13; g=rr.random(3)*6; f=lambda e,r,y:(np.sin(e)*r*b,y*b,np.cos(e)*r*b)
    bur=lambda th,v:1+(.016*np.sin(11*th+g[0])+.010*np.sin(23*th+g[2]))*(1.2-v)
    u.chark([(3.10*b,-.4),(3.07*b,.04),(3.05*b,.55*b),(3.08*b,1.15*b),(3.03*b,1.72*b)],'kigiz',n,(.97,.95,.92),qir=bur)
    u.chark([(3.15*b,-.3),(3.13*b,.30*b),(3.06*b,.34*b)],'kigiz',n,(.80,.74,.66),qir=bur) # yerga tegib turgan pastki kigiz
    u.chark([(3.17*b,1.56*b),(3.20*b,1.70*b),(2.98*b,1.98*b),(2.52*b,2.42*b),(1.92*b,2.84*b),(1.30*b,3.18*b),(.76*b,3.38*b)],'kigiz',n,(1.03,1.01,.97),qir=lambda th,v:1+(.014*np.abs(np.sin(6*th+g[1]))+.006*np.sin(17*th))*(1-v)*np.clip(v*5-1.2,0,1)) # tom kigizi: chang'aroqdan osilib turadi
    u.chark([(3.205*b,1.55*b),(3.235*b,1.70*b),(3.03*b,1.985*b)],'gilam',n,.92,m=.62) # tom chetidagi naqshli hoshiya
    for y,r,h,q,k in((1.36,3.09,.17,'gilam',1.),(.95,3.085,.05,'somon',.7)): u.chark([(r*b,y*b),(r*b+.025,(y+.01)*b),(r*b+.025,(y+h-.01)*b),(r*b,(y+h)*b)],q,n,k,m=.35 if q=='gilam' else .8)
    if ichi: # faqat yaqindan ko'rinadigan qarorgoh o'tovida
        for k in range(kx): # devorni quchgan arqonlar: X shaklida
            e=(k+.5)/kx*2*np.pi; d=2*np.pi/kx
            if min(e+d/2,2*np.pi-e-d/2)<.40: continue
            for p,q in((e,e+d),(e+d,e)): u.gola(f(p,3.23,.36),f(q,3.21,1.38),.011,n=3,q='somon',uch=0,rang=.62)
    for k in range(9): # tom arqonlari
        e=k/9*2*np.pi+.2; P=[f(e,3.13,1.3),f(e,3.24,1.7),f(e,2.56,2.44),f(e,1.66,3.04),f(e,.80,3.41)]
        for p,q in zip(P,P[1:]): u.gola(p,q,.018,n=3,q='somon',uch=0,rang=.68)
    u.chark([(.8*b,3.34*b),(.88*b,3.38*b),(.88*b,3.46*b),(.78*b,3.48*b),(.72*b,3.42*b)],'yog',14,(1.1,.62,.50)); u.chark([(.74*b,3.3*b),(.02,3.32*b)][::-1],'yog',10,.1)
    for e in(0,1.05,2.09): c,q=np.cos(e)*.8*b,np.sin(e)*.8*b; m=(0,3.64*b,0); u.gola((q,3.45*b,c),m,.025,n=4,uch=0); u.gola(m,(-q,3.45*b,-c),.025,n=4,uch=0)
    P=J([[f(np.pi+x,r,y) for x in(-1.0,-.5,0,.5,1.0)] for r,y in((1.25,3.28),(.90,3.50),(.45,3.64),(.02,3.69))]); u.tor(P,'kigiz',(.9,.86,.8)); u.tor(P[:,::-1],'kigiz',.5) # tuynuk yopg'ichi yarmiga tortilgan
    z=3.0*b
    with u.joy(0,0,z+.15):
        u.eshik(1.26*b,1.84*b,0.); 
        with u.joy(0,1.84*b,.1): u.blok(1.5*b,.14,.2,'yog',.02,(1.1,.62,.50))
        P=J([[(x*b,1.9*b+y,.20+zz) for x in(-.74,-.25,.25,.74)] for y,zz in((0.,.05),(.10,.13),(.24,.10),(.40,-.16))]); u.tor(P,'gilam',m=.7) # yig'ib qo'yilgan eshik gilami
        for x in(-.55,0.,.55): u.gola((x*b,1.92*b,.27),(x*b,1.70*b,.26),.022,.035,n=4,q='gilam',uch=0)
    for e in(-1,1):
        with u.joy(e*1.0*b,.0,z+.0,e*.32): u.tor([[(-.30*b,.0,.07),(.0,.0,.10),(.30*b,.0,.06)],[(-.26*b,1.55*b,.10),(0.,1.55*b,.13),(.26*b,1.55*b,.09)]],'gilam',.95,m=.8)
    if ichi:
        for e in(-1,1): # darvozadek tug'lar
            with u.joy(e*1.9*b,0,z+.9): tug(u,3.4)
def tug(u,h=4.): # ot dumidan tug': chiviqli dasta, zarhal uch
    u.gola((0,-.3,0),(0,h,0),.035,.028,n=6,rang=(1.1,.6,.5)); u.chark([(.02,h),(.09,h+.06),(.10,h+.14),(.03,h+.22),(.05,h+.30),(.005,h+.52)],'sopol',8,(1.30,1.02,.42))
    u.chark([(.05,h-.75),(.17,h-.70),(.15,h-.35),(.07,h-.06),(.04,h)],'somon',9,(.30,.22,.18),m=.5,qir=lambda th,v:1+.18*np.sin(4*th)*(1-v))
def chodir(u,W=7.6,D=5.6,h=2.5,H=4.6): # sohibqiron chodiri: ikki ustunli qizil chodir, oldi ochiq, ichida gilam va taxt
    n,k=12,4; x=np.linspace(-1,1,n+1)
    for e in(-1,1): # tom: tizma arqondan ikki yonga osilgan
        P=J([[(v*(W/2)*(1-.16*t),h+(H-h)*t**1.25-.10*np.sin(np.pi*t)+.05*np.cos(v*2*np.pi)*t,e*(D/2)*(1-t)) for v in x[::e]] for t in np.linspace(0,1,k+1)]); u.tor(P,'qizil',(1.15,.72,.66),m=3.2); u.tor(P[:,::-1]-[0,.02,0],'adras',.55)
        nn=36; xx=np.linspace(-1,1,nn+1)[::e]; zz=e*(D/2+.03); P=J([[(v*W/2,h-.30-.09*abs(np.sin(i*np.pi/2)),zz) for i,v in enumerate(xx)],[(v*W/2,h+.03,zz) for v in xx]]); u.tor(P,'gilam',1.,m=.62); u.tor(P[:,::-1]-[0,0,e*.015],'gilam',.6,m=.62)
    for e in(-1,1): # yon uchburchaklari va devorlari
        V=J([(e*W/2,h-.02,e*D/2),(e*W/2,h-.02,-e*D/2),(e*W/2*.84,H+.05,0)]); nn_=nrm(np.cross(V[1]-V[0],V[2]-V[0])); u.soch(V,np.repeat(nn_[None],3,0),J([(0,1),(2,1),(1,0.)]),[[0,1,2]],'qizil',(1.15,.72,.66)); u.soch(V[::-1],np.repeat(-nn_[None],3,0),J([(0,1),(2,1),(1,0.)]),[[0,1,2]],'adras',.5)
    def parda(a,b_,q='adras',rang=.95):
        a,b_=J(a,float),J(b_,float); m=int(max(6,np.hypot(*(b_-a))*5)); t=np.linspace(0,1,m+1); d=nrm(b_-a); o=J([-d[1],d[0]]); bq=.05*np.sin(np.arange(m+1)*np.pi/1.5)
        P=J([[(*(a+(b_-a)*v+o*w*q_)[:1],y,(a+(b_-a)*v+o*w*q_)[1]) for v,w in zip(t,bq)] for y,q_ in((-.15,1.5),(h*.5,1.),(h,.4))]); u.tor(P,q,rang,m=2.4); u.tor(P[:,::-1],q,J(rang)*.62,m=2.4)
    w,d=W/2,D/2; parda((w,-d),(-w,-d)); parda((w,d),(w,-d)); parda((-w,-d),(-w,d)); parda((-w,d),(-w+1.1,d+.12)); parda((w-1.1,d+.12),(w,d))
    for sx in(-1,0,1): # ustunlar, tortma arqonlar, qoziqlar
        for sz in(-1,1):
            if sx or sz>0: u.gola((sx*w*(1 if sx else .30),-.3,sz*d),(sx*w*(1 if sx else .30),h+.1,sz*d),.05,.04,n=7,rang=(1.1,.62,.5)) if sx else [u.gola((q*w*.34,-.3,d),(q*w*.34,h+.1,d),.05,.04,n=7,rang=(1.1,.62,.5)) for q in(-1,1)]
            a,c=(sx*w,h,sz*d),(sx*(w+1.1)*1.0,.02,sz*(d+1.9)); u.gola(a,c,.014,n=3,q='somon',uch=0,rang=.8); u.gola((c[0],-.15,c[2]),(c[0],.28,c[2]),.035,.028,n=5)
    for e in(-1,1):
        u.gola((e*w*.84,-.3,0),(e*w*.84,H+.25,0),.07,.05,n=8,rang=(1.1,.62,.5))
        with u.joy(e*w*.84,H+.2,0): u.chark([(.04,0),(.12,.06),(.13,.16),(.04,.26),(.06,.34),(.005,.62)],'sopol',9,(1.30,1.02,.42))
    u.gola((-w*.84,H+.06,0),(w*.84,H+.06,0),.03,n=5,q='somon',uch=0)
    with u.joy(0,-.1,-.05): u.blok(W-.25,.36,D-.2,'taxta',.02,tomq='gilam',m=1.5) # o't ustidan ko'tarilgan supa
    with u.joy(0,-.1,d+1.2): u.blok(2.2,.24,2.5,'taxta',.02,tomq='gilam',m=1.3)
    with u.joy(0,.26,-1.5): u.sori(2.6,1.7)
def nayzalar(u,n=7): # nayza va qalqonlar suyab qo'yilgan soyabop
    for z in(-.5,.5): u.gola((-1.2,-.2,z),(-1.2,1.35,0),.035,n=5); u.gola((1.2,-.2,z),(1.2,1.35,0),.035,n=5)
    u.gola((-1.35,1.32,0),(1.35,1.32,0),.035,n=5)
    for k in range(n):
        x=-1.05+k*2.1/(n-1); e=1 if k%2 else -1; u.gola((x,0,e*.62),(x+rr.uniform(-.05,.05),2.35,-e*.42),.018,n=4,uch=0); 
        with u.oq((x,2.33,-e*.41),(x,2.70,-e*.57)): u.chark([(.014,0),(.045,.10),(.005,.37)],'temir',5,(2.2,2.2,2.3))
    for x in(-.65,.2,.95):
        with u.joy(x,.42,.52,0,1.25): u.chark([(.40,0),(.395,.03),(.28,.10),(.10,.15),(.085,.20),(.005,.22)],'qizil' if x<0 else 'adras',14,.8,m=.8); 
def qozon(u): # uch oyoqli o'choqda qozon, yonida o'tin
    for k in range(3): a=k/3*2*np.pi; u.gola((np.sin(a)*.62,-.05,np.cos(a)*.62),(np.sin(a)*.10,1.75,np.cos(a)*.10),.03,n=5)
    u.gola((0,1.66,0),(0,.95,0),.012,n=3,q='temir',uch=0)
    with u.joy(0,.42,0): u.chark([(.02,0),(.26,.05),(.42,.20),(.46,.38),(.49,.40),(.46,.42),(.40,.36),(.02,.34)],'temir',14,1.3)
    for k in range(6): a=k*1.05; u.gola((np.sin(a)*.5,.04,np.cos(a)*.5),(np.sin(a)*.08,.17,np.cos(a)*.08),.045,n=5,rang=.5)
    with u.joy(1.3,0,.3,.4): u.otin(1.2,.5,.55)
def lager(u): # qarorgoh jihozi bitta modelda (kod/qarorgoh.gd): markazi chodir
    chodir(u)
    for x,z,a in((-6.2,2.2,.5),(6.0,2.6,-.4)):
        with u.joy(x,0,z,a): nayzalar(u)
    for e in(-1,1):
        with u.joy(e*2.5,0,4.6): tug(u,4.2)
    with u.joy(5.2,0,6.2): qozon(u)
    for x,z,a in((-5.0,4.9,.3),(-5.9,5.3,1.1),(-5.3,5.9,.7)):
        with u.joy(x,0,z,a): u.qop(1.1)
    with u.joy(-3.4,0,-4.6,1.9): u.arava()
# ---------------- shahar devori va darvozasi
def halqa_devor(s,P,k,h,xar,burj,xit): # P: burchak nuqtalari, oxirgi oraliqda darvoza
    u=s.u; q='xgisht' if xit else 'paxsa'; tq='xgisht' if xit else 'gisht'; T0,T1=1.7,.95
    for i in range(k):
        a,b=P[i],P[(i+1)%k]; dar=i==k-1; d=b-a; L=np.hypot(*d); d=d/L; o=J([-d[1],d[0]]); o=o if o@(a+b)>0 else -o; bolak=[(0,L)] if not dar else [(0,L/2-4.6),(L/2+4.6,L)]
        for u0,u1 in bolak:
            n=max(2,int(round((u1-u0)/(3.4 if not (s.uz or usta.SIF) else 9)))+1); x=np.linspace(u0,u1,n); hh=np.full(n,h) if not xar else h*np.clip(.75+.55*np.sin(x*.9+i*2.1)*np.sin(x*.37+i)+.12*np.sin(x*3.1),.12,1.); sg=1 if d[0]*o[1]-d[1]*o[0]>0 else -1
            pf=[(1.12,-1.2),(1.08,.0),(.98,.12),(.80,.45),(.66,.80),(.60,1.)] if not s.uz else [(1.1,-1.2),(1.05,0),(.6,1.)]
            for yon in(1,-1): # tashqi va ichki yuz
                R=[]
                for j,(w,y) in enumerate(pf):
                    Y=np.full(n,y) if y<=0 else hh*y; W=T0*w*yon; c=a[None]+d[None]*x[:,None]; W=W+(yon*(-.17 if usta.SIF else -.06+.10*shov(np.c_[c[:,0],Y,c[:,1]],.55)) if not xit and not s.uz and y>0 else 0); pq=c+o*np.broadcast_to(W,(n,))[:,None]; R.append(np.c_[pq[:,0],Y,pq[:,1]])
                R=J(R); R=R[:,::-1] if sg*yon<0 else R; u.tor(R,q)
            c=a[None]+d[None]*x[:,None]; A,B=c+o*T0*.6,c-o*T0*.6; t=J([np.c_[A[:,0],hh,A[:,1]],np.c_[B[:,0],hh,B[:,1]]]); u.tor(t if sg>0 else t[:,::-1],'tom')
            if xar or s.uz: continue
            m=(a+d*(u0+u1)/2); an=np.arctan2(o[0],o[1])
            with u.joy(m[0],0,m[1],an):
                Lz=u1-u0
                if not xit: # tosh poydevor, g'isht belbog'
                    u.tor([[(-Lz/2,-1.2,2.02),(Lz/2,-1.2,2.02)],[(-Lz/2,.55,1.93),(Lz/2,.55,1.93)],[(-Lz/2,.72,1.70),(Lz/2,.72,1.70)]],'tosh',sil=0)
                with u.joy(0,h-.75,1.05): u.blok(Lz,.32,.22,tq,.02)
                with u.joy(0,h,.62): u.blok(Lz,.28,.5,tq,.02)
                for v in np.arange(-Lz/2+.65,Lz/2-.3,1.45):
                    with u.joy(v,h+.26,.62): u.kungura(1.08,1.15,.46,q,5) if not xit else u.blok(1.0,.95,.5,q,.03,tomq='xgisht')
        if xar and rr.random()<.3: continue
        hb=h*(1.28 if not xar else rr.uniform(.5,1.1)); an=np.arctan2(a[0],a[1])
        with u.joy(a[0],0,a[1],an): burj_(s,burj,hb,xar,xit)
def burj_(s,R,h,xar=0,xit=0,T=None): # dumaloq loy burj: yarim ustunlar, g'isht belbog', kungura
    u=s.u; q='xgisht' if xit else 'paxsa'; n=20 if not s.uz else 9; g=rr.random()*9
    if s.uz: u.chark([(R*1.14,-1.2),(R*1.1,0),(R*.82,h),(R*.95,h+.1),(R*.95,h+1.),(.01,h+.6)],q,n); return
    if xar: u.chark([(R*1.12,-1.),(R*1.08,.2),(R*.95,h*.55),(R*.85,h),(R*.5,h+.12),(.01,h-.3)],q,n,qir=lambda th,v:1+.06*np.sin(5*th+g+4*v)*v); return
    u.chark([(R*1.2,-1.2),(R*1.17,.6),(R*1.06,.78)],'tosh' if not xit else q,n); u.chark([(R*1.08,.6),(R*1.0,h*.35),(R*.9,h*.72),(R*.83,h-.5)],q,n*2 if not (xit or usta.SIF) else n,qir=(lambda th,v:.965+0*th if usta.SIF else 1+.045*np.abs(np.sin(th*6))-.02) if not xit else None)
    u.chark([(R*.83,h-.55),(R*.93,h-.42),(R*.93,h-.18),(R*1.0,h-.05),(R*1.0,h+.32),(R*.82,h+.34),(R*.8,h+.05),(.01,h+.02)],'gisht' if not xit else q,n)
    m=int(2*np.pi*R*.92/1.35)
    for k in range(m):
        t=k/m*2*np.pi
        with u.joy(np.sin(t)*R*.91,h+.3,np.cos(t)*R*.91,t): u.kungura(1.02,1.12,.42,q,4) if not xit else u.blok(.95,.95,.45,q,.03)
@ustma('devor')
def _(s,R,k,h,uz,xar=0.,burj=3.1):
    P=s.nuqta; xit=k==4; halqa_devor(s,P,k,h,xar,burj,xit)
def devor_nuqta(f): # devor() ichidagi burchaklar: o'sha tasodifdan oldin olinadi
    def g(s,R,k,h,uz,xar=0.,burj=3.1):
        if not s.jim: st=G['r'].bit_generator.state; t=np.linspace(0,2*np.pi,k+1)[:-1]+np.pi/k; q=R*(1+G['r'].uniform(-.05,.05,k)); q[[0,-1]]=R; s.nuqta=np.c_[np.sin(t)*q,np.cos(t)*q]; G['r'].bit_generator.state=st
        return f(s,R,k,h,uz,xar,burj)
    return g
G['devor']=devor_nuqta(G['devor'])
def guldasta(u,R,h,uz=0): # darvoza va peshtoq burchagidagi minoracha
    n=16 if not uz else 7; u.chark([(R*1.15,-.6),(R*1.12,.5),(R*1.0,.75)],'yonma' if not uz else 'gisht',n); u.chark([(R*.98,.7),(R*.9,h*.45),(R*.82,h*.8)],'bannoiy',n,m=2.4); u.chark([(R*.84,h*.8),(R*.84,h*.86)],'koshin',n,m=1.2); u.chark([(R*.82,h*.86),(R*.78,h*.955),(R*.98,h*.975),(R*1.0,h),(R*.85,h),(R*.8,h-.05),(R*.72,h+.02)],'gisht',n)
    u.chark([(R*.7,h),(R*.7,h+R*.5)],'koshin',n,m=1.1)
    with u.joy(0,h+R*.5,0): u.gumbaz(R*.78,R*1.45,n+4 if not uz else 7,qov=14,kk=.05,uz=uz)
def peshtoq(s,W,H,w,hs,ko,D,ich,uz=0,orqa=1): # ravoqli darvozaxona: eni W, balandligi H, ravog'i yarim eni w; qalinligi D (markazi z=0), ich: o'tish joyi ochiq
    u=s.u; z=D/2; nn=9 if not uz else 4
    u.ravoqli(W,H,w,hs,ko,z,D if ich else ich or D*.55,'gisht',nn,past=-.8)
    if ich: u.ravoqli(W,H,w,hs,ko,-z,0,'gisht',nn,past=-.8,ichi=0,tesk=1)
    else: u.yuz([(W/2,-.8,-z),(-W/2,-.8,-z),(-W/2,H,-z),(W/2,H,-z)],'gisht')
    for e in(-1,1): p=[(e*W/2,-.8,z),(e*W/2,-.8,-z),(e*W/2,H,-z),(e*W/2,H,z)]; u.yuz(p if e>0 else [p[1],p[0],p[3],p[2]],'gisht')
    u.yuz([(-W/2,H,z),(W/2,H,z),(W/2,H,-z),(-W/2,H,-z)],'tom')
    # hoshiyalar: koshin tasma, ravoq gardishi, yon panellar
    b=min(1.5,(W/2-w)*.36); y=z+.09
    def tasma(x0,x1,y0,y1,q,m=None,zz=y,ch=.12): 
        with u.joy((x0+x1)/2,y0,zz-ch/2): u.blok(x1-x0,y1-y0,ch,q,.0 if uz else .02,past=1,m=m)
    tasma(-W/2+.12,W/2-.12,H-.25-b,H-.25,'koshin',1.5)
    for e in(-1,1): a0,a1=sorted((e*(W/2-.12),e*(W/2-.12-b))); tasma(a0,a1,1.1,H-.25-b,'koshin',1.5); tasma(a0-.04,a1+.04,.0,1.1,'yonma',ch=.2,zz=y+.06)
    if uz: return
    x1=W/2-.12-b; pw=x1-w-.35
    for e in(-1,1):
        if pw>.5: a0,a1=sorted((e*(w+.22),e*(x1-.12))); tasma(a0,a1,1.3,hs*.55,'bannoiy',2.6,z+.05,.06); tasma(a0,a1,hs*.55+.25,hs+ko*.1,'bannoiy',2.6,z+.05,.06)
    g=J([(x,float(u.ravoq_y(x,w,hs,ko))) for x in np.r_[-np.cos(np.linspace(0,np.pi/2,nn+1)[:-1]),0,np.cos(np.linspace(0,np.pi/2,nn+1)[:-1])[::-1]]*w]); L=np.r_[[[-w,.9]],g,[[w,.9]]]
    for r0,q,zz in((.17,'gumbaz',z+.06),): # ravoq qirrasidagi firuza arqon
        for a,b_ in zip(L,L[1:]): u.gola((a[0],a[1],zz),(b_[0],b_[1],zz),r0*.6,n=6,q=q,uch=0,m=.9)
    for e in(-1,1): # ravoq yonidagi uchinchi panel
        y0,y1=hs+ko*.1+.25,H-.25-b-.25
        if pw>.5 and y1-y0>1.2: a0,a1=sorted((e*(w+.22),e*(x1-.12))); tasma(a0,a1,y0,y1,'bannoiy',2.6,z+.05,.06)
    y0,y1=hs+ko+.75,H-.25-b-.25
    if y1-y0>.45: tasma(-w-.1,w+.1,y0,y1,'gumbaz',1.3,z+.05,.06); tasma(-w+.1,w-.1,y0+.16,y1-.16,'koshin',max(.5,(y1-y0-.32)),z+.10,.06) # ravoq ustidagi tasma
    # ravoq ustidagi uchburchaklar (koshin) 
    tp=min(H-.25-b-.2,hs+ko+.55); x=np.linspace(-w-.1,w+.1,2*nn+1); yy=J([float(u.ravoq_y(min(abs(v),w),w,hs,ko)) for v in x])+.18; yy=np.minimum(yy,tp-.02); u.tor(J([np.c_[x,yy,np.full(len(x),z+.035)],np.c_[x,np.full(len(x),tp),np.full(len(x),z+.035)]]),'koshin',N=np.broadcast_to([0,0,1.],(2,len(x),3)),uv=J([[(v/1.2+9,-t/1.2+9) for v,t in zip(x,Y)] for Y in(yy,np.full(len(x),tp))]))
@ustma('darvoza')
def _(s,m,uz,katta): 
    x,z=m; b=1. if katta else .82; darvozaxona(s,x,z,b)
def darvozaxona(s,x,z,b,qurol=0):
    u=s.u; H=13.*b; w=3.95*b
    with u.joy(x,0,z):
        peshtoq(s,14.8*b,H,w,6.4*b,2.9*b,5.4*b,1,s.uz)
        for q in(-1,1):
            with u.joy(q*8.*b,0,.6): guldasta(u,2.2*b,H*1.1,s.uz)
        if s.uz: u.yuz([(-w,0,-1.4*b),(w,0,-1.4*b),(w,9.4*b,-1.4*b),(-w,9.4*b,-1.4*b)],'taxta'); return
        for e in np.arange(-5.4*b,5.5*b,1.35):
            for zz,a in((2.35*b,0),(-2.35*b,np.pi)):
                with u.joy(e,H,zz,a): u.kungura(1.05,1.15,.42,'gisht',5)
# ---------------- jome masjid
def masjid(s,x,z,W,D,h,pH,uz,min_=(14.,7.),mH=27.,R=5.2): # tanasi W x D, balandligi h; peshtoq pH; gumbaz R; minora
    u=s.u
    with u.joy(x,0,z):
        for k in range(4): # g'isht devor, tokchalar bilan
            A,B=(W,D) if k%2==0 else (D,W)
            with u.joy(a=k*np.pi/2):
                u.yuz([(-A/2,-.6,B/2),(A/2,-.6,B/2),(A/2,h,B/2),(-A/2,h,B/2)],'gisht')
                if uz: continue
                u.tor([[(-A/2-.12,-.6,B/2+.12),(A/2+.12,-.6,B/2+.12)],[(-A/2-.1,.9,B/2+.1),(A/2+.1,.9,B/2+.1)],[(-A/2,1.,B/2),(A/2,1.,B/2)]],'yonma',sil=0)
                with u.joy(0,h-.95,B/2+.02): u.blok(A+.1,.62,.14,'koshin',.02,past=1,m=1.2)
                with u.joy(0,h-.22,B/2-.1): u.blok(A+.5,.24,.5,'gisht',.03,past=1)
                n=int(A/3.6)
                for j in range(n): # ravoqli panel
                    xx=(j-(n-1)/2)*A/n
                    if k==0 and abs(xx)<5.6: continue
                    with u.joy(xx,1.2,B/2+.16): 
                        u.ravoqli(A/n-.35,h-2.5,min(1.1,A/n/2-.4),h*.38,.95,0,.14,'gisht',5,ichi=1); 
                        with u.joy(0,0,-.13): 
                            u.yuz([(-1.1,0,0),(1.1,0,0),(1.1,h*.38+.9,0),(-1.1,h*.38+.9,0)],'bannoiy',m=2.2)
                        with u.joy(0,h*.16,-.12),usta.sodda(): u.deraza(.9,1.3)
        u.yuz([(-W/2,h,D/2),(W/2,h,D/2),(W/2,h,-D/2),(-W/2,h,-D/2)],'tom')
        with u.joy(0,0,D/2+.6): # peshtoq: chuqur ravoq ichida eshik
            Wp=W*.5+.6; w=Wp*.29; peshtoq(s,Wp,pH,w,pH*.5,pH*.22,3.2,0,uz); 
            for e in(-1,1):
                with u.joy(e*(Wp/2+.25),0,1.3): guldasta(u,.62,pH*1.04,uz)
            zi=1.6-3.2*.55
            with u.joy(0,0,zi): 
                u.yuz([(-w,-.2,0),(w,-.2,0),(w,pH*.75,0),(-w,pH*.75,0)],'bannoiy',m=2.6)
                if not uz:
                    with u.joy(0,0,.03): u.eshik(1.9,3.,0.); u.t[1]+=3.5; u.deraza(1.3,1.5); 
        z0=-1.; n=30 if not uz else 10; y=h+R*.68
        with u.joy(0,0,z0):
            u.chark([(R*1.04,h-.1),(R*1.04,h+.5),(R*.98,h+.55)],'gisht',n); u.chark([(R*.98,h+.55),(R*.98,h+.55+R*.33)],'bannoiy',n,m=2.6); u.chark([(R*.985,h+.55+R*.33),(R*.985,y-.12)],'koshin',n,m=1.5); u.chark([(R*.98,y-.12),(R*1.06,y),(R*1.06,y+.12),(R*.9,y+.14)],'gisht',n)
            with u.joy(0,y+.12,0): u.gumbaz(R*1.03,R*1.85,48 if not uz else 12,qov=32,kk=.04,uz=uz)
        with u.joy(*[min_[0],0,min_[1]]): minora(u,2.1,mH,uz)
def minora(u,R,H,uz): # pishiq g'isht minora: bannoiy tasmalar, muqarnasli qafasa, chirog'xona
    n=18 if not uz else 7; q=[(R*1.2,-.6),(R*1.15,.9),(R*1.0,1.1)]; u.chark(q,'yonma' if not uz else 'gisht',n); h=H*.78; r=lambda y:R*(1-.38*y/h); Y=np.r_[1.1,h*.2,h*.27,h*.5,h*.58,h*.8,h*.86,h]
    for i,(a,b) in enumerate(zip(Y,Y[1:])): u.chark([(r(a),a),(r(b),b)],('gisht','koshin','bannoiy','koshin','bannoiy','koshin','gisht')[i],n,m=(None,1.2,2.4,1.2,2.4,1.2,None)[i])
    k=r(h); u.chark([(k,h),(k*1.12,h+.25),(k*1.12,h+.4),(k*1.32,h+.65),(k*1.32,h+.85),(k*1.52,h+1.05),(k*1.52,h+1.35),(k*1.3,h+1.36),(k*1.28,h+1.1),(.01,h+1.1)],'gisht',n)
    if uz: u.chark([(k*.9,h+1.),(k*.9,H*.9)],'gisht',n)
    else:
        for i in range(8): t=i/8*2*np.pi; u.gola((np.sin(t)*k*.95,h+1.1,np.cos(t)*k*.95),(np.sin(t)*k*.95,H*.905,np.cos(t)*k*.95),.14,n=6,q='gisht',uch=0)
        u.chark([(k*.45,h+1.),(k*.45,H*.9)],'gisht',8)
    u.chark([(k*1.1,H*.9),(k*1.2,H*.905),(k*1.2,H*.925),(k*.95,H*.93)],'koshin',n,m=1.); u.t=u.t.copy(); y0=u.t.copy(); u.t=u.t+J([0,H*.93,0]); u.gumbaz(k*.95,H*.09,n if not uz else 7,qov=12,uz=uz); u.t=y0
# ---------------- Xitoy
@ustma('tomx')
def _(s,x,z,w,d,h,y,uz,a=0.,ov=1.5): # egma sopol tom, qirralari g'o'lali, to'sin uchlari
    if s.yop(x,z): return
    u=s.u; hw,hd=w/2+ov,d/2+ov; rx=max(hw-hd,.12*w); T=(0,.14,.32,.6,1.) if not usta.SIF else (0,.2,.5,1.); k=8 if not usta.SIF else 4
    def f(t,j,v): A,B=hw+(rx-hw)*t,hd*(1-t)+.12*t; X_,Z_=[(v*A,B),(A,-v*B),(-v*A,-B),(-A,v*B)][j]; return (X_,h*(.35*t+.65*t**2)+(.09*w**.5+.35)*abs(v)**3*(1-t)**2,Z_)
    with u.joy(x,y,z,a):
        v=np.linspace(-1,1,k+1)
        for j in range(4):
            P=J([[f(t,j,b) for b in v] for t in T]); u.tor(P,'cherep'); u.tor((P[:4 if not usta.SIF else 3]-[0,.16,0])[:,::-1],'qizil',.55); u.tor(J([P[0]-[0,.17,0],P[0]]),'cherep',.8)
            c=J([f(t,j,1.) for t in T])
            for p,q in zip(c,c[1:]): u.gola(p+[0,.07,0],q+[0,.07,0],.15,n=6,q='cherep',uch=0,rang=.8,m=1.4)
            n=max(3,int((hw if j%2==0 else hd)*2/(.75 if not usta.SIF else 1.3))); D=(hd,hw)[j%2]; W=(hw,hd)[j%2]
            with u.joy(a=(0,np.pi/2,np.pi,-np.pi/2)[j]):
                for g in np.linspace(-W+ov*.8,W-ov*.8,n): u.gola((g,.02,D-ov-.1),(g,.0,D-.18),.05,n=5,uch=2,q='yog',rang=(1.2,.62,.45))
        with u.joy(0,h-.1,0): u.blok(2*rx+.5,.42,.36,'cherep',.05,.75)
        for e in(-1,1):
            with u.joy(e*(rx+.12),h-.1,0): u.blok(.32,.95,.3,'cherep',.08,.7); u.t=u.t+u.R@J([e*.12,.8,0]); u.blok(.5,.22,.22,'cherep',.06,.7)
@ustma('saroy')
def _(s,x,z,w,d,h,qav,uz,a=0.,y=0.,i=18): # supa, qizil ustunlar, panjarali eshik-derazalar, qavat-qavat tom
    if s.yop(x,z): return
    u=s.u
    for k in range(qav):
        with u.joy(x,y,z,a):
            if k==0 and y<.1:
                u.poydevor(w+.8,d+.8,.32,-.6 if y<.1 else -.1,'xgisht'); u.yuz([(-w/2-.4,.34,d/2+.4),(w/2+.4,.34,d/2+.4),(w/2+.4,.34,-d/2-.4),(-w/2-.4,.34,-d/2-.4)],'xgisht')
            for j in range(4):
                W,D=(w,d) if j%2==0 else (d,w); n=max(2,int(round(W/2.1)))
                with u.joy(a=j*np.pi/2):
                    q={17:'xgisht',19:'qizil'}.get(i,'loy'); old=j==0 or i==18; u.yuz([(-W/2+.08,0,D/2-.08),(W/2-.08,0,D/2-.08),(W/2-.08,h,D/2-.08),(-W/2+.08,h,D/2-.08)],q if not old else 'qizil',rang=1. if not old else .9)
                    if i==18 or j==0:
                        for v in np.linspace(-W/2+.12,W/2-.12,n+1): u.gola((v,.0,D/2+.02),(v,h,D/2+.02),.13,n=9,q='qizil',uch=0); 
                        for v in range(n):
                            c=(v-(n-1)/2)*(W-.24)/n; b=(W-.24)/n-.34
                            with u.joy(c,0,D/2-.05):
                                if old and j==0 and abs(c)<b*.6+.1: 
                                    with u.joy(0,.1,0): u.eshik(min(b,1.7),2.2,0,'panjara')
                                else:
                                    with u.joy(0,.95,0): u.deraza(b,h*.42,k=J([1.25,.62,.48]))
                    with u.joy(0,h-.34,D/2+.02): u.blok(W+.1,.24,.2,'koshin' if i==18 else 'qizil',.02,(.8,1.,.9) if i==18 else 1.,past=1,m=1.1)
                    for v in np.arange(-W/2+.35,W/2-.2,.9 if not usta.SIF else 2.): 
                        with u.joy(v,h-.12,D/2+.18): u.blok(.2,.2,.5,'qizil',.02,(.55,1.3,1.35),past=1)
        y+=h; b=k==qav-1; G['tomx'](s,x,z,w,d,min(w,d)*(.42 if b else .16),y-.15,uz,a); y+=0 if b else min(w,d)*.10; w*=.82; d*=.82
# ---------------- hovli buyumlari
def oddiy(nom,f):
    @ustma(nom)
    def _(s,x,z,*a,**k):
        if s.yop(x,z): return
        with s.u.joy(x,0,z): f(s.u,*a,**k)
oddiy('kuza',lambda u,b=1.:u.kuza(b)); oddiy('dor',lambda u,w:u.dor(w)); oddiy('tandir',lambda u:u.tandir()); oddiy('quduq',lambda u,uz:u.quduq())
oddiy('sori',lambda u,uz:[u.sori(),ishkom(u,3.6,3.2,2.5)]); oddiy('xirmon',lambda u,b,uz=0:u.xirmon(b) if not uz else u.chark([(1.5*b,-.4),(1.74*b,.7*b),(1.05*b,2.2*b),(.02,3.*b)],'somon',7))
@ustma('chorpoya')
def _(s,x,z,a):
    with s.u.joy(x,0,z,a): s.u.chorpoya()
@ustma('otin')
def _(s,x,z,a,w=2.2):
    with s.u.joy(x,0,z,a): s.u.otin(w,.75,1.05)
@ustma('yog')
def _(s,a,b,w,i=5): s.u.gola(a,b,w*.52,w*.46,n=7 if w>.1 else 5)
@ustma('soyabon')
def _(s,x,z,w,d,h,i=20,uz=0):
    with s.u.joy(x,0,z):
        if i==22:
            for p in(-1,1):
                for q in(-1,1): s.u.gola((p*w/2,-.6,q*d/2),(p*w/2,h+(.02 if q>0 else .42),q*d/2),.065,.055,n=7)
            s.u.soyabon(w+.7,d,h,['adras','boz','adras'][rr.integers(3)],old=d/2+.45,orqa=-d/2-.35,rang=J([[1,1,1],[.95,.62,.5],[.62,.72,.85],[1,.92,.7]][rr.integers(4)]) if 0 else 1.)
        else: ishkom(s.u,w,d,h,somon=1)
def ishkom(u,w,d,h,somon=0): # xoda ustunlar ustida qamish bostirma yoki tok ishkomi
    for p in(-1,1):
        for q in(-1,1): u.gola((p*w/2,-.6,q*d/2),(p*w/2+rr.uniform(-.05,.05),h+.05,q*d/2),.075,.06,n=7)
        u.gola((p*w/2,h+.05,-d/2-.35),(p*w/2,h+.05,d/2+.35),.06,n=6)
    for x in np.linspace(-w/2-.3,w/2+.3,int(w/.5)): u.gola((x,h+.14,-d/2-.4),(x+rr.uniform(-.08,.08),h+.14,d/2+.4),.032,n=5)
    n=6; v=np.linspace(-1,1,n+1); y=lambda a,b:h+.2+.05*np.sin(a*4+1)*np.sin(b*3); D=d/2+.35; W=w/2+.35; P=J([[(a*W,y(a,b),-b*D+.05*np.sin(a*9)) for a in v] for b in(-1,-.3,.3,1)]); u.tor(P,'somon',.95); u.tor(P[:,::-1]-[0,.05,0],'somon',.7); u.tor(J([P[0]-[0,.06,0],P[0]]),'somon',.85); u.tor(J([P[-1]-[0,.06,0],P[-1]])[:,::-1],'somon',.85)
@ustma('hovdevor')
def _(s,uz,i=0,h=1.9,tom=3):
    u=s.u; q='paxsa' if i==0 else 'xgisht'; k=dict(q=q,nois=.05 if i==0 else 0,qad=1.5 if i==0 else 6)
    for a,b in(((-8.9,-8.),(-8.9,8.)),((8.9,-8.),(8.9,8.)),((-9.,-7.9),(9.,-7.9)),((-8.9,7.9),(-1.65,7.9)),((2.85,7.9),(8.9,7.9))): u.paxsa(a,b,h,**k)
    if i!=0: # sopol qalpoq
        for a,b in(((-8.9,-8.2),(-8.9,8.2)),((8.9,-8.2),(8.9,8.2)),((-9.2,-7.9),(9.2,-7.9)),((-9.2,7.9),(-1.65,7.9)),((2.85,7.9),(9.2,7.9))):
            a,b=J(a),J(b); d=nrm(b-a); o=J([-d[1],d[0]]); L=np.hypot(*(b-a)); f=lambda t,w,y:(a[0]+d[0]*t+o[0]*w,h+y,a[1]+d[1]*t+o[1]*w)
            for e in(-1,1): t=[(0,L),(L,0)][e<0] if 0 else ((0,L) if e>0 else (L,0)); u.yuz([f(t[0],e*.45,-.06),f(t[1],e*.45,-.06),f(t[1],0,.28),f(t[0],0,.28)],'cherep')
            u.gola(f(0,0,.3),f(L,0,.3),.09,n=6,q='cherep',rang=.75)
    for e in(-8.95,8.95):
        for z in(-7.95,7.95):
            with u.joy(e,0,z): u.chark([(.42,-1.2),(.4,0),(.33,h*.8),(.27,h+.12),(.1,h+.22),(.01,h+.22)],q,9)
    for e in(-1.75,2.95):
        with u.joy(e,-.8,7.9): u.blok(.62,h+1.65,.72,q,.09 if i==0 else .03,tomq='tom' if i==0 else None)
    for zz in(7.66,7.9,8.14): u.gola((-2.1,h+.86,zz),(3.3,h+.86,zz),.095,n=7)
    with u.joy(.6,h+.94,7.9): u.blok(5.1,.14,1.15,'somon' if i==0 else 'cherep',.0,past=1); 
    if i==0:
        with u.joy(.6,h+1.06,7.9): u.blok(5.0,.12,1.05,'tom',.05)
    for x,a in((-1.42,.18),(2.62,-.22)): # ochiq tabaqalar
        with u.joy(x,0,7.95,a): 
            with u.joy(0,.06,.92): u.blok(.07,2.05,1.72,'taxta',.01,buk=0)
            for y in(.35,1.65):
                with u.joy(.05 if x<0 else -.05,y,.92): u.blok(.05,.13,1.7,'yog',.01,.85)
@ustma('panjara')
def _(s,x,z,w,d,uz,i=0,h=1.5):
    q='paxsa' if i==0 else 'xgisht'; k=dict(q=q,nois=.05 if i==0 else 0,qad=1.6 if i==0 else 6)
    for a,b in(((x-w/2,z-d/2),(x-w/2,z+d/2)),((x+w/2,z-d/2),(x+w/2,z+d/2)),((x-w/2,z-d/2),(x+w/2,z-d/2)),((x-w/2,z+d/2),(x-w*.1,z+d/2))): s.u.paxsa(a,b,h,**k)
# ================= yig'ish
DARVOZA=dict(shahar=(47.44,3.95),qala=(30.35,3.24),xitoy=(41.23,4.4)) # kod/dunyo.gd ESHIK: z va yarim eni
def ochiqmi(nom,s): # darvoza yo'lini hech narsa to'smasin: tabaqalari alohida model
    if nom not in DARVOZA: return
    z,w=DARVOZA[nom]
    for l in s.u.L:
        T=l[0][l[3]]; a,b=T.min(1),T.max(1); k=(a[:,0]<w*.8)&(b[:,0]>-w*.8)&(a[:,1]<4)&(b[:,1]>1)&(a[:,2]<z+2.5)&(b[:,2]>z-2.5); assert not k.any(),f'{nom}: darvoza yo\'li to\'silgan {T[k][0].round(2).tolist()}'
def meros(nom,quruvchi,seed,ao=1.,lod=1,**k):
    if not ker(nom): return
    for uz,sf,qo in((0,0,''),(0,1,'_orta'),(1,1,'_uzoq'))[{0:slice(1),1:slice(3),2:slice(0,3,2),3:slice(2)}[lod]]: # 0: faqat o'zi, 2: o'rtasiz, 3: uzoqsiz
        usta.SIF=sf*2; urug(sum(map(ord,nom))); s=quruvchi(uz); usta.SIF=0; uz or ochiqmi(nom,s); yoz(nom+qo,s.u if hasattr(s,'u') else s,**(dict(namuna=24) if uz else {}),**k)
def yangi(uz): s=Q(); s.uz=uz; return s
def bilan(f,seed,*a): # G ichidagi quruvchi o'zi Q() yaratadi
    def g(uz):
        G['r']=np.random.default_rng(seed); s0=G['Q']; ol_=[]
        class Q2(Q):
            def __init__(s): super().__init__(); s.uz=uz; ol_.append(s)
        G['Q']=Q2
        try: s=G[f](*a,uz)
        finally: G['Q']=s0
        return s
    return g
def shahar_(tur):
    def g(uz):
        s0=G['Q']
        class Q2(Q):
            def __init__(s):
                super().__init__(); s.uz=uz; s.fasadli=1
                if tur=='xitoy': s.sodda=lambda x,z:not(abs(x)<14 and -28<z<-6 or z>38 and abs(x)<22)
                if tur=='shahar': s.chek=lambda x,z:np.hypot(x+13,z+16)<17.2
        G['Q']=Q2
        try: s=G['shahar'](tur,uz)
        finally: G['Q']=s0
        s.chek=None
        if tur=='shahar': masjid(s,-13,-16,20,16,7,12.5,uz)
        if not uz and tur in ICH: derazalar(s,tur)
        return s
    return g
def derazalar(s,tur): # qal'a ichidagi uylarga uzoqdan ko'rinadigan eshik-derazalar (yaqinda ustiga fasad modeli tushadi)
    for b in ICH[tur]['by']:
        if not b[0].startswith('fasad') or b[0]=='fasadx': continue
        with s.u.joy(b[1],b[4] if len(b)>4 else 0.,b[2],b[3]):
            for x,y,w,h,q in {'fasad0':((0,0,1.25,2.15,'oyma'),(-1.65,1.25,.85,1.05,'panjara'),(1.65,1.25,.85,1.05,'panjara')),'fasad1':((-.7,0,1.25,2.15,'oyma'),(1.3,1.25,.85,1.05,'panjara')),'fasad2':((.8,0,1.5,2.35,'oyma'),(-1.2,1.1,1.5,1.3,'panjara'))}.get(b[0],((-1.45,1.45,.8,.95,'panjara'),(1.45,1.45,.8,.95,'panjara'))): s.u.yuz([(x-w/2,y,.012),(x+w/2,y,.012),(x+w/2,y+h,.012),(x-w/2,y+h,.012)],q,rang=.9)
# ================= qamal
HD=7.5
def tekis(uz): s=yangi(uz); return s
def bolakq(hol,x_=0): # 14 m devor bo'lagi: tashqarisi +z, usti HD da yo'lak; hol 0 butun, 1 shikastlangan, 2 yorilgan
    def g(uz):
        s=yangi(uz); u=s.u; q='xgisht' if x_ else 'paxsa'; n=29 if hol else 15; x=np.linspace(-7,7,n); h=np.full(n,HD); xo=np.linspace(-7,7,15); ho=np.full(15,HD)
        if hol==1: ho[3:12]-=[.5,1.3,.9,2.1,1.5,2.4,1.1,.6,.3]
        if hol==2: ho[2:13]=[6.4,4.2,1.9,.7,.2,.1,.2,.5,1.6,3.9,5.8]
        h=np.interp(x,xo,ho); buz=h<HD-.01; h=np.where(buz,np.clip(h+.32*shov(np.c_[x,x*0,x*0],3.1),.05,HD-.05),h); ch=np.clip((7-np.abs(x))/1.5,0,1)
        ys=[-1.2,0,.12,.3,.5,.7,.86,1.]
        for yon in(1,-1):
            R=[]
            for y in ys:
                Y=np.full(n,y) if y<=0 else h*y; W=2.3-.6*np.maximum(Y,0)/HD; sh=shov(np.c_[x,Y,x*0+yon*3],.9)*(.10 if not x_ else .0)+(shov(np.c_[x,Y,x*0+yon],2.6)*.28*buz*(y>.3) if hol else 0); R.append(np.stack([x,Y,yon*(W-.06*ch+sh*ch)],-1))
            R=J(R); u.tor(R if yon>0 else R[:,::-1],q)
            if yon>0: A=R[-1]
            else: B=R[-1]
        M=(A+B)/2; M[:,1]+=np.where(buz,.22*shov(M,2.),0); but=~buz
        for lo,hi,qq in [(0,n,q)]:
            i0=0
            while i0<n-1:
                j=i0+1; f=but[i0] and but[i0+1]
                while j<n-1 and (but[j] and but[j+1])==f: j+=1
                u.tor(J([A[i0:j+1],M[i0:j+1],B[i0:j+1]]),('tom' if not x_ else 'xgisht') if f else q,1. if f else .92); i0=j
        for k in range(14): # yo'lak chetidagi g'isht pastak devor va kunguralar
            a,b=xo[k],xo[k+1]
            if ho[k]<HD or ho[k+1]<HD: continue
            with u.joy((a+b)/2,HD,1.45): 
                u.blok(1.,.62,.46,'gisht' if not x_ else q,.0)
                if k%2==0: 
                    with u.joy(0,.6,0): (u.kungura(.94,1.0,.44,q,5) if not x_ else u.blok(.92,.95,.46,q,.04))
            with u.joy((a+b)/2,HD-.75,1.62): u.blok(1.,.3,.26,'gisht' if not x_ else q,.02,past=1)
        for k in(-1,1): # tashqi yarim ustunlar (qo'rg'on qovurg'asi)
            if not x_ and hol<2: u.gola((k*3.5,-.4,2.28),(k*3.5,min(HD-.8,float(np.interp(k*3.5,x,h))-.1),1.66),.46,.36,n=10,q='paxsa',uch=2)
        if not x_:
            for a,b in(((-7,7),) if hol<2 else ((-7,-3.6),(3.9,7))): u.tor([[(a,-1.2,2.52),(b,-1.2,2.52)],[(a,.5,2.4),(b,.5,2.4)],[(a,.68,2.12),(b,.68,2.12)]],'tosh',sil=0)
        if hol: # to'kilgan bo'laklar va tuproq uyumi
            m=26 if hol==2 else 9; 
            for k in range(m): 
                g_=abs(rr.normal())*2.4; b=rr.uniform(.16,.62)*(1.2-min(g_,5)*.12); X_=rr.normal()*(2.9 if hol==2 else 2.4); z=(1 if rr.random()<(.55 if hol==2 else .9) else -1)*(1.2+g_ if hol==2 else 2.4+abs(rr.normal())*1.1); u.tosh_((X_,max(.02,.35-g_*.12) if hol==2 else .08,z),(b,b*.62,b*.8),q if rr.random()<.6 else 'gisht' if not x_ else q)
            if hol==2: gx,gz=np.meshgrid(np.linspace(-5,5,11),np.linspace(5.4,-5.4,11)); gy=.42*np.exp(-(gx/3.)**2-(gz/2.9)**2)*(1+.5*shov(np.stack([gx,gx*0,gz],-1),1.4))-.10-.12*(np.abs(gx)>4.5)-.12*(np.abs(gz)>4.9); u.tor(np.stack([gx,gy,gz],-1),'tom',.95)
        return s
    return g
def qburj(uz):
    s=yangi(uz); u=s.u; R=3.2; n=20; g=1.7
    with u.joy(0,0,1.6):
        u.chark([(R*1.2,-1.2),(R*1.17,.6),(R*1.06,.78)],'tosh',n); u.chark([(R*1.08,.6),(R*1.0,HD*.35),(R*.92,HD*.72),(R*.86,HD-.5)],'paxsa',n*2,qir=lambda th,v:1+.045*np.abs(np.sin(th*6))-.02)
        u.chark([(R*.86,HD-.55),(R*.95,HD-.42),(R*.95,HD-.04),(R*.92,HD),(.01,HD+.01)],'gisht',n)
        for a in np.linspace(-1.45,1.45,8):
            with u.joy(np.sin(a)*2.72,HD,np.cos(a)*2.72,a): 
                with u.joy(): u.blok(1.1,.5,.46,'gisht',.03)
                with u.joy(0,.46,0): u.kungura(.9,1.05,.42,'paxsa',5)
    return s
def qdarvoza(uz): s=yangi(uz); darvozaxona(s,0,0,.82); return s
def tabaqa(uz,qiz=0): # darvoza tabaqasi: o'qi x=0, uchi x=3.24; usti ravoq bo'ylab
    s=yangi(uz); u=s.u; W=3.24; n=9; x=np.linspace(.03,W-.02,n); top=J([float(u.ravoq_y(W-v,W,5.25,2.38)) for v in x])-.05 if not qiz else np.full(n,7.6); q='taxta' if not qiz else 'qizil'; o=np.zeros(n)
    for z,sg in((.09,1),(-.09,-1)): 
        P=J([np.c_[x,o,o+z],np.c_[x,top,o+z]]); uv=J([[(v/OL(q),-y/OL(q)) for v,y in zip(x,Y)] for Y in(o,top)]); uv=uv[...,::-1] if q=='taxta' else uv; u.tor(P if sg>0 else P[:,::-1],q,.9,N=np.broadcast_to([0,0,float(sg)],(2,n,3)),uv=uv if sg>0 else uv[:,::-1])
    u.tor(J([np.c_[x,top,o+.09],np.c_[x,top,o-.09]]),q,.8); u.yuz([(x[-1],0,.09),(x[-1],0,-.09),(x[-1],top[-1],-.09),(x[-1],top[-1],.09)],q,rang=.8); u.yuz([(x[0],0,-.09),(x[0],0,.09),(x[0],top[0],.09),(x[0],top[0],-.09)],q,rang=.8)
    for z,zz in((.12,1),(-.12,-1)):
        for y in((.5,2.6,4.7) if not qiz else ()): # temir belbog'lar, mixlari
            with u.joy(W/2,y,z): u.blok(W-.1,.24,.05,'temir',.012,(1.1,1.05,1.),past=1)
            for v in np.arange(.25,W,.4): 
                with u.joy(v,y+.12,z+.03*zz,0,zz*np.pi/2): u.chark([(.06,0),(.045,.035),(.01,.05)],'temir',6,1.4)
        if qiz:
            for y in np.arange(.7,7.4,.95):
                for v in np.arange(.4,3.1,.55):
                    with u.joy(v,y,z-.03*zz,0,zz*np.pi/2): u.chark([(.10,0),(.09,.05),(.05,.09),(.01,.10)],'temir',7,(2.4,1.9,1.0))
        else:
            for y0,y1 in((.9,2.4),(3.,4.5)): u.yuz([(.3,y0,z*.98),(W-.3,y0,z*.98),(W-.3,y1,z*.98),(.3,y1,z*.98)] if zz>0 else [(W-.3,y0,z*.98),(.3,y0,z*.98),(.3,y1,z*.98),(W-.3,y1,z*.98)],'oyma',m=1.32)
        with u.joy(W-.4,3.55 if qiz else 2.95,z+.05*zz,0 if zz>0 else np.pi): u.halqa(.17,.028,12,5)
    return s
OL=lambda q:usta.OLCH[q]
def qzina(q):
    def g(uz):
        s=yangi(uz); u=s.u
        for k in range(20):
            H=HD*(1-k/20)
            with u.joy(.25+k*.5): u.blok(.5,H-.1,1.84,q,0); 
            with u.joy(.27+k*.5,H-.1): u.blok(.56,.1,1.94,'yonma' if q=='paxsa' else q,.02,past=1)
        return s
    return g
def manjaniq(uz): # og'ir toshotar romi: o'q (0,5.2,0), yelkasi alohida model
    s=yangi(uz); u=s.u; k=lambda:rr.uniform(.85,1.1)
    for q in(-1,1):
        a,b=(q*1.5,.25,-3.2),(q*1.5,.25,3.6); u.bar(a,b,.40,.36,rang=k()); [u.tasma_(a,b,t,.4) for t in(.03,.5,.97)]
        for z in(-2.4,2.4):
            a,b=(q*1.5,.35,z),(q*1.2,5.05,z*.06); u.bar(a,b,.32,.28,rang=k()); u.arqon(a,b,.04,.2,5); u.arqon(a,b,.93,.2,5); u.tasma_(a,b,.5,.32)
        u.bar((q*1.35,2.5,-1.55),(q*1.35,2.5,1.55),.22,rang=k()); u.bar((q*1.43,1.2,-2.1),(q*1.43,1.2,2.1),.18,rang=k()); u.bar((q*2.6,.2,0),(q*1.28,4.3,0),.22,rang=k()); u.arqon((q*2.6,.2,0),(q*1.28,4.3,0),.95,.15,4)
        u.bar((q*1.52,.45,-1.9),(q*1.36,2.45,-.2),.14,rang=k()); u.bar((q*1.52,.45,1.9),(q*1.36,2.45,.2),.14,rang=k())
        with u.joy(q*1.2,4.98,0): u.blok(.36,.52,.6,'yog',.04,past=1); 
        with u.joy(q*1.2,5.36,0): u.blok(.42,.1,.68,'temir',.015,past=1)
        with u.joy(q*1.5,.0,-3.0): u.blok(.7,.14,.6,'yog',.02,.8)
    for z in(-3.,0,3.2): W=2.7 if z==0 else 1.75; u.bar((-W,.2,z),(W,.2,z),.32,rang=k())
    u.gola((-1.62,5.2,0),(1.62,5.2,0),.15,n=12,rang=.95,m=.8); [u.chark([(0,0)]*2,'temir') if 0 else u.tasma_((-1.62,5.2,0),(1.62,5.2,0),t,.27,.07) for t in(.03,.97,.36,.64)]
    # chig'iriq: arqon o'ralgan baraban va dastalari
    a,b=(-1.72,1.15,2.75),(1.72,1.15,2.75); u.gola(a,b,.15,n=12,m=.8); 
    for q in(-1,1): u.bar((q*1.5,.4,2.75),(q*1.5,1.4,2.75),.2,.3); [u.gola((q*1.66,1.15+np.sin(t)*.62,2.75+np.cos(t)*.62),(q*1.66,1.15-np.sin(t)*.62,2.75-np.cos(t)*.62),.035,n=6) for t in(.3,1.35,2.4)]
    with u.oq(a,b) as L: u.chark([(.16,1.25),(.24,1.3),(.25,1.5),(.24,2.1),(.16,2.16)],'somon',12,.72,m=.4)
    # tosh nov va zaxira toshlar
    for x in(-.42,0,.42): u.bar((x,.42,-1.4),(x,.42,3.4),.4,.06,'taxta',k())
    for q in(-1,1): u.bar((q*.66,.52,-1.4),(q*.66,.52,3.4),.07,.2,'yog')
    for x,z,R in((-1.05,1.1,.26),(-1.0,.5,.22),(-1.06,-.15,.25),(1.03,.9,.24),(1.05,.3,.27),(-1.03,.78,.2)): u.tosh_((x,.32+R*.4,z),(R,R*.95,R),'yonma')
    return s
def yelka(uz): # yelka: o'qi 0 da, yuk -z, palaxmon +z
    s=yangi(uz); u=s.u; a,b,c=(0,0,-1.95),(0,0,3.),(0,0,6.95); u.bar(a,b,.36,.40,rang=.95); 
    for q in(-1,1): u.bar((q*.21,-.02,-1.2),(q*.17,-.02,2.4),.12,.3,rang=1.05)
    with u.oq(b,c) as L: 
        P=J([[(sx*w,y,sz*w) for sx,sz in((-1,1),(1,1),(1,-1),(-1,-1),(-1,1))] for y,w in((-.3,.15),(L*.5,.12),(L,.085))]); [u.tor(P[:,k:k+2],'yog',buk=1) for k in range(4)]; u.yuz([P[-1][0],P[-1][1],P[-1][2],P[-1][3]],'yog')
    for t in(-1.4,-.5,.55,1.4,2.3): u.arqon((0,0,t-.5),(0,0,t+.5),.5,.30 if t<2 else .26,5)
    for z,w in((0,.5),(-1.9,.42),(2.85,.36),(5.,.27),(6.8,.2)): u.tasma_((0,0,z-.5),(0,0,z+.5),.5,w,.12)
    for q in(-1,1): u.bar((q*.72,-.62,-1.9),(q*.10,.12,-1.9),.14,.2,'temir',1.1); u.bar((q*.72,-.62,-2.4),(q*.72,-.62,-1.4),.1,.1,'temir')
    # yuk qutisi: taxta, temir burchaklar, ichida tosh
    with u.joy(0,-2.,-1.9):
        for k_ in range(4):
            W,D=(1.9,1.5) if k_%2==0 else (1.5,1.9)
            with u.joy(a=k_*np.pi/2):
                for j in range(5): 
                    with u.joy(0,.02+j*.27,D/2-.04): u.blok(W-.04,.255,.08,'taxta',.012,rr.uniform(.8,1.1),buk=1,past=1)
                for e in(-1,1):
                    with u.joy(e*(W/2-.05),-.03,D/2+.01): u.blok(.13,1.46,.06,'temir',.01,past=1)
        u.blok(1.84,.08,1.44,'taxta',.01,.8,past=1); u.yuz([(-.9,1.18,.7),(.9,1.18,.7),(.9,1.18,-.7),(-.9,1.18,-.7)],'tosh',rang=.7)
        for x in(-.62,-.2,.24,.62):
            for z in(-.42,0,.42): R=rr.uniform(.2,.3); u.tosh_((x+rr.uniform(-.06,.06),1.18+rr.uniform(0,.08),z+rr.uniform(-.06,.06)),(R,R*.75,R),'yonma',.85)
    u.arqon((0,0,6.4),(0,0,6.98),.6,.09,5); f=[(0,-.05,6.9),(.03,-.35,6.8),(0,-.62,6.7)] # palaxmon xaltasi
    for q in(-1,1): u.gola(f[0],(q*.13,-.62,6.72),.02,n=4,q='somon',uch=0,rang=.7)
    u.chark([(.02,0)]*2,'boz') if 0 else None; P=J([[(np.sin(v)*.2*w,-.62-.16*np.cos(v)-dy,6.72+z) for v in np.linspace(-1.2,1.2,5)] for z,w,dy in((-.22,.6,-.05),(0,1.,0),(.22,.6,-.05))]); u.tor(P,'kigiz',(.62,.46,.34),m=.5); u.tor(P[::-1],'kigiz',(.62,.46,.34),m=.5)
    return s
def narvon(uz):
    s=yangi(uz); u=s.u
    for q in(-1,1): u.gola((q*.32,-.1,0),(q*.29,8.6,0),.06,.045,n=8,egri=.03); u.bar((q*.29,8.35,0),(q*.29,8.62,-.24),.05,q='temir')
    for y in np.arange(.4,8.5,.42):
        u.gola((-.38,y,.0),(.38,y+rr.uniform(-.02,.02),0),.03,.028,n=6,rang=rr.uniform(.9,1.15))
        if not usta.SIF:
            for q in(-1,1): u.arqon((q*.31,y-.3,0),(q*.31,y+.3,0),.5,.052,2,.02)
    return s
def ich_kod(boshi): # qala.py dagi "for uz in(0,1)" shahar ichi bloklari
    t=open('asbob/qala.py').read(); return [ast.get_source_segment(t,ast.Module([b],[])) or '\n'.join(ast.get_source_segment(t,b) for b in n.body[:-1]) if 0 else n for n in ast.parse(t).body if isinstance(n,ast.For) and boshi in (ast.get_source_segment(t,n) or '')][0]
def ichi(belg,mas): # shahar ichi (qamal foni): o'sha kod, geometriyasi yangi
    n=ich_kod(belg); kod=compile(ast.Module(n.body[:-1],[]),'qala','exec')
    def g(uz):
        s0=G['Q']; ol_=[]
        class Q2(Q):
            def __init__(s):
                super().__init__(); s.uz=uz; ol_.append(s); s.sodda=lambda x,z:z<-72 or abs(x)>62
                if mas: s.chek=lambda x,z:np.hypot(x+30,z+122)<20 and z<-108
        G['Q']=Q2; G['uz']=uz
        try: exec(kod,G)
        finally: G['Q']=s0
        s=ol_[0]; s.chek=None
        if mas: masjid(s,-30,-122,24,16,8,14,uz,(17.,7.),29.4,5.6)
        return s
    return g
def qburjx(uz):
    s=yangi(uz); u=s.u; q='xgisht'
    with u.joy(0,0,1.6):
        for k in range(4):
            with u.joy(a=k*np.pi/2): u.yuz([(-3.1,-1,3.1),(3.1,-1,3.1),(2.88,HD,2.88),(-2.88,HD,2.88)],q); u.tor([[(-3.3,-1,3.3),(3.3,-1,3.3)],[(-3.2,.5,3.2),(3.2,.5,3.2)],[(-3.02,.62,3.02),(3.02,.62,3.02)]],'tosh',sil=0)
        u.yuz([(-2.88,HD,2.88),(2.88,HD,2.88),(2.88,HD,-2.88),(-2.88,HD,-2.88)],q)
        for k in(0,1,3):
            with u.joy(a=k*np.pi/2):
                with u.joy(0,HD-.35,2.9): u.blok(6.,.25,.22,q,.02,past=1)
                with u.joy(0,HD,2.66): u.blok(5.7 if k==0 else 5.3,.5,.42,q,.02)
                for v in np.arange(-2.4,2.5,1.2): 
                    with u.joy(v,HD+.48,2.66): u.blok(.78,.85,.42,q,.04)
        for a in(-1,1):
            for b in(-1,1): u.gola((a*2.2,HD,b*2.05),(a*2.2,HD+3.25,b*2.05),.15,n=10,q='qizil',uch=0); 
        with u.joy(0,HD+2.95,0): u.blok(4.8,.35,4.5,'qizil',.02,past=1)
        with u.joy(0,HD+2.6,2.12): u.blok(4.4,.3,.1,'koshin',.0,(.8,1.,.9),past=1,m=1.1)
    G['tomx'](s,0,1.5,5.2,4.8,1.9,HD+3.2,uz,0.,1.1); return s
def qdarvozax(uz):
    s=yangi(uz); u=s.u; q='xgisht'
    for e in(-1,1):
        with u.joy(e*5.95,-1.,0): u.blok(5.3,9.4,4.9,q,.05,past=0)
        with u.joy(e*5.95,-1.,0): u.poydevor(5.3,4.9,1.6,0,'tosh',.08)
        with u.joy(e*3.36,0,2.42): u.blok(.42,7.7,.3,'qizil',.03)
    with u.joy(0,7.62,0): u.blok(6.7,.8,4.9,q,.03,past=1)
    with u.joy(0,7.25,2.5): u.blok(7.2,.7,.26,'qizil',.03,past=1); u.t=u.t+J([0,.12,.12]); u.blok(6.6,.46,.06,'koshin',0,(.8,1,.9),past=1,m=1.1)
    with u.joy(0,8.4,0): u.blok(17.6,.35,5.3,q,.04,past=1)
    for v in np.arange(-8.2,8.3,1.5):
        with u.joy(v,8.75,2.4): u.blok(.85,.95,.42,q,.04)
    G['saroy'](s,0,-.3,13.,3.6,3.3,2,uz,0.,8.75); return s
# ================= buyumlar va qal'a ichidagi fasadlar
def bir(f): # bitta quruvchi U dan model yasovchi
    def g(uz): s=yangi(uz); f(s.u); return s
    return g
def ichida(u,x,y,z,a,f,*k,**kw):
    with u.joy(x,y,z,a): f(*k,**kw)
def lola(u,x,z,b=1.,xil=None): ichida(u,x,0,z,rr.random()*6,u.kuza,b,xil=xil)
def qovun(u,x,z,n): 
    for j in range(n): q=j%3; u.shar((x+q*.27+(j//3%2)*.13,.12+.2*(j//6),z+.26*(j//3%2)),.14,'sopol',J([[1.35,1.05,.35],[1.2,1.15,.5],[.55,.8,.35]][rr.integers(3)]),(1.,.92,1.25))
def buyum0(u): [lola(u,*p) for p in((-.9,.05,1.5,1),(-.35,.2,1.15,0),(-.62,.62,.85,2),(.95,.1,1.3,1))]; ichida(u,.35,0,.25,0,u.savat,1.,'olma'); ichida(u,1.45,0,.35,0,u.savat,.85,'don')
def buyum1(u):
    ichida(u,-.6,0,0,0,u.otin,2.4,.75,1.05); [ichida(u,x,0,z,a,u.qop,b) for x,z,a,b in((1.05,.05,.2,.95),(1.55,.12,1.4,.9),(1.32,.5,2.5,.8))]
    with u.joy(-.55,1.08,.05,.1): u.mato(.0001,.0001) if 0 else u.blok(.9,.12,.55,'kigiz',.04,.9)
def buyum2(u):
    with u.joy(0,-.3,.15): u.blok(2.7,.5,1.05,'loy',.07)
    with u.joy(0,.2,.15): u.blok(2.4,.05,.9,'gilam',.02,.95)
    ichida(u,-.85,.25,-.1,.1,u.blok,.62,.2,.28,'gilam',.07); ichida(u,.95,.25,.2,0,u.kuza,.5,xil=2); u.soyabon(3.,2.2,2.32,'adras',old=1.05,orqa=-.45); [u.gola((e*1.32,-.2,.75),(e*1.32,2.38,.75),.05,.045,n=7) for e in(-1,1)]
def buyum3(u):
    with u.joy(-.4,-.15,.05): # yog'och oxur
        for z in(-.27,.27): ichida(u,0,.1,z,0,u.blok,2.,.42,.08,'taxta',.015)
        for x in(-.96,.96): ichida(u,x,.1,0,0,u.blok,.08,.42,.5,'taxta',.015); ichida(u,x*.8,0,0,0,u.blok,.14,.16,.8,'yog',.02)
        u.yuz([(-.95,.42,.26),(.95,.42,.26),(.95,.42,-.26),(-.95,.42,-.26)],'somon'); ichida(u,0,.12,0,0,u.blok,1.9,.06,.5,'taxta',0,past=1)
    ichida(u,1.15,0,0,.3,u.qop,1.); ichida(u,1.75,0,.15,1.6,u.qop,.9)
    with u.joy(-1.9,-.05,.1): u.chark([(.26,0),(.33,.2),(.35,.45),(.32,.75),(.29,.8)],'taxta',12,m=.9); [u.chark([(r,y),(r+.012,y+.01),(r+.012,y+.06),(r,y+.07)],'temir',12) for r,y in((.315,.12),(.335,.6))]; u.chark([(.29,.7),(.01,.7)],'taxta',10,.35)
def buyum4(u): ichida(u,-.35,0,-.5,.2,u.qop,1.15); ichida(u,.35,0,-.35,1.7,u.qop,1.); ichida(u,-.35,0,.35,0,u.savat,1.05,'olma'); ichida(u,.38,0,.45,0,u.savat,.95,'don'); qovun(u,-.3,1.,9)
def tokcha(u,en=1.25,x=0.): # ostona va peshtaxta
    with u.joy(x,-.06,.33): u.blok(en+.5,.16,.62,'yonma',.03)
    with u.joy(x,2.17 if en<1.4 else 2.37,.06): u.blok(en+.5,.16,.14,'yog',.02,.9)
def der(u,x,y,w,h,qanot=1): ichida(u,x,y,-.05,0,u.deraza,w,h,qanot=qanot); ichida(u,x,y+h,.04,0,u.blok,w+.34,.12,.12,'yog',.02,.9)
def fasad0(u): u.eshik(); tokcha(u); der(u,-1.65,1.25,.85,1.05); der(u,1.65,1.25,.85,1.05,0); u.tosinlar(4.6,2.72,0,.7)
def fasad1(u):
    ichida(u,-.7,0,0,0,u.eshik); tokcha(u,x=-.7); der(u,1.3,1.25,.85,1.05,0); u.ayvon(4.3,1.95,2.62,2)
    with u.joy(1.25,-.12,.98): u.blok(1.7,.44,1.5,'loy',.07); ichida(u,0,.44,0,0,u.blok,1.6,.04,1.4,'gilam',.015); ichida(u,-.3,.48,-.5,0,u.blok,.7,.16,.25,'adras',.06)
    lola(u,-1.75,.42,.9)
def fasad2(u):
    ichida(u,.8,0,0,0,u.eshik,1.5,2.35); tokcha(u,1.5,.8)
    for e in(-1,1): der(u,-1.2+e*.375,1.1,.75,1.3,0)
    u.tosinlar(4.6,2.75,0,.7); ichida(u,-1.2,-.1,.45,0,u.blok,1.9,.45,.6,'loy',.07); lola(u,-1.85,.95,.8); lola(u,-1.4,1.05,.6)
def fasadd(u): [der(u,e*1.45,1.45,.8,.95,0) for e in(-1,1)]; u.tosinlar(4.3,2.72,0,.86); ichida(u,0,2.58,.03,0,u.blok,4.3,.12,.1,'yog',.02,past=1)
def fanus(u,x,y,z): # qizil qog'oz fonus
    with u.joy(x,y,z): u.chark([(.05,0),(.17,.07),(.22,.2),(.17,.33),(.05,.4)],'qizil',10,(1.5,.8,.6),m=.6); u.chark([(.07,-.03),(.07,.01)],'temir',8); u.chark([(.07,.39),(.07,.43),(.01,.45)],'temir',8); u.gola((0,.44,0),(0,.62,0),.008,n=3,uch=0); u.gola((0,-.03,0),(0,-.22,0),.02,.03,n=5,q='adras')
def fasadx(u):
    with u.joy(0,.1,0): u.eshik(1.7,2.2,0,'panjara')
    ichida(u,0,-.08,.5,0,u.blok,2.4,.18,1.,'xgisht',.02); [u.gola((e*1.,0,.16),(e*1.,2.5,.16),.12,n=10,q='qizil',uch=0) for e in(-1,1)]; ichida(u,0,2.32,.17,0,u.blok,2.7,.26,.24,'koshin',.02,(.8,1.,.9),past=1,m=1.1)
    for e in(-1,1): ichida(u,e*1.6,1.05,-.02,0,u.deraza,1.,1.05,k=J([1.25,.62,.48])); fanus(u,e*1.0,1.68,.55); u.gola((e*1.,2.34,.2),(e*1.,2.3,.6),.02,n=4,q='qizil')
def rasta(u):
    with u.joy(0,0,-.1): 
        for z in(-.5,.5): 
            for j in range(3): ichida(u,0,.02+j*.24,z,0,u.blok,3.4,.225,.05,'taxta',.01,rr.uniform(.85,1.1),buk=1)
        for x in(-1.68,1.68): ichida(u,x,0,0,0,u.blok,.07,.74,1.04,'taxta',.01)
        ichida(u,0,.74,0,0,u.blok,3.5,.06,1.16,'taxta',.015,past=1)
    for e in(-1,1): u.gola((e*1.75,-.1,1.1),(e*1.75,2.36,1.1),.06,.05,n=8); u.gola((e*1.75,-.1,-1.2),(e*1.75,2.66,-1.2),.06,.05,n=8)
    u.gola((-1.95,2.36,1.12),(1.95,2.36,1.12),.045,n=7); u.gola((-1.95,2.7,-1.2),(1.95,2.7,-1.2),.045,n=7); q=rr.integers(2); u.soyabon(4.,2.8,2.42,'adras',old=1.5,orqa=-1.35)
    for j in range(5): 
        x=-1.35+.68*j
        if j%2==0: ichida(u,x,.8,-.05,0,u.savat,.82,['olma','don','anor'][j//2])
        else:
            with usta.sodda(): ichida(u,x,.8,-.1,.4*j,u.qop,.62)
    for y in(.7,1.35): ichida(u,0,y,-1.24,0,u.blok,3.4,.045,.32,'taxta',.01,past=1)
    with usta.sodda(): [ichida(u,-1.4+.47*j,.74 if j%2 else 1.4,-1.22,0,u.kuza,.34,xil=j%3) for j in range(7)]
    for j in range(3): ichida(u,-.9+j*.95,1.99,-1.12,0,u.mato,.7,.62,['gilam','adras','gilam'][j]) 
    ichida(u,1.1,0,.85,.4,u.qop,.95); lola(u,-1.2,.85,1.1); lola(u,-.75,.95,.8)
def hauz(u):
    H=2.7
    for a in range(4):
        with u.joy(a=a*np.pi/2): 
            for i,(y,z,w,h) in enumerate(((-.55,H+1.,2*H+2.7,.7),(-.6,H+.35,2*H+1.4,1.))): ichida(u,0,y,z,0,u.blok,w,h,.62 if i==0 else .72,'yonma',.04)
    for x,z in((-1,-1),(1,-1),(-1,1),(1,1)): ichida(u,x*(H+.36),.4,z*(H+.36),0,u.blok,.5,.3,.5,'yonma',.06)
    y=.22; u.soch(J([(-H,y,H),(H,y,H),(H,y,-H),(-H,y,-H)],float),J([[0,1.,0]]*4),J([(0,0),(1,0),(1,1),(0,1)],float),J([[0,1,2],[0,2,3]]),None,(0,0,1.)); lola(u,H+.6,1.4,.9)
def suvbelgi(s): # suv yuzi soyalanmaydi
    pass
def kema(u):
    t=np.linspace(-1,1,13); f=lambda v,i,o=0.:J([[-1-o*.05,.62+.28*v**4,0],[-.93,.40+.25*v**4,0],[-.66,.15+.22*v**4,0],[0,.02+.3*v**4,0],[.66,.15+.22*v**4,0],[.93,.40+.25*v**4,0],[1+o*.05,.62+.28*v**4,0]][i])*[.78*(1-abs(v)**2.6)+.03,1,1]+[0,0,2.5*v]
    P=J([[f(v,i) for i in range(7)] for v in t]); u.tor(P,'taxta',.85,buk=1); u.tor((P*[.95,1,.985]+[0,.05,0])[:,::-1],'taxta',.8,buk=1)
    for i in(0,6): [u.gola(P[k,i],P[k+1,i],.038,n=6,uch=0) for k in range(12)]
    for z in(-1.1,.3,1.4): ichida(u,0,.46,z,0,u.blok,1.28,.05,.26,'taxta',.012,past=1)
    for v in(-.62,-.2,.2,.62): c=[f(v,i)*[.94,1,1]+[0,.06,0] for i in range(7)]; [u.gola(c[i],c[i+1],.025,n=5,uch=0) for i in range(6)]
    u.gola((-.55,.72,-1.8),(.75,.66,1.5),.03,n=6); ichida(u,.77,.66,1.55,.35,u.blok,.05,.02,.5,'taxta',.008)
def chigir(u):
    n=12; R=2.1; p=lambda q,rr_,z:(np.sin(q)*rr_,np.cos(q)*rr_,z)
    for k in range(n):
        a,b=k/n*2*np.pi,(k+1)/n*2*np.pi
        for z in(-.35,.35): u.bar(p(a,R,z),p(b,R,z),.10,.09,rang=rr.uniform(.8,1.05),uz=.02); u.bar(p(a,.12,z),p(a,R+.12,z),.075,rang=rr.uniform(.8,1.05)); u.gola(p(a,1.15,z),p(b,1.15,z),.03,n=5,uch=0)
        u.gola(p(a,R,-.44),p(a,R,.44),.035,n=6); m=(a+b)/2; u.bar(p(m,R+.02,-.36),p(m,R+.02,.36),.26,.03,'taxta')
        with u.joy(*p(a,R,0.),0,0,-a-1.2+np.pi/2*0),usta.sodda(): u.kuza(.55,xil=1); u.arqon((0,.1,-.3),(0,.1,.3),.5,.2,2,.02)
    u.gola((0,0,-.8),(0,0,.8),.11,n=12); [u.tasma_((0,0,-.8),(0,0,.8),t,.2,.07) for t in(.06,.94,.28,.72)]
def chigir_g(u):
    for z in(-.72,.72):
        for e in(-1,1): u.bar((e*1.3,-.8,z),(e*.05,1.85,z),.17,rang=rr.uniform(.85,1.05)); u.arqon((e*1.3,-.8,z),(e*.05,1.85,z),.9,.11,3)
        u.bar((-.95,.1,z),(.95,.1,z),.12)
    a,b=J([.5,3.25,-.95]),J([6.2,2.6,-.95]); u.bar(a,b,.30,.05,'taxta'); [u.bar(a+[0,.11,e*.14],b+[0,.11,e*.14],.2 if 0 else .05,.24,'taxta') for e in(-1,1)]
    for x in(2.4,5.8): [u.gola((x+e*.0,-.6,-.95+e*.28),(x,2.86-(x-2.4)*.11,-.95+e*.1),.06,n=7) for e in(-1,1)]; u.gola((x,2.82-(x-2.4)*.11,-1.2),(x,2.82-(x-2.4)*.11,-.7),.05,n=6)
def kir(u):
    ichida(u,0,-.12,0,.1,u.blok,1.5,.35,.8,'yonma',.06); ichida(u,.05,.23,0,.3,u.blok,.8,.09,.45,'boz',.04,(.75,.85,1.)); ichida(u,-.2,0,-1.6,0,u.dor,3.2); lola(u,1.1,.2,1.); ichida(u,-1.15,0,.1,0,u.savat,1.,None)
# ================= mahalla ibodatxonalari
def masjidcha(uz):
    s=yangi(uz); u=s.u; W,D,H=10.6,8.,4.4
    with u.joy(0,-1.7,0): u.blok(12.6,1.9,12.6,'yonma' if not uz else 'gisht',.06,tomq='gisht')
    with u.joy(0,.2,-1.6):
        for k in range(4):
            A,B=(W,D) if k%2==0 else (D,W)
            with u.joy(a=k*np.pi/2):
                u.yuz([(-A/2,0,B/2),(A/2,0,B/2),(A/2,H,B/2),(-A/2,H,B/2)],'gisht')
                if uz: continue
                ichida(u,0,H-.5,B/2+.02,0,u.blok,A+.12,.36,.12,'koshin',.015,past=1,m=1.1); ichida(u,0,H-.12,B/2-.08,0,u.blok,A+.4,.2,.45,'gisht',.03,past=1); ichida(u,0,0,B/2+.03,0,u.blok,A+.1,.7,.1,'yonma',.02)
                if k:
                    n=int(A/2.7)
                    for j in range(n):
                        with u.joy((j-(n-1)/2)*A/n,.8,B/2+.12):
                            u.ravoqli(A/n-.3,H-1.5,.8,1.45,.8,0,.12,'gisht',5); u.yuz([(-.8,0,-.11),(.8,0,-.11),(.8,2.1,-.11),(-.8,2.1,-.11)],'bannoiy',m=2.); ichida(u,0,.35,-.1,0,u.deraza,.8,1.05)
        u.yuz([(-W/2,H,D/2),(W/2,H,D/2),(W/2,H,-D/2),(-W/2,H,-D/2)],'tom')
    with u.joy(0,0,2.35): # peshtoq: kichik ravoq, eshik
        peshtoq(s,3.8,5.7,1.05,2.75,.95,.8,0,uz)
        if not uz: ichida(u,0,.2,-.03,0,u.eshik,1.7,2.65)
    n=8 if uz else 22
    with u.joy(0,0,-1.8): u.chark([(3.15,4.55),(3.15,4.9),(3.,4.95)],'gisht',n); u.chark([(3.,4.95),(3.,5.5)],'koshin',n,m=1.2); u.chark([(3.,5.5),(3.2,5.6),(3.2,5.7),(2.8,5.7)],'gisht',n); u.t=u.t+J([0,5.68,0]); u.gumbaz(3.1,4.5,30 if not uz else 9,qov=24,kk=.04,uz=uz)
    with u.joy(0,.2,-5.95): u.blok(2.6,3.4,1.2,'gisht',.04)
    if not uz: # yog'och ustunli peshayvon
        for e in np.linspace(-5.,5.,5):
            if abs(e)<.1: continue
            ichida(u,e,.2,5.9,0,u.ustun,3.55)
        for e in(-5.,-2.5,2.5,5.): 
            pass
        u.bar((-5.5,3.85,5.9),(5.5,3.85,5.9),.26); [u.gola((x,4.02,2.35),(x,4.02,6.35),.07,n=7) for x in np.linspace(-5.2,5.2,14)]
        for e in(-1,1): ichida(u,e*3.5,1.3,2.38,0,u.deraza,1.2,1.6); ichida(u,e*5.3,0,2.4,0,guldasta,u,.42,5.7)
        ichida(u,-4.6,.2,5.2,0,u.chorpoya); lola(u,4.8,8.3,1.25,1); lola(u,5.7,8.1,1.1)
        with u.joy(0,4.1,4.3): u.blok(11.,.1,4.1,'somon',0,past=1)
    with u.joy(0,4.18,4.3): u.blok(11.05,.16,4.15,'tom',.04 if not uz else 0,past=1)
    with u.joy(7.4,-1.,-3.4): minora(u,1.05,16.,uz)
    s.K=TOS['masjidcha']; return s
exec(ol('asbob/ibodat.py','butxona','cherkovcha'),G)
def ibodat(nom,X=None):
    def g(uz):
        s0=G['Q']
        class Q2(Q):
            XAR={**XAR,**(X or {})}
            def __init__(s): super().__init__(); s.uz=uz
        G['Q']=Q2
        try: return G[nom](uz)
        finally: G['Q']=s0
    return g
ORTALI=('buyum0','buyum1','buyum3','buyum4','fasad0','fasad1','fasad2','fasadd','fasadx','rasta','chigir') # yengil nusxasi ham bor (kod/mahalla.gd)
if __name__=='__main__':
    for k in('buyum0','buyum1','buyum2','buyum3','buyum4','fasad0','fasad1','fasad2','fasadd','fasadx','rasta','hauz','kema','chigir','chigir_g','kir'): meros(k,bir(globals()[k]),0,lod=3 if k in ORTALI else 0,yer=k not in('chigir',))
    meros('buyum5',bir(U.quduq),0,lod=0); meros('chiroq',bir(lambda u:ichida(u,0,2.2,0,0,u.chiroq)),0,lod=0,yer=False)
    meros('otov',bir(lambda u:otov(u,1.,1)),0,lod=0); meros('lager',bir(lager),0,lod=0)
    meros('masjidcha',masjidcha,0); meros('butxona',ibodat('butxona'),0); meros('cherkovcha',ibodat('cherkovcha',{1:'yonma',17:'tosh',5:'panjara',3:'cherep'}),0)
    for k in range(3): meros(f'qamal_devor{k}',bolakq(k),0,lod=0); meros(f'qamalx_devor{k}',bolakq(k,1),0,lod=0)
    for t,f in(('qamal_burj',qburj),('qamal_darvoza',qdarvoza),('qamal_eshik',tabaqa),('qamal_zina',qzina('paxsa')),('qamal_manjaniq',manjaniq),('qamal_yelka',yelka),('qamal_narvon',narvon),('qamalx_burj',qburjx),('qamalx_darvoza',qdarvozax),('qamalx_eshik',lambda uz:tabaqa(uz,1)),('qamalx_zina',qzina('xgisht'))): meros(t,f,0,lod=0)
    G['HD']=HD; meros('qamal_shahar',ichi('qamal_shahar',1),0,lod=2,masofa=4.); meros('qamalx_shahar',ichi('qamalx_shahar',0),0,lod=2,masofa=4.)
    for t in('shahar','qala','xaroba','orda','xitoy'): meros(t,shahar_(t),0,masofa=4.)
    for k in range(8): meros(f'hovli{k}',bilan('hovli',90,k),0)
    meros('bozor',bilan('bozor',90),0); meros('xirmon',bilan('yolxirmon',90),0)
    for t,n in(('qishloq',3),('ovul',2),('xqishloq',2)):
        for k in range(n): meros(f'{t}{k}',bilan('qishloq',60+k,t,k),0)
