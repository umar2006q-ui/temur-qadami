"""Saroy sirtlari: rasm/s_<nom>.jpg (rang) va rasm/s_<nom>_n.jpg (R,G: qiyalik, B: g'adir-budurlik). python3 asbob/saroy.py [papka]
Naqshlar Temuriylar bezagi asosida: girih, islimiy, bannoiy g'isht, zarhal shift. Hammasi chok bilmaydigan (gilamdan tashqari)"""
import numpy as np, cv2, sys
sys.path.insert(0,'asbob'); from naqsh import girih,burama,gul as gulb
S=1024; r=np.random.default_rng(7); P=sys.argv[1] if len(sys.argv)>1 else 'rasm'
v,u=np.mgrid[0:S,0:S]/S
def sh(f,o=4,s=0): # davriy shovqin 0..1
    q=np.random.default_rng(s); X=np.fft.fftfreq(S)*S; k=np.hypot(*np.meshgrid(X,X)); a=np.where((k>=f)&(k<f*2**o),1/np.maximum(k,1)**1.4,0)
    n=np.fft.ifft2(np.fft.fft2(q.standard_normal((S,S)))*a).real; n=(n-n.mean())/n.std(); return np.clip(n*.2+.5,0,1)
def ss(a,b,x): t=np.clip((x-a)/(b-a),0,1); return t*t*(3-2*t)
def ch(d,w,a=.0016): return 1-ss(w,w+a,np.abs(d)) # chiziq
def mx(c,d,m): return c*(1-m[...,None])+np.asarray(d,float)*m[...,None]
def rang(*c): return np.ones((S,S,3))*np.array(c,float)
def yoz(n,c,h,g,kuch=6.,o=S): # rang sRGB 0..1; h balandlik; g g'adir-budurlik
    c=cv2.resize(np.clip(c,0,1).astype('f4'),(o,o),interpolation=cv2.INTER_AREA); cv2.imwrite(f'{P}/s_{n}.jpg',(c[...,::-1]*255+.5).astype('u1'),[1,93])
    h=cv2.GaussianBlur(np.tile(h,(3,3)).astype('f4'),(0,0),1.3)[S:2*S,S:2*S]; dx=(np.roll(h,-1,1)-np.roll(h,1,1))*kuch; dy=(np.roll(h,-1,0)-np.roll(h,1,0))*kuch
    l=np.sqrt(dx*dx+dy*dy+1); q=np.stack([-dx/l*.5+.5,dy/l*.5+.5,np.ones((S,S))*g],-1); q=cv2.resize(q.astype('f4'),(512,512),interpolation=cv2.INTER_AREA)
    cv2.imwrite(f'{P}/s_{n}_n.jpg',(np.clip(q,0,1)[...,::-1]*255+.5).astype('u1'),[1,93]); print(n)
ZAR=(.80,.60,.27); OQ=(.90,.87,.78); KOK=(.045,.13,.42); MOV=(.05,.48,.56); LOJ=(.03,.07,.25)
def katak(n): return (u*n)%1-.5,(v*n)%1-.5,np.floor(u*n),np.floor(v*n)
def tasod(i,j,s=0): return np.modf(np.abs(np.sin(i*41.3+j*289.1+s)*43758.5))[0]
def xatam(x,y): a,b=np.abs(x),np.abs(y); return np.minimum(np.maximum(a,b),(a+b)/2**.5) # sakkiz qirrali yulduz
def gul(x,y,n,r0): return np.hypot(x,y)-r0*(.72+.28*np.cos(n*np.arctan2(y,x)))
dog=sh(3,3,1); mayda=sh(60,3,2)
# 1. koshin: girih yulduzlar, ichida gul va islimiy, zarhal chiziqli oq tasma (asbob/naqsh.py)
t=S//2; YY,XX=np.mgrid[:S,:S]; e,sf=girih(t,ch=.017); q0,q1,q2=(sf==k for k in range(3)); il=burama(t//2,k=2)*(e>.020)
c=np.where(q0[...,None],KOK,np.where(q2[...,None],LOJ,MOV))*(.80+.40*tasod(np.floor(u*2+.5)*q0,np.floor(v*2+.5)*q0+q1*np.floor(u*4)*3.1))[...,None]
c=mx(c,(.62,.82,.78),il*q1*.85); c=mx(c,ZAR,(1-ss(0,.004,np.abs(e-.016)))*(~q2)*.9)
for k,r1,r2,q in((8,.165,.045,OQ),(8,.152,.042,MOV),(8,.100,.040,ZAR),(8,.072,.026,LOJ),(8,.030,.0,OQ)): c=mx(c,q,np.clip(gulb(XX,YY,t,k,r1,r2)*t/2,0,1)*q0)
for k,r1,r2,q in((4,.052,.030,ZAR),(4,.032,.018,(.56,.14,.10))): c=mx(c,q,np.clip(gulb(XX+t/2,YY+t/2,t,k,r1,r2)*t/2,0,1))
tas=1-ss(0,.004,e); c=mx(c,OQ,tas); c=mx(c,ZAR,(1-ss(.0025,.0055,np.abs(e+.008)))*.9); jo=ch(e-.005,.0016,.003); c=mx(c,(.05,.06,.10),jo*.8)
c*=(.88+.24*dog)[...,None]*(.95+.1*mayda)[...,None]; yoz('koshin',c,tas*.55+.3-jo*.35+il*q1*.10+mayda*.03,.18+.16*dog+tas*.08,5)
# 2. islimiy: spiral novdalar
K=2*S; b=np.zeros((K,K),'u1'); br=b.copy(); og=b.copy(); mo=b.copy()
def P9(f): # davriy chizish
    for ax in(-K,0,K):
        for ay in(-K,0,K): f(ax,ay)
