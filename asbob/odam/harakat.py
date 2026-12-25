"""Odam va ot harakatlari: bo'g'imlar (metr; oldi -y, tepa z) -> har suyakning burilishi va joyi. Kliplar: KLIP. Har klip 32 faza + 1 (oxirgisi = birinchisi)"""
import numpy as np,json
FZ=32; ss=lambda a,b,v:(lambda t:t*t*(3-2*t))(np.clip((np.asarray(v,float)-a)/(b-a),0,1)); lin=lambda x,X,Y:np.interp(x,X,Y)
SU=['tos','tana','bosh','yelkaL','bilakL','qolL','yelkaR','bilakR','qolR','sonL','boldirL','oyoqL','sonR','boldirR','oyoqR','qurolR','qurolL','plash1','plash2','eOL','eOL2','eOR','eOR2','eBL','eBL2','eBR','eBR2','-']
KLIP=['tik','yur','yugur','sakra','yiqil','zarba1','zarba2','qalqon','ottik','otyur','otyort','otchop','otzarba','otsakra','min','otyiqil','ish','gap','otir','qin','chok','otyel','otzarba2','otzarba3','ottoxta']
def birlik(v): v=np.asarray(v,float); return v/(np.linalg.norm(v)+1e-12)
def ayl(o,a): # o'q atrofida
    o=birlik(o); K=np.array([[0,-o[2],o[1]],[o[2],0,-o[0]],[-o[1],o[0],0]]); return np.eye(3)+np.sin(a)*K+(1-np.cos(a))*K@K
def eng(a,b): # a yo'nalishdan b ga eng qisqa burilish
    a,b=birlik(a),birlik(b); v=np.cross(a,b); c=a@b
    if c<-.9999: return ayl([1,0,0],np.pi)
    K=np.array([[0,-v[2],v[1]],[v[2],0,-v[0]],[-v[1],v[0],0]]); return np.eye(3)+K+K@K/(1+c)
def ram(d,p): d=birlik(d); p=np.asarray(p,float); p=birlik(p-d*(p@d)); return np.stack([d,p,np.cross(d,p)],1)
X,Y,Z=np.eye(3)
def eyl(yaw=0,eg=0,yon=0): # yaw chapga, eg oldinga engashish, yon chapga yotish (gradus)
    return ayl(Z,np.radians(yaw))@ayl(X,np.radians(eg))@ayl(Y,np.radians(yon))
def yon_(t,o=0,s=1): # qo'l yo'nalishi: t oldinga ko'tarilish (0 pastda, 90 oldinda), o tashqariga (gradus); s=+1 chap
    t,o=np.radians(t),np.radians(o); return np.array([s*np.sin(o),-np.sin(t)*np.cos(o),-np.cos(t)*np.cos(o)])
