"""Yeldirish (tez chopish, 15 m/s atrofi): to'rt zarbli chopish, uchish payti va cho'zilgan qadam -> malumot/yurish.json "yel" (yurish.py dan keyin, bitta.py dan oldin).
Tuyoqlarning yerga tegish tartibi va tayanch ulushi haqiqiy poyga otlarinikidek; bo'g'imlar "chop" klipidagi burchaklarga yaqin qolib tuyoq yo'lini bosib o'tadi"""
import json,numpy as np
from scipy.optimize import least_squares
FZ=32; f='malumot/yurish.json'; d=json.load(open(f)); C=np.array(d['chop'],float); ct=d['chop_t']; tau=2*np.pi
OLD=[(1.02,-.26),(.60,-.27),(.30,-.28),(.085,-.29)]; ORQ=[(1.16,.62),(.90,.55),(.56,.86),(.26,.86),(.085,.82)] # asbob/odam/bitta.py bilan bir xil
TEG=[.44,.31,.0,.11]; DD=[.17,.17,.20,.20]; S=6.3 # old yetakchi, old ergashuvchi, orqa ikkisi; tayanch ulushi; qadam uzunligi (m)
def kurak(u): return .15*(-1+2*u/.17) if u<.17 else .15*np.cos(np.pi*ss(.17,1,u)) # old oyoq asosi kurak bilan oldinga-orqaga sirpanadi
ss=lambda a,b,v:(lambda t:t*t*(3-2*t))(np.clip((np.asarray(v,float)-a)/(b-a),0,1))
def tana(p): return -.045+.040*np.cos(tau*(p-.80)),.075*np.cos(tau*(p-.03)),.10*np.cos(tau*(p-.52)) # balandlik, engashish (+ bosh tepaga), bo'yin silkinishi
def kin(J,b):
    p=np.array(J[-1],float)
    for (y,z),a in reversed(list(zip(J[:-1],b))): c,s=np.cos(a),np.sin(a); q=p-[y,z]; p=np.array([q[0]*c-q[1]*s+y,q[0]*s+q[1]*c+z])
    return p
def yol(q,u): # tuyoq yo'li: u=0 yerga tegadi. -> (balandlik, bosh -z tomonda)
    J=OLD if q<2 else ORQ; D=DD[q]; x0=J[-1][1]-(.02 if q<2 else .10); L=S*D
    if u<D: return .085+(.05*ss(.75,1,u/D) if q<2 else .12*ss(.35,1,u/D)),x0-L*.48+S*u
    v=(u-D)/(1-D); a,b=x0+L*.52,x0-L*.48; t=v; h=(2*t**3-3*t*t+1)*a+(t**3-2*t*t+t)*S*(1-D)*.55+(-2*t**3+3*t*t)*b+(t**3-t*t)*S*(1-D)*.45
    return .085+(.52 if q<2 else .46)*np.sin(np.pi*min(1,v**.8))**1.3+(.05 if q<2 else .12)*(1-ss(0,.2,v)),h
B=np.zeros((4,FZ,4)); xato=[]
for q in range(4):
    J=OLD if q<2 else ORQ; n=len(J)-1; D=DD[q]; Dc=.34; ref=lambda u:np.array([np.interp(((ct[q]+(u/D*Dc if u<D else Dc+(u-D)/(1-D)*(1-Dc)))%1)*FZ,np.arange(FZ+1),np.r_[C[q][:,k],C[q][0,k]]) for k in range(n)])
    T=[]; R=[]
    for i in range(FZ):
        p=i/FZ; u=(p-TEG[q])%1; h,z=yol(q,u); ty,te,_=tana(p); c,s=np.cos(te),np.sin(te); a=np.array([h-ty-1.,z-.2]); T.append(np.array([a[0]*c+a[1]*s,a[1]*c-a[0]*s])+[1.,.2]-[0,kurak(u) if q<2 else 0]); R.append(ref(u))
    T=np.array(T); R=np.array(R)
    def fun(x): x=x.reshape(FZ,n); e=np.array([kin(J,b) for b in x])-T; return np.r_[(e*14).ravel(),((x-R)*.55).ravel(),(np.diff(x,axis=0,append=x[:1])*.35).ravel(),((np.roll(x,1,0)-2*x+np.roll(x,-1,0))*.9).ravel()]
    x=least_squares(fun,R.ravel(),max_nfev=40).x.reshape(FZ,n); B[q,:,:n]=x; B[q,:,3]=[kurak((i/FZ-TEG[q])%1) for i in range(FZ)] if q<2 else B[q,:,3]; e=np.linalg.norm([kin(J,b)-t for b,t in zip(x,T)],axis=1); tay=((np.arange(FZ)/FZ-TEG[q])%1)<D; xato.append((round(e[tay].max()*100,1),round(e.max()*100,1))); print(q,'xato sm (tayanch, hamma)',xato[-1],'burchak',np.degrees(x.min(0)).round(),np.degrees(x.max(0)).round())
assert max(a for a,_ in xato)<7,xato
d['yel']=np.round(np.concatenate([B,np.array([[list(tana(i/FZ))+[0] for i in range(FZ)]])]),4).tolist(); d['yel_t']=TEG; json.dump(d,open(f,'w'))