def spiral(cx,cy,R,yo,bosh,ayl=2.2):
    t=np.linspace(0,1,160); a=bosh+yo*t*ayl*2*np.pi; q=R*(1-t)**.85+6; p=np.stack([cx+q*np.cos(a),cy+q*np.sin(a)],-1)
    def f(ax,ay):
        cv2.polylines(b,[(p+(ax,ay)).astype('i4')],False,255,13,cv2.LINE_AA)
        for k in range(8,150,11):
            m=p[k]; e=p[k+1]-p[k-1]; e=e/np.hypot(*e); n=np.array([-e[1],e[0]])*(1 if (k//11)%2 else -1); L=R*.33*(1-t[k]*.5); z=np.linspace(0,1,14); W=np.sin(z*np.pi)**.8*L*.30
            o=m+n*7; s=np.concatenate([o+(n*.8+e*.6)[None]*(z*L)[:,None]+(np.array([-n[1],n[0]])*W[:,None]),(o+(n*.8+e*.6)[None]*(z*L)[:,None]-(np.array([-n[1],n[0]])*W[:,None]))[::-1]])
            cv2.fillPoly(br if (k//11)%3 else mo,[(s+(ax,ay)).astype('i4')],255,cv2.LINE_AA)
        for z in range(8): q=z*np.pi/4; cv2.circle(og,(int(cx+ax+R*.115*np.cos(q)),int(cy+ay+R*.115*np.sin(q))),int(R*.062),255,-1,cv2.LINE_AA)
        cv2.circle(mo,(int(cx+ax),int(cy+ay)),int(R*.075),255,-1,cv2.LINE_AA)
    P9(f)
for a in range(4):
    for q in range(4): yo=1 if (a+q)%2 else -1; spiral(K/8+a*K/4,K/8+q*K/4,K/8*1.02,yo,(0 if yo>0 else np.pi)+q*np.pi/2,2.0)
B,BR,OG,MO=[cv2.resize(z,(S,S),interpolation=cv2.INTER_AREA)/255. for z in(b,br,og,mo)]
c=rang(*LOJ)*(.8+.5*dog)[...,None]; c=mx(c,MOV,BR); c=mx(c,ZAR,B); c=mx(c,OQ,OG); c=mx(c,ZAR,MO)
yoz('islim',c*(.92+.16*mayda)[...,None],np.maximum.reduce([B*.7,BR*.5,OG*.6,MO*.8])+mayda*.03,.24+.12*dog,4.5)
# 3. bannoiy g'isht: 2 m = 8x32 g'isht
bi=np.floor(v*32); X=(u*8+.5*(bi%2))%1; Y=(v*32)%1; ii=np.floor(u*8+.5*(bi%2))%8; e=np.minimum(np.minimum(X,1-X)/8,np.minimum(Y,1-Y)/32); jo=1-ss(.0012,.0034,e)
c=np.stack([.71+.10*(tasod(ii,bi)-.5),.56+.10*(tasod(ii,bi)-.5),.385+.08*(tasod(ii,bi)-.5)],-1); q=np.abs((ii*2+(bi%2)+0)%16-8); w=np.abs(bi%16-8); s=np.abs(q-w)
m=(s<1)*1.; c=mx(c,(.05,.42,.52),m*(1-jo)); m2=((q+w)==0)|((q+w)>=15.5); c=mx(c,KOK,m2*(1-jo)); c=mx(c,(.62,.57,.48),jo)
c*=(.78+.42*sh(6,5,5))[...,None]*(.9+.2*mayda)[...,None]; yoz('gisht',c,(1-jo)*.6+mayda*.18+tasod(ii,bi)*.12,np.where((m>0)|m2,.28,.86),5)
# 4. oq marmar yo'lak: 2x2 m, 1 m li taxtalar
X,Y=(u*2)%1,(v*2)%1; i,j=np.floor(u*2),np.floor(v*2); e=np.minimum(np.minimum(X,1-X),np.minimum(Y,1-Y))/2; t=np.abs(sh(2,5,8)-.5)*2; t2=np.abs(sh(4,5,9)-.5)*2
c=rang(.80,.785,.75)*(.88+.16*tasod(i,j,1))[...,None]*(.86+.24*sh(3,5,10))[...,None]; c=mx(c,(.50,.51,.53),(1-ss(0,.09,t))*.42); c=mx(c,(.63,.55,.44),(1-ss(0,.05,t2))*.22)
jo=1-ss(.0016,.0045,e); c=mx(c,(.36,.33,.29),jo*.85); c*=(.95+.1*mayda)[...,None]; yoz('marmar',c,(1-jo)*.5+sh(8,4,11)*.10,np.clip(.20+.30*sh(4,4,12)+jo*.5,0,1),4)
# 5. o'yma yog'och (yong'oq): 1 m, rom ichida girih, oraliqlari islimiy
t=S//2; e,sf=(np.roll(z,(t//2,t//2),(0,1)) for z in girih(t,ch=.013)); ram=np.maximum(np.abs((u*2)%1-.5),np.abs((v*2)%1-.5)); il=burama(S//4,k=2)*ss(.018,.024,e); tol=sh(3,5,13); don=np.sin((u*46+tol*5+sh(2,2,14)*3)*2*np.pi)*.5+.5
tas=1-ss(0,.007,e); g=ss(0,.035,gulb(XX+t/2,YY+t/2,t,8,.125,.055)); g2=ss(0,.03,gulb(XX+t/2,YY+t/2,t,8,.055,.02)); h=np.maximum(tas,.10+.50*il*(sf!=0)); h=np.maximum(h,(.10+.62*g-.40*g2)*(sf==0)); h=np.maximum(h,.75*ss(0,.03,gulb(XX,YY,t,4,.05,.035)))
h=np.where(ram>.45,1.05-.5*ch(ram-.458,.004,.004)-.9*ss(.493,.499,ram),h); hb=lambda s_:cv2.GaussianBlur(np.tile(h,(3,3)).astype('f4'),(0,0),s_)[S:2*S,S:2*S]; soy=np.clip(1-(hb(9)-h)*1.15,.22,1.15)*(.50+.55*hb(1.2))
c=rang(.34,.195,.105)*soy[...,None]*(.80+.32*don*tol+.14*mayda+.12*dog)[...,None]; yoz('yogoch',c,hb(1.)*.8+don*.03,.44+.24*(1-h),7)
# 6. zarhal shift: 1.6 m li kesson
x,y,i,j=katak(2); a=np.arctan2(y,x); R=np.hypot(x,y); a12=np.abs((a+np.pi/12)%(np.pi/6)-np.pi/12); qx=R*np.cos(a12); qy=R*np.sin(a12); y12=((qx-.33)*.45+qy*.893); ram=np.maximum(np.abs(x),np.abs(y))
c=mx(rang(.10,.20,.42),(.45,.10,.07),(y12<0)*1.); c=mx(c,ZAR,ch(y12,.012,.006)); c=mx(c,ZAR,1-ss(0,.008,gul(x,y,12,.17))); c=mx(c,LOJ,1-ss(0,.008,gul(x,y,12,.10))); c=mx(c,ZAR,1-ss(0,.006,R-.04)); c=mx(c,ZAR,ch(gul(x,y,12,.24),.005,.006))
rm=ss(.425,.43,ram); c=mx(c,(.74,.53,.24),rm); c=mx(c,LOJ,ch(ram-.462,.010,.005)); qo=gul(np.abs(x)-.36,np.abs(y)-.36,4,.055); c=mx(c,ZAR,1-ss(0,.006,qo))
yoz('shift',c*(.85+.3*dog)[...,None],rm*.9+ch(y12,.012,.012)*.4+(1-ss(0,.02,gul(x,y,12,.17)))*.35,.34+.2*dog,7,512)
# 7. ganch devor: o'yma hoshiyali oq suvoq
sv=sh(5,5,15); X=(u*4)%1-.5; Y=v; hos=np.abs((v*2)%1-.5); nq=ch(xatam((u*8)%1-.5,(v*8)%1-.5)-.3,.03,.03)
c=rang(.83,.775,.67)*(.86+.24*sv)[...,None]*(.96+.08*mayda)[...,None]; c=mx(c,(.60,.50,.36),nq*.20); yoz('ganch',c,nq*.35+sv*.25+mayda*.05,.82+.1*sv,4,512)
# 8. gilam (choksiz emas, butun): Temuriy uslubdagi medalyon, 2:3
G=2; n=S*G; c=np.zeros((n,n,3),'f4'); vv,uu=np.mgrid[0:n,0:n]/n; X,Y=uu-.5,(vv-.5)*1.5; ex=np.minimum(uu,1-uu); ey=np.minimum(vv,1-vv)*1.5; e=np.minimum(ex,ey)
QI,TK,OC,YS=np.array([.42,.055,.05]),np.array([.055,.075,.17]),np.array([.80,.66,.43]),np.array([.16,.33,.27])
def s2(a,b,x): t=np.clip((x-a)/(b-a),0,1); return t*t*(3-2*t)
def m2(c,d,m): return c*(1-m[...,None])+d*m[...,None]
c=np.ones((n,n,3))*QI
def gl(x,y,k,r0): return np.hypot(x,y)-r0*(.7+.3*np.cos(k*np.arctan2(y,x)))
f=14; a=(uu*f)%1-.5; b_=(vv*1.5*f)%1-.5; k=(np.floor(uu*f)+np.floor(vv*1.5*f))%2
c=m2(c,OC,(1-s2(0,.05,gl(a,b_,6,.24)))*.8*k); c=m2(c,TK,1-s2(0,.04,gl(a,b_,6,.12))); c=m2(c,YS,(1-s2(0,.03,np.abs(gl(a,b_,4,.42))-.02))*(1-k)*.8); c=m2(c,OC,(1-s2(0,.04,np.hypot(a,b_)-.06))*(1-k))
R=np.hypot(X,Y*.72); A=np.arctan2(Y*.72,X); med=R-.27-.022*np.cos(A*16); c=m2(c,TK,1-s2(0,.003,med)); c=m2(c,OC,1-s2(.004,.007,np.abs(med)))
for q,w,cc in((.225,12,OC),(.165,8,QI),(.10,8,OC),(.055,6,TK)): dd=R-q-.02*np.cos(A*w); c=m2(c,cc,(1-s2(.003,.006,np.abs(dd))) if q>.17 else 1-s2(0,.004,dd))
for sx in(-1,1):
    for sy in(-1,1): dd=np.hypot(X-sx*.5,(Y-sy*.75)*.72)-.26-.02*np.cos(np.arctan2(Y-sy*.75,X-sx*.5)*16); c=m2(c,TK,1-s2(0,.003,dd)); c=m2(c,OC,1-s2(.003,.006,np.abs(dd)))
c=m2(c,TK,(e<.105)*1.); t=np.where(ex<ey,vv*1.5,uu); a=(t*18)%1-.5; b_=(e-.058)*18; c=m2(c,OC,(1-s2(0,.05,gl(a,b_,8,.36)))*(e<.105)); c=m2(c,QI,(1-s2(0,.05,gl(a,b_,8,.2)))*(e<.105))
for q,cc,w in((.105,OC,.004),(.012,QI,.012),(.098,QI,.003)): c=m2(c,cc,1-s2(w,w+.002,np.abs(e-q)))
c=cv2.resize(c.astype('f4'),(S,S),interpolation=cv2.INTER_AREA); tuk=np.random.default_rng(3).random((S,S)); yp=sh(20,4,21); c=c*(.78+.22*tuk+.14*(yp-.5))[...,None]*(.9+.2*dog)[...,None]
yoz('gilam',c,cv2.cvtColor(c.astype('f4'),cv2.COLOR_RGB2GRAY)*.5+tuk*.2,.95,3)