class Odam:
    def __init__(s,J,tut,qR=None,qL=None): # J: bo'g'imlar; tut: qaysi qo'li band {'L','R'}; qR,qL: qurol (tutqich, uch)
        s.J={k:np.array(v,float) for k,v in J.items()}; s.tut=tut; s.q={'R':qR,'L':qL}; s.h=J['boy']/1.63; s.qin=None # qin: (qilich burilishi, tutqich joyi) - qilich qindaligida '-' suyagi
    def poza(s,pel=(0,0,0),pr=None,tr=None,br=None,oyL=None,oyR=None,qL=None,qR=None,quR=None,quL=None,tiz=None,pl=(8,8),plyon=0,yerda=True,et=None):
        """pel: tosning siljishi; pr/tr/br: tos, tana, bosh burilishi (tana tosga, bosh tanaga nisbatan); oy: (to'piq joyi, oyoq uchi pastga gradus, burilish); q: (yelka, bilak yo'nalishi, tanaga nisbatan) yoki None = o'z holati; qu: qurol yo'nalishi dunyoda"""
        J=s.J; I=np.eye(3); pr=I if pr is None else pr; tr=pr@(I if tr is None else tr); br=tr@(I if br is None else br); R={};T={}
        tos=J['tos']+np.asarray(pel,float); R['tos'],T['tos']=pr,tos; po=lambda n,ota,b0:T[ota]+R[ota]@(J[n]-b0)
        T['tana']=tos+pr@(J['bel']-J['tos']); R['tana']=tr; tn=lambda p:T['tana']+tr@(p-J['bel']); T['bosh']=tn(J['boyin']); R['bosh']=br
        for k,g in(('L',1),('R',-1)):
            e,d,w=J['yelka'+k],J['tirsak'+k],J['bilak'+k]; q=qL if k=='L' else qR; T['yelka'+k]=tn(e)
            if q is None: Ru=tr; Rf=tr
            else: a,b=np.asarray(q[0],float),np.asarray(q[1],float); Ru=tr@eng(d-e,a); Rf=Ru@eng(w-d,Ru.T@tr@b)
            R['yelka'+k]=Ru; T['bilak'+k]=T['yelka'+k]+Ru@(d-e); R['bilak'+k]=Rf; T['qol'+k]=T['bilak'+k]+Rf@(w-d); R['qol'+k]=Rf
            qu=quR if k=='R' else quL; tq=s.q[k]
            if tq is None: R['qurol'+k]=Rf; T['qurol'+k]=T['qol'+k]
            else: gr,uc=tq; T['qurol'+k]=T['qol'+k]+Rf@(gr-w); R['qurol'+k]=Rf if qu is None else Rf@eng(uc-gr,Rf.T@np.asarray(qu,float)) if qu is not None and len(qu)==3 else Rf
            h,t_,a=J['son'+k],J['tizza'+k],J['topiq'+k]; oy=oyL if k=='L' else oyR; hp=tos+pr@(h-J['tos'])
            if oy is None: oy=(a+[0,0,0],0,0)
            ap,uch,yw=(list(oy)+[0,0])[:3]; ap=np.asarray(ap,float); l1,l2=np.linalg.norm(t_-h),np.linalg.norm(a-t_); d=ap-hp; D=np.linalg.norm(d); Dm=(l1+l2)*.9985
            if D>Dm: d=d/D*Dm; D=Dm; ap=hp+d
            D=max(D,abs(l1-l2)+.01,.12); c=(l1*l1+D*D-l2*l2)/(2*l1*D); p=np.asarray(tiz[k] if tiz else ayl(Z,np.radians(yw))@np.array([g*.10,-1,0.]),float); p=pr@p if not tiz else p; u=birlik(d); p=birlik(p-u*(p@u)); kn=hp+u*l1*c+p*l1*np.sqrt(max(0,1-c*c))
            p0=np.array([0,-1,0.]); R['son'+k]=ram(kn-hp,p)@ram(t_-h,p0).T; T['son'+k]=hp; R['boldir'+k]=ram(ap-kn,p)@ram(a-t_,p0).T; T['boldir'+k]=kn; R['oyoq'+k]=ayl(Z,np.radians(yw))@ayl(X,np.radians(uch)) if yerda else R['boldir'+k]@ayl(X,np.radians(uch)); T['oyoq'+k]=ap
        Rp=pr if 0 else ayl(Z,np.arctan2(tr[1,0],tr[0,0])); T['plash1']=tn(J['plash1']); R['plash1']=Rp@ayl(Y,np.radians(plyon))@ayl(X,-np.radians(-pl[0])); T['plash2']=T['plash1']+R['plash1']@(J['plash2']-J['plash1']); R['plash2']=Rp@ayl(Y,np.radians(plyon*1.6))@ayl(X,np.radians(pl[1]))
        g=float(ss(.35,.9,pr[2,2])); past=pr.T@np.array([0,0,-1.]) # etak: old bo'lagi eng oldindagi, orqa bo'lagi eng orqadagi bo'g'imni yopadi
        for k in 'LR':
            h0,k0,a0=J['son'+k],J['tizza'+k],J['topiq'+k]; hp=T['son'+k]; kl=pr.T@(T['boldir'+k]-hp); al=pr.T@(T['oyoq'+k]-hp); l1=np.linalg.norm(k0-h0); r0=(k0-h0)/l1; fa=lambda v:np.arctan2(-v[1],max(-v[2],.02 if v[2]<0 else 1e-3) if v[2]<.0 else -v[2]+0)
            for o,sg in(('O',1),('B',-1)):
                t=[fa(kl),fa(al)*.75]; th=max(t+[-.12]) if sg>0 else min(t+[.12]); yn=kl[0]/l1-r0[0]
                if et is not None and sg<0: th=-np.radians(et[0]); yn=(1 if k=='L' else -1)*np.sin(np.radians(et[1]))
                d=np.array([yn,-np.sin(th)*np.sqrt(max(.05,1-yn*yn)),-np.cos(th)*np.sqrt(max(.05,1-yn*yn))]); Rl=eng([0,0,-1],d); e1=Rl@np.array([0,0,-l1]); q=birlik(al-e1); q2=past if (q[1]>past[1])==(sg>0) else q
                if et is not None: q2=birlik(q*.6+past*.4) if sg>0 else np.array([yn*.8,np.sin(np.radians(et[2])),-np.cos(np.radians(et[2]))])
                q2=birlik(q2*g+d*(1-g)); n='e'+o+k; R[n]=pr@Rl; T[n]=hp; R[n+'2']=pr@eng([0,0,-1],q2); T[n+'2']=hp+pr@Rl@np.array([k0[0]-h0[0],0,-l1])
        R['-'],T['-']=(I,np.zeros(3)) if s.qin is None else (pr@s.qin[0],tos+pr@(s.qin[1]-J['tos'])); B={'tos':'tos','tana':'bel','bosh':'boyin','plash1':'plash1','plash2':'plash2'}
        o=[]
        for n in SU:
            if n[0]=='e': kk=n[2]; b=J['son'+kk] if n[-1]!='2' else J['son'+kk]+np.array([J['tizza'+kk][0]-J['son'+kk][0],0,-np.linalg.norm(J['tizza'+kk]-J['son'+kk])]); o.append((R[n],T[n],b)); continue
            b=J[B[n]] if n in B else (J[{'yelka':'yelka','bilak':'tirsak','qol':'bilak','son':'son','boldir':'tizza','oyoq':'topiq'}[n[:-1]]+n[-1]] if n[:-1] in('yelka','bilak','qol','son','boldir','oyoq') else (s.q[n[-1]][0] if n[:5]=='qurol' and s.q[n[-1]] else J['bilak'+n[-1]] if n[:5]=='qurol' else s.q['R'][0] if s.qin is not None else np.zeros(3)))
            o.append((R[n],T[n],b))
        return o
