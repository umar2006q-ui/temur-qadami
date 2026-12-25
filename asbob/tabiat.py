"""Buta, xarsang va ko'cha buyumlari (qala.py, daraxt.py va manzara.py dan keyin). Yangi rasm yo'q: daraxt.png va qala.jpg atlaslari, tosh qoya rasmini dunyo o'qidan oladi.
python3 asbob/tabiat.py : model/daraxt2{,_uzoq}.glb, model/tosh{0,1,2}{,_uzoq}.glb, model/buyum{0..5}.glb (5: ko'cha qudug'i), model/chiroq.glb, malumot/tosiq.json ga qo'shiladi. Buyumlar devorga -z tomoni bilan taqaladi"""
import ast,json,struct
import numpy as np
def ol(f,*nom): # modul butun ishlamaydi (yuklangan modellar kerak): faqat quruvchilari (ibodat.py dagidek)
    t=open(f).read(); return '\n'.join(ast.get_source_segment(t,n) for n in ast.parse(t).body if getattr(n,'name','') in nom)
r=np.random.default_rng(7); rav=None; exec(ol('asbob/qala.py','Q','birlash','kuza','otin','soyabon','xirmon')); exec(ol('asbob/jangchi.py','yoz'))
# ---- buta: ildizdan tarqalgan shoxlar (atlasdagi bargli shox, poyasi pastda)
def buta(n,bolak):
    V=[];N=[];U=[];F=[];S=[]
    for k in range(n):
        a=k*2.4+r.uniform(-.3,.3); tik=(k+.5)/n; og=np.radians(12+62*tik+r.uniform(-7,7)); L=r.uniform(.82,1.02)*(1.02-.30*tik); en=L*.42
        d=np.array([np.sin(a),0,np.cos(a)]); y=np.array([np.cos(a),0,-np.sin(a)]); b=len(V); p=d*.03
        for j in range(bolak+1):
            t=j/bolak; o=og+.35*t; q=p+(d*np.sin(o)+np.array([0,np.cos(o),0]))*L*t
            for e in(-1,1): V.append(q+y*e*en); N.append(d*.55*t+[0,.8,0]+y*e*.35); U.append([.375+e*.121,.512+.482*t]); S.append(.42+.58*t)
            if j: i=b+2*j; F+=[[i-2,i-1,i+1],[i-2,i+1,i]]
    V=np.array(V); V[:,1]=V[:,1].clip(0); N=np.array(N); N/=np.linalg.norm(N,axis=1,keepdims=True); S=np.array(S); return V,N,np.array(U),np.array(F),np.zeros(len(V)),np.c_[S,S,S,np.zeros(len(V))]
yoz('daraxt2',buta(15,2)); yoz('daraxt2_uzoq',buta(6,1))
# ---- xarsang: tekisliklar bilan yo'nilgan qirrali tosh, yonida ushalgan bo'laklari
def shar(k):
    g=(1+5**.5)/2; V=[np.array(v,float)/np.hypot(1,g) for v in((-1,g,0),(1,g,0),(-1,-g,0),(1,-g,0),(0,-1,g),(0,1,g),(0,-1,-g),(0,1,-g),(g,0,-1),(g,0,1),(-g,0,-1),(-g,0,1))]
    F=[(0,11,5),(0,5,1),(0,1,7),(0,7,10),(0,10,11),(1,5,9),(5,11,4),(11,10,2),(10,7,6),(7,1,8),(3,9,4),(3,4,2),(3,2,6),(3,6,8),(3,8,9),(4,9,5),(2,4,11),(6,2,10),(8,6,7),(9,8,1)]
    for _ in range(k):
        m={}
        def orta(a,b):
            q=(min(a,b),max(a,b))
            if q not in m: v=V[a]+V[b]; m[q]=len(V); V.append(v/np.linalg.norm(v))
            return m[q]
        F=[t for a,b,c in F for x,y,z in [(orta(a,b),orta(b,c),orta(c,a))] for t in((a,x,z),(b,y,x),(c,z,y),(x,y,z))]
    return np.array(V),np.array(F)
