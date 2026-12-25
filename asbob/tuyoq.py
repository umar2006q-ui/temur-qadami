"""Tuyoq yerda sirpanmasin: qadam, yo'rtish va chopishning haqiqiy burchaklari (asbob/yurish.py) tayanch paytida yerga mixlangan tuyoq yo'liga moslanadi -> malumot/yurish.json "qadam2", "yort2", "chop2", "yel2"
(yeldir.py dan keyin, asbob/odam/klip.py dan oldin). Tana harakati ozgina pasayadi xolos: chavandoz kliplari ham shu tanadan yasaladi"""
import json,sys,numpy as np; sys.path.insert(0,'asbob/odam'); from harakat import OYOQ
from scipy.optimize import least_squares
FZ=32; f='malumot/yurish.json'; d=json.load(open(f)); ss=lambda a,b,v:(lambda t:t*t*(3-2*t))(np.clip((np.asarray(v,float)-a)/(b-a),0,1))
OLD=[(1.02,-.26),(.60,-.27),(.30,-.28),(.085,-.29)]; ORQ=[(1.16,.62),(.90,.55),(.56,.86),(.26,.86),(.085,.82)] # asbob/odam/bitta.py bilan bir xil
# qadam uzunligi (m), tayanch ulushi (asl klipniki, yangisi: old, orqa), tuyoq ko'tarilishi (old, orqa), kurak sirpanishi, tananing pasayishi (oyoq yetishi uchun)
YUR=dict(qadam=(1.60,.62,(.56,.60),(.13,.11),.13,.025),yort=(3.0,.40,(.33,.33),(.30,.22),.10,0.),chop=(4.6,.34,(.22,.25),(.42,.34),.15,.05))
def kin(J,b):
    p=np.array(J[-1],float)
    for (y,z),a in reversed(list(zip(J[:-1],b))): c,s=np.cos(a),np.sin(a); q=p-[y,z]; p=np.array([q[0]*c-q[1]*s+y,q[0]*s+q[1]*c+z])
    return p
for nom,(S,D0,DD,KO,ku,pas) in YUR.items():
    C=np.array(d[nom],float); C[4,:,0]-=pas; ct=d[nom+'_t']; B=np.zeros((4,FZ,4)); xato=[]
    for q in range(4):
        old=q<2; J=OLD if old else ORQ; n=len(J)-1; D=DD[q//2]; ko=KO[q//2]; L=S*D; x0=J[-1][1]-(.02 if old else .06); uch=.05 if old else .09 # uch: tovon ko'tarilib, tuyoq uchida itaradi
        teg=(ct[q]+(D0-D)/2)%1 # yangi tayanch eskisining o'rtasida
        kurak=lambda u:ku*(-1+2*u/D) if u<D else ku*np.cos(np.pi*ss(D,1,u))
        def yol(u):
            if u<D: return .085+uch*ss(.72,1,u/D),x0-L*.5+S*u
            t=(u-D)/(1-D); return .085+ko*np.sin(np.pi*min(1,t**.8))**1.3+uch*(1-ss(0,.25,t)),(2*t**3-3*t*t+1)*(x0+L*.5)+(t**3-2*t*t+t)*S*(1-D)*.7+(-2*t**3+3*t*t)*(x0-L*.5)+(t**3-t*t)*S*(1-D)*.6
        ref=lambda u:np.array([np.interp(((ct[q]+(u/D*D0 if u<D else D0+(u-D)/(1-D)*(1-D0)))%1)*FZ,np.arange(FZ+1),np.r_[C[q][:,k],C[q][0,k]]) for k in range(n)])
        U=(np.arange(FZ)/FZ-teg)%1; T=[]
        for i,u in enumerate(U): h,z=yol(u); ty,te=C[4][i][:2]; c,s=np.cos(te),np.sin(te); a=np.array([h-ty-1.,z-.2]); T.append(np.array([a[0]*c+a[1]*s,a[1]*c-a[0]*s])+[1.,.2]-[0,kurak(u) if old else 0])
        T=np.array(T); R=np.array([ref(u) for u in U]); tay=U<D; og=np.where(tay,22,9)[:,None]
        def fun(x): x=x.reshape(FZ,n); e=np.array([kin(J,b) for b in x])-T; return np.r_[(e*og).ravel(),((x-R)*.5).ravel(),(np.diff(x,axis=0,append=x[:1])*.35).ravel(),((np.roll(x,1,0)-2*x+np.roll(x,-1,0))*.9).ravel()]
        x=least_squares(fun,R.ravel(),max_nfev=40).x.reshape(FZ,n); B[q,:,:n]=x
        if old: B[q,:,3]=[kurak(u) for u in U]
        e=np.linalg.norm([kin(J,b)-t for b,t in zip(x,T)],axis=1); xato.append((round(e[tay].max()*100,1),round(e.max()*100,1),round(np.degrees(np.abs(x-R).max()))))
    print(nom,'S',S,'xato sm (tayanch, hamma), asl burchakdan farq:',xato); assert max(a for a,_,_ in xato)<3,xato
    d[nom+'2']=np.concatenate([B,C[4:5]])
d['yel2']=np.array(d['yel'],float)
burch=lambda J:np.array([np.arctan2(b[1]-a[1],b[0]-a[0]) for a,b in zip(J[:-1],J[1:])]) # tinch holatda bo'g'imlar orasining yo'nalishi
for nom in('qadam2','yort2','chop2','yel2'): # umumiy oyoqdan har oyoqning o'z bo'g'imlariga: tuyoq yo'li va suyaklar yo'nalishi saqlanadi
    X=d[nom]; xato=[]
    for q,n_ in enumerate(('oL','oR','hL','hR')):
        J=OLD if q<2 else ORQ; O=OYOQ[n_]; n=len(J)-1; x=X[q,:,:n].copy(); T=np.array([kin(J,b) for b in x]); R=np.diff(np.cumsum(x,1)+(burch(J)-burch(O)),axis=1,prepend=0.)
        def fun(y): y=y.reshape(FZ,n); return np.r_[((np.array([kin(O,b) for b in y])-T)*22).ravel(),((np.cumsum(y,1)-np.cumsum(R,1))*.5).ravel(),((np.roll(y,1,0)-2*y+np.roll(y,-1,0))*.9).ravel()]
        y=least_squares(fun,R.ravel(),max_nfev=40).x.reshape(FZ,n); X[q,:,:n]=y; xato.append(round(np.linalg.norm([kin(O,b)-t for b,t in zip(y,T)],axis=1).max()*100,1))
    print(nom,'oyoqqa moslash xatosi sm',xato); d[nom]=np.round(X,4).tolist()
json.dump(d,open(f,'w'))