def odam_klip(O,H,E): # H: ot harakati (faza -> ko'tarilish, engashish), E: egar joyi (tos markazi)
    J=O.J; h=O.h; hz=J['sonL'][2]; az=J['topiqL'][2]; tut=O.tut; bx=.095*h; hy=J['sonL'][1]; ty=J['topiqL'][1]; C={}
    sil=lambda f:[f(i/FZ) for i in range(FZ+1)]
    oz=lambda k,q:None if k in tut else q
    # --- turish: og'irlik bir oyoqdan ikkinchisiga, nafas
    sx=lambda k:(1 if k=='L' else -1)
    tx=J['tur']/2
    def tik(p,**k):
        w=np.sin(2*np.pi*p); n=np.sin(4*np.pi*p); d=dict(pel=(.022*w*h,0,-.012*h-.004*abs(w)),pr=eyl(2*w,0,1.6*w),tr=eyl(-1.5*w,1.0+.7*n,-1.8*w),br=eyl(5*np.sin(2*np.pi*p+1),1.5*n,0),oyL=((tx,ty,az),0,8),oyR=((-tx,ty+.03,az),0,-14),qL=oz('L',(yon_(3+1.5*n,9,1),yon_(16+2*n,5,1))),qR=oz('R',(yon_(3-1.5*n,9,-1),yon_(16-2*n,5,-1))),pl=(5+1.5*w,4+2*n)); d.update(k); return O.poza(**d)
    C['tik']=sil(tik)
    def oy_(q,S,D,ko,yug,x): # bitta to'piqning yo'li: q=0 tovon tegadi
        q=q%1; r=.135*h; 
        if q<D: y=-S*D*.5+S*q; u=q/D; a=(-20*(1-ss(0,.16,u))+46*ss(.60,1,u)**1.35) if not yug else (-5*(1-ss(0,.12,u))+52*ss(.42,1,u)); z=az
        else:
            u=(q-D)/(1-D); y0,y1=S*D*.5,-S*D*.5; v=S*(1-D); t=u; y=(2*t**3-3*t*t+1)*y0+(t**3-2*t*t+t)*v*1.0+(-2*t**3+3*t*t)*y1+(t**3-t*t)*v*.9; a=lin(u,[0,.18,.45,.75,.9,1],[46,58,28,-6,-20,-20]) if not yug else lin(u,[0,.2,.5,.8,1],[52,70,46,2,-5]); z=az+ko*(np.sin(np.pi*min(1,u**.72))**1.5)
        if a>0: t=np.radians(a); y,z=y-r+(r*np.cos(t)-(-0)*0)+(az*np.sin(t))*0, z+r*np.sin(t)*(1 if q<D else 1-ss(0,.7,(q-D)/(1-D))*.75)
        else: z+=.055*h*np.sin(np.radians(-a))
        return ((x,ty+y,z),a,0)
    def yur(p,**k):
        S=1.42*h; D=.62; c=np.cos(2*np.pi*p); s4=np.cos(4*np.pi*(p-.05)); sw=np.cos(2*np.pi*(p-.03)); d=dict(pel=(.020*h*np.sin(2*np.pi*(p-.05)),-.01,(-.040-.020*s4)*h),pr=eyl(-5*sw,2,-2.6*np.sin(2*np.pi*(p-.08))),tr=eyl(10*sw,2,2.6*np.sin(2*np.pi*(p-.08))),br=eyl(-5*sw,-2.5,0),oyL=oy_(p,S,D,.05*h,0,.075*h),oyR=oy_(p+.5,S,D,.05*h,0,-.075*h),qL=oz('L',(yon_(-24*c+1,7,1),yon_(-22*c+20,3,1))),qR=oz('R',(yon_(24*c+1,7,-1),yon_(22*c+20,3,-1))),pl=(11+3*s4,17+5*np.cos(4*np.pi*p-1.2)),plyon=2.5*c); d.update(k); return O.poza(**d)
    C['yur']=sil(yur)
    def yug(p,**k):
        S=2.75*h; D=.33; c=np.cos(2*np.pi*(p-.02)); v=np.cos(4*np.pi*(p-.15)); d=dict(pel=(.010*h*np.sin(2*np.pi*p),-.02,(-.075-.040*v)*h),pr=eyl(-8*c,7,-2.*np.sin(2*np.pi*p)),tr=eyl(17*c,6,1.5*np.sin(2*np.pi*p)),br=eyl(-9*c,-9,0),oyL=oy_(p,S,D,.30*h,1,.05*h),oyR=oy_(p+.5,S,D,.30*h,1,-.05*h),qL=oz('L',(yon_(-38*c-8,12,1),yon_(-30*c+78,-10,1))),qR=oz('R',(yon_(38*c-8,12,-1),yon_(30*c+78,-10,-1))),pl=(38+5*v,58+8*np.cos(4*np.pi*p-1.4)),plyon=4*c); d.update(k); return O.poza(**d)
    C['yugur']=sil(yug)
    def sak(p): # 0 siltanish: old tizza ko'tarilgan, orqa oyoq itargan, qo'llar oldinda; 1 qo'nish: cho'kkalaydi
        u=1-ss(.30,.72,p); q=ss(.72,1,p); hv=np.sin(np.pi*min(1,p/.8)); return O.poza(pel=(0,-.10*u-.02,-.05*u*h-.24*q*h),pr=eyl(0,16*u+16*q,0),tr=eyl(-12*u,12*u+18*q+4,0),br=eyl(8*u,-18*u-16*q,0),oyL=((.09*h,ty-.40*h*u-.10,az+(.36*u+.12*hv)*h*(1-q)),(26*u+6)*(1-q),4),oyR=((-.09*h,ty+.50*h*u+.05*(1-u)+.04*q,az+(.10*u+.20*hv*(1-u))*h*(1-q)),(66*u+20*hv*(1-u))*(1-q)+8*q,-6),qL=oz('L',(yon_(92*u+34*(1-u),10+16*(1-u),1),yon_(96*u+62*(1-u),6,1))),qR=oz('R',(yon_(-52*u+30*(1-u),16+12*(1-u),-1),yon_(-20*u+58*(1-u),10,-1))),pl=(20+18*hv,34+26*hv))
    C['sakra']=sil(sak)
    def yiq(p): # orqaga-yonga yiqiladi: tizza bukiladi, keyin chalqancha
        a=ss(0,.30,p); b=ss(.22,.78,p); zz=ss(.78,.9,p)*(1-ss(.9,1,p))*.03; el=(1-b)*(-hz*.42*a)+b*(-(hz-.13*h)); Q=ayl(X,np.radians(-86*b))@ayl(Z,np.radians(22*b)); py=.10*a+.42*b
        return O.poza(pel=(.05*b,py,el+zz),pr=Q,tr=eyl(8*a,18*a*(1-b)-2*b,6*a),br=eyl(30*b,20*a-30*b,8*b),oyL=((tx+.10*b,ty-.18*a-.12*b,az+.02*b),8+0*b,25*b),oyR=((-tx-.06*b,ty-.05*a-.28*b,az+.0*b),20*a-20*b,-30*b),qL=(yon_(30*a*(1-b)+10,20+45*b,1),yon_(60*a*(1-b)+12,25+50*b,1)),qR=(yon_(50*a*(1-b)+25*b,15+55*b,-1),yon_(80*a*(1-b)+20*b,15+75*b,-1)),pl=(5-88*b,4-88*b))
    C['yiqil']=sil(yiq)
    tur=O.tur
    kk=lambda p,X_,Y_:np.array([lin(p,X_,np.array(Y_,float)[:,i]) for i in range(len(Y_[0]))]) if np.ndim(Y_[0]) else lin(p,X_,Y_)
    def zarb(p,otda=0,uslub=0): # yuqori tana: (tr, qL, qR, quR, quL, pel, oyoqlar)
        f=ss(0,1,0); T_=[0,.18,.36,.50,.62,.80,1.]
        def K(*v): # silliq kalit kadrlar
            from scipy.interpolate import PchipInterpolator as PC; v=np.array(v,float); return PC(T_,v)(p)
        if tur=='nayza': # sanchish
            pas=-1 if otda else 0; yo=[0,0,-1,1][uslub] # 2 o'ngga, 3 chapga sanchadi
            tr=eyl(K(0,-26,-34,18,24,4,0)+yo*K(0,6,8,22,24,8,0),K(1,2,0,12+8*otda,13+8*otda,5,1),0); qR=(yon_(K(18,-32,-44,44,50,28,18),K(14,22,24,6,6,12,14),-1),yon_(K(70,46,40,68,66,72,70),K(6,2,0,2,2,5,6),-1)); d=np.array([0,-np.cos(np.radians(K(84,18,4,3+6*pas,4+6*pas,30,84))),np.sin(np.radians(K(84,18,4,3+6*pas-8*otda,4+6*pas-8*otda,30,84)))]); d=birlik(d+[yo*K(0,.05,.1,.45,.5,.15,0),0,-abs(yo)*K(0,0,0,.18,.2,0,0)]); return dict(tr=tr,qR=qR,qL=(yon_(K(20,34,42,20,14,20,20),12,1),yon_(K(50,80,86,52,44,50,50),-12,1)),quR=d),(0,K(0,.05,.07,-.12,-.13,-.04,0),K(0,-.02,-.03,-.06,-.06,-.02,0))
        if tur=='kamon': # yoy tortish va otish
            t=K(0,.5,.95,1,1,.45,0); yw=K(0,-30,-52,-52,-50,-22,0); o=K(0,0,0,0,1,1,.2); g=np.radians(-yw); old=np.array([np.sin(np.radians(-yw))*1.,0,0]); 
            dn=ayl(Z,np.radians(-yw)); olga=dn@np.array([0,-1,.10+.12*otda]); qL=(yon_(8,10,1)*(1-t)+olga*t,yon_(18,5,1)*(1-t)+olga*t); ch=dn@birlik(np.array([-.75-.2*o,-.35+.7*o,.05])); fo=dn@birlik(np.array([.80,-.45,.35])) if o<.5 else dn@birlik(np.array([.25,.1,.7])); qR=(yon_(8,10,-1)*(1-t)+ch*t,yon_(18,5,-1)*(1-t)+fo*t); return dict(tr=eyl(yw,1,0),br=eyl(-yw*.92,0,0),qL=qL,qR=qR,quL=birlik(np.array([0,-.10*t,1]))),(0,0,0)
        if uslub==0: # tepadan chopish
            tr=eyl(K(0,-22,-30,22,34,10,0),K(1,-4,-6,16+6*otda,18+6*otda,6,1),K(0,-6,-8,-6*otda,-10*otda,0,0)); qR=(yon_(K(12,95,150,72,38,18,12),K(12,30,24,8+14*otda,0+16*otda,8,12),-1),yon_(K(42,150,205,84,40,34,42),K(4,8,0,-2+12*otda,-22+30*otda,-6,4),-1)); a=K(55,120,205,60,-22,20,55); quR=birlik(np.array([K(0,-.1,-.15,0,.45-.7*otda,.2,0),-np.sin(np.radians(180-a)) if 0 else -np.cos(np.radians(a)),np.sin(np.radians(a))]))
        elif uslub==2: # otda, o'ng tomonga: orqadan oldinga yalab o'tadi
            tr=eyl(K(0,-24,-38,-8,18,8,0),K(1,4,8,14,12,5,1),K(0,-6,-12,-17,-11,-4,0)); qR=(yon_(K(12,-10,-32,36,78,42,12),K(12,48,66,56,14,10,12),-1),yon_(K(42,10,-22,42,88,62,42),K(4,56,76,48,-12,0,4),-1)); a=np.radians(K(55,42,34,-24,4,38,55)); b=np.radians(K(0,-85,-150,-68,16,6,0)); quR=birlik(np.array([np.sin(b)*np.cos(a),-np.cos(b)*np.cos(a),np.sin(a)]))
        elif uslub==3: # otda, chap tomonga: boshdan oshirib chopadi
            tr=eyl(K(0,-10,-14,30,42,16,0),K(1,0,-4,14,18,6,1),K(0,0,4,13,16,6,0)); qR=(yon_(K(12,100,150,95,68,35,12),K(12,22,12,-24,-34,-5,12),-1),yon_(K(42,150,200,95,52,45,42),K(4,0,-10,-34,-44,-10,4),-1)); a=np.radians(K(55,115,190,50,-28,24,55)); quR=birlik(np.array([K(0,0,.1,.55,.9,.3,0),-np.cos(a),np.sin(a)]))
        else: # yondan yalab urish
            tr=eyl(K(0,30,44,-6,-40,-14,0),K(1,4,5,10,8,4,1),0); qR=(yon_(K(12,60,72,74,50,20,12),K(12,-34,-44,0,52,30,12),-1),yon_(K(42,84,80,82,62,40,42),K(4,-60,-78,0,62,24,4),-1)); a=K(55,50,30,4,8,34,55); b=np.radians(K(0,75,105,0,-88,-40,0)); quR=birlik(np.array([np.sin(b)*np.cos(np.radians(a)),-np.cos(b)*np.cos(np.radians(a)),np.sin(np.radians(a))]))
        qL=(yon_(K(24,40,46,22,14,20,24),14,1),yon_(K(70,86,92,64,54,64,70),-22,1)); return dict(tr=tr,qR=qR,qL=qL,quR=quR),(0,K(0,.04,.05,-.09,-.10,-.03,0),K(0,-.02,-.02,-.06,-.07,-.02,0))
    def fz(p,u): # piyoda: old oyoq bilan qadam tashlab uradi
        d,pe=zarb(p,0,u); st=ss(.30,.5,p)*(1-ss(.8,1,p)); return O.poza(pel=(0,pe[1],-.05*h+pe[2]),oyL=((tx*.9,ty-.10-.20*st,az+.05*np.sin(np.pi*st)),0,6),oyR=((-tx,ty+.20,az+.03*st),22*st,-26),pl=(10,12+10*st),**d)
    C['zarba1']=sil(lambda p:fz(p,0)); C['zarba2']=sil(lambda p:fz(p,1))
    def qal(p): # to'siq: qalqon yoki bilak oldinda, sal orqaga siltanadi
        k=ss(0,.2,p)*(1-ss(.65,1,p)); z_=np.sin(np.pi*ss(.2,.6,p)); return O.poza(pel=(0,.05*z_,(-.05-.06*k)*h),tr=eyl(-24*k,6*k-7*z_,0),br=eyl(18*k,2,0),oyL=((tx*.9,ty-.14,az),0,6),oyR=((-tx,ty+.20,az),0,-26),qL=(yon_(8+66*k,10,1),yon_(16+84*k,5-50*k,1)),qR=(yon_(8-20*k,12,-1),yon_(30+30*k,4,-1)),quR=birlik([-.3,-.5,.8]) if tur!='kamon' else None,pl=(8,10))
    C['qalqon']=sil(qal)
    # --- otda
    e=np.array(E,float); of=J['topiqL']; UZ=np.array([.345,.085,.945]); l=np.linalg.norm(J['tizzaL']-J['sonL'])+np.linalg.norm(J['topiqL']-J['tizzaL'])
    def ot(p,f,eg=0,qoy=None,ko=0,**k): # f: 0 tik 1 qadam 2 yo'rtish 3 chopish
        b=H(f,p) if f is not None else (k.pop('ty',0),k.pop('te',0)); a=b[1]; ez=e+[0,0,b[0]*.55*(1)]; Rh=ayl(X,-a); O_=np.array([0,.2,1.]); sd=lambda q:O_+Rh@(np.asarray(q,float)-O_)+[0,0,b[0]]
        tosz=sd(e+[0,0,ko])-J['tos']; yb=np.array([0,0,0.]); pt=UZ; ol=(sd(pt),-14,6); or_=(sd(pt*[-1,1,1]),-14,-6); s4=np.sin(4*np.pi*p); s2=np.sin(2*np.pi*p); w=[0,.4,.5,1,1.2][f or 0]
        d=dict(et=(58,24,48),pel=tosz,pr=eyl(0,np.degrees(-a)*.5-6+eg*.35,0),tr=eyl(0,7+eg*.65+w*2.5*s2-np.degrees(-a)*.6,0),br=eyl(0,-4-eg*.75-w*1.5*s2,0),oyL=ol,oyR=or_,tiz=dict(L=np.array([.62,-1,.25]),R=np.array([-.62,-1,.25])),qL=oz('L',(yon_(22+3*w*s2,8,1),yon_(64+4*w*s2,-18,1))),qR=oz('R',(yon_(20+3*w*s2,9,-1),yon_(70+5*w*s2,-14,-1))) if tur is None or tur=='kamon' else (yon_(6+3*w*s2,16,-1),yon_(62+5*w*s2,2,-1)),quR=None if tur is None else birlik([-.10,-.35,1]) if tur!='nayza' else birlik([-.05,-.22,1]),pl=[(20,40),(22,42),(30,52+4*s4),(50+4*s2,76+8*s2),(58+5*s2,84+9*s2)][f or 0])
        if 'qL' in k or 'qR' in k or 'quR' in k: pass
        d.update(k); return O.poza(**d)+[(Rh,O_+[0,0,b[0]],O_)] # 28-suyak: ot tanasi, kiyim uning ustida sirpanadi (shader/odam.gdshader)
    C['ottik']=sil(lambda p:ot(p,0,br=eyl(7*np.sin(2*np.pi*p),-4,0))); C['otyur']=sil(lambda p:ot(p,1)); C['otyort']=sil(lambda p:ot(p,2,ko=.03*(.5+.5*np.cos(4*np.pi*p)))); C['otchop']=sil(lambda p:ot(p,3,eg=16)); C['otyel']=sil(lambda p:ot(p,4,eg=36,ko=.06+.02*np.sin(2*np.pi*p)))
    def oz_(p,u):
        d,_=zarb(p,1,u); d.pop('pel',None); return ot(p,0,eg=4,**d)
    for n,u in(('otzarba',0),('otzarba2',2),('otzarba3',3)):
        if u==0 or tur!='kamon': C[n]=sil(lambda p,u=u:oz_(p,u))
    C['ottoxta']=sil(lambda p:ot(0,None,ty=TOXTA[0],te=TOXTA[1],eg=-22,br=eyl(0,10,0),pl=(16,30),**({} if 'L' in tut else dict(qL=(yon_(-20,14,1),yon_(66,-8,1)))),**({} if 'R' in tut or tur else dict(qR=(yon_(-20,14,-1),yon_(66,-8,-1)))))) # jilovni tortib, orqaga suyanadi
    C['otsakra']=sil(lambda p:ot(0,None,te=.30*(1-2*p),eg=34*(1-p)-14*p-np.degrees(.3)*(1-2*p)*.5,ko=.07,pl=(30+30*p,40+45*p)))
    def minish(p): # yerdan (chap yonda) egarga
        k=[0,.16,.34,.56,.76,1.]; sd=lambda *v:np.array([lin(p,k,np.array(v,float)[:,i]) for i in range(3)]); from scipy.interpolate import PchipInterpolator as PC; sd=lambda *v:PC(k,np.array(v,float))(p); tz=J['tos'][2]; q=ot(0,0); x0=.80
        pel=sd((x0,-.05,tz-.01),(x0-.08,-.04,tz-.05),(x0-.16,-.02,tz+.12),(.40,.02,e[2]+.02),(.16,.10,e[2]+.14),tuple(e)); uzL=UZ+[.03,0,0]; uzR=uzL*[-1,1,1]
        aL=sd((x0+.09,ty,az),(x0-.16,-.18,uzL[2]+.02),uzL,uzL,uzL,UZ); aR=sd((x0-.09,ty,az),(x0-.06,ty+.05,az),(x0-.10,ty+.10,az+.16),(.46,.42,e[2]-.30),(-.18,.72,e[2]+.10),UZ*[-1,1,1]); yw=PC(k,[78,78,66,34,8,0])(p); eg_=PC(k,[2,10,18,30,24,1])(p); ql=(yon_(PC(k,[40,95,88,50,34,22])(p),8,1),yon_(PC(k,[60,118,104,70,70,76])(p),-10,1)); qr=(yon_(PC(k,[30,100,92,62,40,20])(p),6,-1),yon_(PC(k,[50,112,100,80,74,70])(p),-10,-1)); m=np.radians(-yw); f=ayl(Z,m)@np.array([0,-1,.1]); t2=ss(.5,1,p)
        return O.poza(pel=pel-J['tos'],pr=eyl(-yw,eg_*.4-6*t2,0),tr=eyl(0,eg_*.6+7*t2,0),br=eyl(0,-eg_*.7,0),oyL=(aL,-14*t2+10*(1-t2)*ss(.1,.2,p),-yw*(1-t2)),oyR=(aR,PC(k,[0,10,40,45,20,-14])(p),-yw),tiz=dict(L=f*(1-t2)+t2*np.array([.62,-1,.25]),R=f*(1-ss(.5,.7,p))+ss(.5,.7,p)*np.array([-.62,-1,.25])),qL=ql,qR=qr,pl=(14+12*p,16+24*p))
    C['min']=sil(minish)
    def oty(p): # egardan yonga qulaydi
        b=ss(.05,.62,p); q=ss(.45,1,p); c0=e; c1=np.array([-.95,.35,.13*h]); y=c0*(1-b)+c1*b; y[2]=c0[2]*(1-b*b)+c1[2]*b*b; Q=ayl(Y,np.radians(-78*b))@ayl(X,np.radians(-20*b)); a1=y+Q@np.array([.16,-.10-.25*q,-.80*l]); a2=y+Q@np.array([-.16,.10,-.86*l]); a1[2]=max(a1[2],az); a2[2]=max(a2[2],az)
        return O.poza(pel=y-J['tos'],pr=Q,tr=eyl(10*b,14*b,-8*b),br=eyl(0,20*b,-14*b),oyL=(a1,20,0),oyR=(a2,30,0),tiz=dict(L=Q@np.array([.4,-1,.1]),R=Q@np.array([-.4,-1,.1])),qL=(yon_(30+40*b,30*b+10,1),yon_(60,40*b,1)),qR=(yon_(40+70*b,20,-1),yon_(80+50*b,10,-1)),pl=(20-60*b,30-70*b),yerda=False)
    C['otyiqil']=sil(oty)
    def ish(p): # ikki qo'llab ish: ketmon, bolg'a, supurgi
        a=.5-.5*np.cos(2*np.pi*p); b=a**1.6; return O.poza(pel=(0,.05-.10*(1-b),-.07*h),pr=eyl(0,8+10*(1-b),0),tr=eyl(-6,10+22*(1-b),0),br=eyl(0,10*(1-b)-6*b,0),oyL=((tx*1.1,ty-.16,az),0,8),oyR=((-tx*1.1,ty+.16,az),0,-20),qL=(yon_(40+62*b,-6,1),yon_(52+75*b,-22,1)),qR=(yon_(34+86*b,2,-1),yon_(60+92*b,-14,-1)),quR=birlik([0,-np.cos(np.radians(-35+150*b)),np.sin(np.radians(-35+150*b))]) if O.q['R'] is not None else None,pl=(10,10))
    C['ish']=sil(ish)
    def gap(p): # gapirganda qo'l bilan tushuntiradi
        a=np.sin(2*np.pi*p); b=np.sin(4*np.pi*p+.6); c=.5-.5*np.cos(2*np.pi*p); return tik(p,br=eyl(6*a,3*b,2*a),qR=(yon_(14+26*c,12,-1),yon_(62+40*c+12*b,2+16*a,-1)) if O.q['R'] is None and 'R' not in tut else oz('R',(yon_(3,9,-1),yon_(16,5,-1))),qL=(yon_(10+8*b,12,1),yon_(46+20*c-8*b,6,1)) if O.q['L'] is None and 'L' not in tut else oz('L',(yon_(3,9,1),yon_(16,5,1))))
    C['gap']=sil(gap)
    def otir(p): # chordana qurib o'tiradi
        n=np.sin(2*np.pi*p); zt=.12*h; return O.poza(pel=(0,.02,zt-J['tos'][2]),pr=eyl(0,-6,0),tr=eyl(2*n,9+.8*n,0),br=eyl(8*np.sin(2*np.pi*p+.8),4,0),oyL=((-.13*h,-.30*h,.07),30,-60),oyR=((.13*h,-.20*h,.07),30,60),tiz=dict(L=np.array([1,-.45,.15]),R=np.array([-1,-.45,.15])),qL=(yon_(24,20,1),yon_(58+3*n,-30,1)),qR=(yon_(24,20,-1),yon_(58-3*n,-30,-1)),pl=(20,60),yerda=False)
    C['otir']=sil(otir)
    if O.qin is not None: # faqat Temurda
        def qol(k,joy,tr,tq): # qo'l uchini shu joyga yetkazadi (tos joyida turganda); tq: tirsak tomoni
            a,b,c=(J[n+k] for n in('yelka','tirsak','bilak')); l1,l2=np.linalg.norm(b-a),np.linalg.norm(c-b); d=tr.T@(np.asarray(joy,float)-J['bel'])-(a-J['bel']); D=min(np.linalg.norm(d),(l1+l2)*.995); u=birlik(d); x=(l1*l1+D*D-l2*l2)/(2*l1*D); t=birlik(np.asarray(tq,float)-u*(u@np.asarray(tq,float))); e_=u*x*l1+t*l1*np.sqrt(max(0,1-x*x)); return birlik(e_),birlik(u*D-e_)
        from scipy.interpolate import PchipInterpolator as PC
        Rq,g=O.qin; d=Rq@birlik(O.q['R'][1]-O.q['R'][0])
        def qin_(p): # qilichni ko'tarib, uchini qinga to'g'rilab, surib kiritadi; .75 dan keyin qo'l bo'shaydi
            T_=[0,.22,.42,.55,.75,.84,1.]; tr=eyl(PC(T_,[0,-4,16,24,22,12,0])(p),PC(T_,[1,2,8,12,12,5,1])(p),0); r0=np.array([-.27,-.06,.92])
            jo=PC(T_,np.array([r0,[-.14,-.42,1.18],[.02,-.46,1.22],g-d*.36,g,g+[-.10,-.10,.02],r0]))(p); yo=birlik(PC(T_,np.array([[-.1,-.55,.8],[.25,-.6,.75],[.75,-.25,.35],d,d,d,d]))(p)); q=dict(qR=qol('R',jo,tr,[-.7,.3,-.6]),qL=qol('L',PC(T_,np.array([[.27,-.06,.92],[.24,-.12,1.0],g+d*.10,g+d*.10,g+d*.10,[.24,-.1,.97],[.27,-.06,.92]]))(p),tr,[.8,.5,-.3]))
            return tik(0,tr=tr,br=eyl(PC(T_,[0,0,6,14,14,4,0])(p),PC(T_,[0,4,14,22,18,6,0])(p),0),quR=yo,**q)
        C['qin']=sil(qin_)
        def chok(p): # turgan joyidan cho'kkalab, keyin chordana quradi
            T_=[0,.38,.68,1.]; K=lambda *v:PC(T_,np.array(v,float))(p); zt=.12*h; b=ss(.6,1,p); return O.poza(pel=(0,K(0,.10,.12,.02),K(-.012*h,-.30*h,-.62*h,zt-J['tos'][2])),pr=eyl(0,K(0,14,8,-6),0),tr=eyl(0,K(1,26,24,9),0),br=eyl(0,K(1.5,-10,-6,4),0),oyL=(K((tx,ty,az),(tx,ty-.02,az),(tx*.8,ty-.16,az+.01),(-.13*h,-.30*h,.07)),K(0,6,4,30),K(8,8,0,-60)),oyR=(K((-tx,ty+.03,az),(-tx,ty+.05,az),(-tx*.8,ty-.06,az+.01),(.13*h,-.20*h,.07)),K(0,10,6,30),K(-14,-10,0,60)),
                tiz=dict(L=K((.1,-1,0),(.2,-1,0),(.7,-.8,.1),(1,-.45,.15)),R=K((-.1,-1,0),(-.2,-1,0),(-.7,-.8,.1),(-1,-.45,.15))),qL=(yon_(K(3,30,34,24),K(9,14,18,20),1),yon_(K(16,62,60,58),K(5,-4,-20,-30),1)),qR=(yon_(K(3,30,34,24),K(9,14,18,20),-1),yon_(K(16,62,60,58),K(5,-4,-20,-30),-1)),pl=(K(8,40,40,20),K(8,44,58,60)),yerda=p<.8)
        C['chok']=sil(chok)
    return C