def tosh(k,o,olcham,yuz):
    D,F=shar(k); n=r.standard_normal((yuz,3)); n/=np.linalg.norm(n,axis=1,keepdims=True); h=r.uniform(.62,1.,yuz); u=(D@n.T).clip(.05); R=np.minimum((h/u).min(1),1.15)*(1+.035*r.standard_normal(len(D)))
    V=D*R[:,None]*olcham+o; P=V[F]; fn=np.cross(P[:,1]-P[:,0],P[:,2]-P[:,0]); s=np.zeros_like(V); [np.add.at(s,F[:,i],fn) for i in range(3)]
    s/=np.linalg.norm(s,axis=1,keepdims=True); fn/=np.linalg.norm(fn,axis=1,keepdims=True); N=.7*fn[:,None]+.3*s[F]; N/=np.linalg.norm(N,axis=2,keepdims=True); return P.reshape(-1,3),N.reshape(-1,3)
def ber(nom,b): V,N=(np.concatenate([x[j] for x in b]) for j in(0,1)); w=.62+.38*(V[:,1]/.45).clip(0,1); yoz(nom,(V,N,np.zeros((len(V),2)),np.arange(len(V)).reshape(-1,3),np.zeros(len(V)),np.c_[w,w,w,w*0]))
for i in range(3):
    asos=lambda k:tosh(k,np.array([0,.26,0]),np.array([.5,[.46,.62,.36][i],[.40,.36,.46][i]]),13)
    q0=r.bit_generator.state; ber(f'tosh{i}_uzoq',[asos(1)]); r.bit_generator.state=q0 # o'sha tekisliklar, siyrak to'r
    ber(f'tosh{i}',[asos(2)]+[tosh(1,np.array([np.sin(a)*q,.05,np.cos(a)*q]),np.array([1.,.8,.9])*e_,9) for a,q,e_ in((r.uniform(0,6),r.uniform(.55,.72),r.uniform(.08,.17)) for _ in range(3))])