# --- ot: malumot/yurish.json dagi haqiqiy burchaklar
OS=['tana','boyin','bosh','dum1','dum2','oL1','oL2','oL3','oR1','oR2','oR3','hL1','hL2','hL3','hL4','hR1','hR2','hR3','hR4','-']; OK=['tik','qadam','yort','chop','sakra','yiqil','otla','sapchi','yeldir','toxta']
# har oyoqning o'z bo'g'imlari (balandlik, z), oxirgisi tuyoq: modeldagi ot o'ng orqa oyog'ini oldinroqqa qo'yib turibdi, umumiy bo'g'im bilan u buzilib bukilardi
OYOQ=dict(oL=[(1.02,-.26),(.60,-.23),(.30,-.215),(.085,-.255)],oR=[(1.02,-.26),(.60,-.265),(.30,-.284),(.085,-.34)],hL=[(1.16,.62),(.90,.55),(.56,.86),(.26,.86),(.085,.82)],hR=[(1.16,.62),(.90,.53),(.56,.74),(.26,.67),(.085,.59)])
TOXTA=(-.075,.13) # to'xtayotgan otning tanasi: pasayishi, boshi tomoni ko'tarilishi
def ot_kinem(yurish,J):
    G=[None]+[np.array(yurish[k],float) for k in('qadam2','yort2','chop2','yel2')] # asbob/tuyoq.py: tuyoq yerda sirpanmaydi
    def H(f,p):
        if not f: return (.004*np.sin(2*np.pi*p),0)
        t=np.array([x for x in G[f][4]]); i=p%1*FZ; a=int(i)%FZ; k=i-int(i); r=t[a]*(1-k)+t[(a+1)%FZ]*k; return r[0],r[1]
    def B(f,q,p): t=G[f][q]; i=p%1*FZ; a=int(i)%FZ; k=i-int(i); return t[a]*(1-k)+t[(a+1)%FZ]*k
    def poza(b=None,ty=0,te=0,by=0,bo=0,du=(0,0),duy=0,Q=None,s=(0,0,0),bw=0,bs=(0,0,0)): # bs: bo'yin asosi kurak bilan birga siljiydi; b: 4 oyoq burchaklari; te tana engashishi (rad, bosh tepaga +)
        O_=np.array([0,.2,1.]); Rt=ayl(X,-te)@(np.eye(3) if Q is None else Q); tn=lambda p:O_+Rt@(np.asarray(p,float)-O_)+[0,0,ty]+np.asarray(s); o={'tana':(Rt,tn(np.zeros(3)))}; ek=lambda ota,piv,a,o_=X:(lambda R0,t0:(R0@ayl(o_,a),t0+R0@piv-R0@ayl(o_,a)@piv))(*ota)
        A=lambda ota,piv,a:ek(ota,np.array([0,piv[1],piv[0]]),a)
        o['boyin']=A(o['tana'],J['boyin'],by); o['boyin']=(o['boyin'][0],o['boyin'][1]+np.asarray(bs))
        if bw: R0,t0=o['boyin']; pv=np.array([0,J['boyin'][1],J['boyin'][0]]); W=ayl(Z,bw); o['boyin']=(R0@W,t0+R0@pv-R0@W@pv)
        o['bosh']=A(o['boyin'],J['bosh'],bo); o['dum1']=A(o['tana'],J['dum1'],du[0]); R0,t0=o['dum1']; pv=np.array([0,J['dum1'][1],J['dum1'][0]]); W=ayl(Y,duy); o['dum1']=(R0@W,t0+R0@pv-R0@W@pv); o['dum2']=A(o['dum1'],J['dum2'],du[1])
        for n,q,k in(('oL',0,3),('oR',1,3),('hL',2,4),('hR',3,4)):
            ota=o['tana']
            if b is not None and k==3 and b[q][3]: ota=(ota[0],ota[1]+ota[0]@np.array([0,b[q][3],0])) # kurak sirpanishi (yeldirish)
            for i in range(k): ota=A(ota,OYOQ[n][i],(-b[q][i] if b is not None else 0)); o[n+str(i+1)]=ota
        o['-']=(np.eye(3),np.zeros(3)); PV={'tana':np.array([0,.2,1.])}; PV.update({n:np.array([0,J[n][1],J[n][0]]) for n in('boyin','bosh','dum1','dum2')}); PV.update({n:np.array([0,OYOQ[n[:2]][int(n[2])-1][1],OYOQ[n[:2]][int(n[2])-1][0]]) for n in OS if n[1:2] in 'LR' and n!='-'}); return [(o[n][0],o[n][0]@PV.get(n,np.zeros(3))+o[n][1],PV.get(n,np.zeros(3))) for n in OS]
    C={}; sil=lambda f:[f(i/FZ) for i in range(FZ+1)]
    C['tik']=sil(lambda p:poza(ty=.004*np.sin(2*np.pi*p),by=.05*np.sin(2*np.pi*p),bo=.05*np.sin(4*np.pi*p+1),bw=.10*np.sin(2*np.pi*p+.7),du=(0,.03),duy=.22*np.sin(4*np.pi*p)*ss(.1,.4,p)*(1-ss(.5,.8,p)))) 
    for k,f,d in(('qadam',1,.10),('yort',2,.35),('chop',3,.75),('yeldir',4,1.05)):
        def g(p,f=f,d=d): t=B(f,4,p); return poza([B(f,q,p) for q in range(4)],ty=t[0],te=t[1],by=-t[2]+[0,0,-.06,-.22,.50][f],bo=[0,.02,.06,.20,-.30][f]+t[2]*.4,du=(d+.08*np.sin(2*np.pi*p),-.25*d),duy=[0,.05,.05,.03,.02][f]*np.sin(2*np.pi*p))
        C[k]=sil(g)
    def sk(p): # 0 ko'tarilish: old oyoqlar yig'iladi, orqasi itaradi; 1 tushish: old oyoqlar cho'ziladi
        u=1-ss(.1,.9,p); a=np.array([1.05,-1.75,-.6,0])*u+np.array([.75,-.25,0,0])*(1-u); h=np.array([-.75,.25,.1,-.5])*u+np.array([.35,-.75,.95,-.4])*(1-u); return poza([a+[.1,.1,0,0],a-[.05,.05,0,0],h+[.1,0,0,0],h-[.05,0,0,0]],te=.30*(1-2*p),by=-.25*(1-2*p),bo=.1,du=(.6,-.1))
    C['sakra']=sil(sk)
    def yq(p): # old tizzalariga cho'kib yonga ag'anaydi
        a=ss(0,.35,p); b=ss(.25,.8,p); Q=ayl(Y,np.radians(-86*b)); f=np.array([.5*a,-1.5*a,-.6*a,0]); h=np.array([.35*a,-.6*a,.5*a,-.3*a]); return poza([f*(1-.4*b),f*(1-.6*b)*.8,h*(1-.3*b),h*(1-.5*b)*.7],ty=-.32*a*(1-b)-.72*b,te=-.16*a*(1-b),by=-.35*a+.1*b,bo=.2*a,du=(.1,.1),Q=Q,s=(-.45*b,0,0))
    C['yiqil']=sil(yq)
    def tx_(p): # keskin to'xtash: orqa oyoqlari qorni ostiga kirib sirpanadi, old oyoqlari oldinga tirab qadam tashlaydi
        from scipy.optimize import least_squares
        ty,te=TOXTA; b=[]
        for q in range(4):
            Jj=OYOQ[('oL','oR','hL','hR')[q]]; u=(p+.5*(q%2))%1
            if q<2: D=.55; S_=1.3; v=max(0,(u-D)/(1-D)); h_,z_=(.085,-.40+S_*(u-D/2)) if u<D else (.085+.17*np.sin(np.pi*v),-.40+S_*D*(.5-ss(0,1,v)))
            else: h_,z_=.085,.36+.05*np.sin(2*np.pi*u)
            c,s=np.cos(te),np.sin(te); a=np.array([h_-ty-1.,z_-.2]); T=np.array([a[0]*c+a[1]*s,a[1]*c-a[0]*s])+[1.,.2]
            def kin(x):
                r=np.array(Jj[-1],float)
                for (y,z),g_ in reversed(list(zip(Jj[:-1],x))): c,s=np.cos(g_),np.sin(g_); w=r-[y,z]; r=np.array([w[0]*c-w[1]*s+y,w[0]*s+w[1]*c+z])
                return r
            x0=np.array([.25,-.25,0.]) if q<2 else np.array([.85,-.75,.55,-.55])+(q==3)*np.array([-.05,-.25,.1,-.2]); x=least_squares(lambda x:np.r_[(kin(x)-T)*20,(x-x0)*.5],x0).x; b.append(np.r_[x,np.zeros(4-len(x))])
        return poza(b,ty=ty,te=te,by=-.30+.05*np.sin(4*np.pi*p),bo=.32,du=(.35,-.1))
    C['toxta']=sil(tx_)
    C['otla']=sil(lambda p:poza(by=2.03+.03*np.sin(4*np.pi*p),bo=-1.45+.05*np.sin(8*np.pi*p),bw=.10*np.sin(2*np.pi*p),te=-.17,ty=.025,bs=(0,-.045,-.19),b=[np.array([.43,0,0,0]),np.array([-.28,0,0,0]),np.array([.10,0,0,0]),np.array([.10,0,0,0])],duy=.3*np.sin(4*np.pi*p))) # tumshuq o't ichiga yetadi: kurak pastga suriladi, old oyoqlar keriladi
    def sp(p): # orqa oyoqlarida turadi
        a=ss(0,.35,p)*(1-ss(.62,1,p)); return poza([np.array([.9,-1.6,-.5,0])*a+[.25*a*np.sin(9*p),0,0,0],np.array([.6,-1.8,-.4,0])*a,np.array([.42,-.35,.30,-.2])*a,np.array([.36,-.30,.26,-.2])*a],te=.62*a,ty=.20*a,by=-.30*a,bo=.25*a,du=(-.1*a,.1),s=(0,.18*a,0))
    C['sapchi']=sil(sp)
    return C,H
def tekstura(C,nomlar,G=np.array([[-1,0,0],[0,0,1.],[0,1,0]])): # (bo'yi = suyak*2, eni = klip*33, 4): kvaternion va siljish, o'yin sanog'ida
    from scipy.spatial.transform import Rotation as Ro
    if len(C[nomlar[0]][0])==len(SU): O_=np.array([0,.2,1.]); C={n:[f+[(np.eye(3),O_,O_)] if len(f)==len(SU) else f for f in C[n]] for n in nomlar}
    A=np.zeros((len(C[nomlar[0]][0])*2,len(nomlar)*33,4),'f')
    for c,n in enumerate(nomlar):
        P=C[n]; q=np.array([[Ro.from_matrix(G@R@G.T).as_quat() for R,_,_ in f] for f in P]); t=np.array([[G@t for _,t,_ in f] for f in P])
        if c: q0=ASOS
        else: q0=q[0]; q0=q0*np.where(q0[:,3:]<0,-1,1); ASOS=q0
        for i in range(33): s=np.sign((q[i]*(q0 if i==0 else q[i-1])).sum(1)); s[s==0]=1; q[i]*=s[:,None]
        A[0::2,c*33:c*33+33]=q.transpose(1,0,2); A[1::2,c*33:c*33+33,:3]=t.transpose(1,0,2)
    return A,np.array([G@b for _,_,b in C[nomlar[0]][0]])