# ---- ko'cha buyumlari
def qop(s,x,z,b): s.dum(x,z,[(.30*b,0),(.36*b,.18*b),(.34*b,.5*b),(.2*b,.68*b),(.1*b,.72*b),(.17*b,.82*b),(.01,.8*b)],20,9,.8)
def savat(s,x,z,b,i): s.dum(x,z,[(.26*b,0),(.36*b,.34*b),(.38*b,.36*b),(.33*b,.33*b)],20,10,1.2); s.dum(x,z,[(.34*b,.32*b),(.2*b,.44*b),(.01,.48*b)],i,9,1.)
def oxur(s,x,z): s.quti(x,z,2.,.62,.55,-.2,i=0,tom=5,m=2.5); s.quti(x,z,1.7,.36,.02,.36,i=5,tom=20,m=2.)
def buyum(k):
    s=Q()
    if k==0: [kuza(s,x,z,b) for x,z,b in((-.9,.05,1.5),(-.35,.2,1.15),(-.62,.62,.85),(.95,.1,1.3))]; savat(s,.35,.25,1.,21); savat(s,1.45,.35,.85,20)
    if k==1: otin(s,-.6,0,0,2.4); s.quti(-.6,.02,1.9,.6,.45,1.05,0,23,5,1.6); [s.quti(1.1+.42*j,.1,.38,.95,.5,-.02,.12*j-.1,20,20,1.4) for j in range(2)]; s.quti(1.3,.1,.8,.42,.42,.48,.08,20,20,1.4)
    if k==2: s.quti(0,.15,2.7,1.05,.5,-.3,0,0,3,3.); s.quti(0,.15,2.4,.9,.05,.2,0,22,22,2.6); s.quti(-.85,-.12,.6,.28,.2,.25,.1,22,22,1.6); kuza(s,1.0,.2,.6); [s.quti(e*1.3,.6,.09,.09,2.5,-.2,i=5,tom=None) for e in(-1,1)]; s.p([[[-1.5,2.2,.85],[1.5,2.2,.85],[1.5,2.55,-.45],[-1.5,2.55,-.45]],[[1.5,2.18,.85],[-1.5,2.18,.85],[-1.5,2.53,-.45],[1.5,2.53,-.45]]],20,3.)
    if k==3: oxur(s,-.4,.05); qop(s,1.15,.0,1.); qop(s,1.75,.15,.9); s.dum(-1.9,.1,[(.3,-.1),(.34,.4),(.3,.75),(.26,.72)],5,10,2.)
    if k==4: # bozor oralig'i: ochiq qoplar, savatlar, uyulgan qovun
        qop(s,-.35,-.5,1.15); qop(s,.35,-.35,1.); savat(s,-.35,.35,1.05,21); savat(s,.38,.45,.95,20)
        for j in range(7): q=.17*(j%3); s.dum(-.25+q*1.7,1.05+.24*(j//3),[(.05,.01),(.12,.06),(.15,.15),(.12,.24),(.05,.29),(.01,.3)],21 if j%2 else 20,7,1.)
    if k==5:
        s.dum(0,0,[(1.7,-.5),(1.65,.08),(1.05,.1)],1,16,3.); s.dum(0,0,[(1.05,.05),(1.,.95),(1.12,1.),(1.12,1.12),(.8,1.12),(.78,.3)],1,16,2.); s.dum(0,0,[(.79,.45),(.01,.45)],5,10,2.)
        for e in(-1,1): s.quti(e*1.25,0,.16,.16,2.9,-.3,i=5,tom=None,m=2.)
        s.quti(0,0,2.8,.13,.13,2.1,i=5,tom=5,m=2.); s.quti(0,.02,.03,.03,1.,1.15,i=5,tom=None); s.dum(.0,.0,[(.13,.95),(.17,1.25),(.15,1.25)],5,8,1.)
        for z,q in((1,1),(-1,-1)): s.p([[[-1.7,2.35,z*1.05],[1.7,2.35,z*1.05],[1.7,2.95,0],[-1.7,2.95,0]][::q],[[-1.7,2.32,z*1.05],[1.7,2.32,z*1.05],[1.7,2.92,0],[-1.7,2.92,0]][::-q]],5,3.)
        kuza(s,1.35,1.,1.1); kuza(s,1.75,.6,.8); s.quti(-1.9,.5,1.5,.55,.45,-.1,.5,1,5,2.)
    return s
J=json.load(open('malumot/tosiq.json'))
for k in range(6): s=buyum(k); s.yoz(f'buyum{k}'); J[f'buyum{k}']=[[],[[0.,0.,1.6,0,0.,1.12]]][k==5] if k>3 else [[0.,.1,1.6,.5,0.,1.1]]
# ---- chiroq: devordan chiqqan yog'och ilgakdagi fonus. Rangi (1,0,0): shader tunda yoqadi (bino.gdshader)
s=Q(); s.quti(0,-.05,.12,.12,.9,2.1,i=5,tom=5,m=2.); s.quti(0,.3,.07,.8,.07,2.88,i=5,tom=5,m=2.); s.quti(0,.62,.02,.02,.2,2.7,i=5,tom=None,m=2.); s.dum(0,.62,[(.17,2.62),(.02,2.76)],5,6,2.); s.dum(0,.62,[(.02,2.24),(.12,2.26),(.12,2.29)],5,6,2.)
v,N,u,f=birlash(s.L); a=len(v); s.L=[]; s.dum(0,.62,[(.10,2.29),(.13,2.45),(.10,2.62)],20,6,1.); v2,N2,u2,f2=birlash(s.L)
c=np.r_[np.full((a,3),.8),np.tile([1.,0,0],(len(v2),1))]; yoz('chiroq',(np.r_[v,v2],np.r_[N,N2],np.r_[u,u2],np.r_[f,f2+a],np.zeros(len(c)),np.c_[c,np.zeros(len(c))])); J['chiroq']=[]
json.dump(J,open('malumot/tosiq.json','w'),separators=(',',':'))
