# Qo'ldagi va yondagi buyumlar: o'yin holatida (yer z=0), kaft markazida yasaladi. Qaytadi: {guruh: o'yin suyagi}
from kit import *
import harakat as HR
def nay(c,u,pr,mat,g,w,n=20,el=1.,e=(0,1,0)):
    u=nz(np.array(u,float)); e1=np.cross(u,e); e1=nz(e1 if np.linalg.norm(e1)>.1 else np.cross(u,[1,0,0])); e2=np.cross(u,e1); p,f=aylan(pr,n); qosh(mat,np.array(c)+p[:,:1]*e1+p[:,1:2]*e2*el+p[:,2:]*u,f,np.c_[np.tile(np.arange(n)/n,len(pr)),np.repeat(np.array(pr)[:,1],n)*4],None,np.zeros((len(p),len(SUY))),True,g)
def chiziq(X,R,mat,g,n=8):
    X=np.array(X,float); R=np.broadcast_to(R,len(X)); d=nz(np.gradient(X,axis=0)); a=nz(np.cross(d,[.13,.31,.94])); b=np.cross(d,a); m=len(X); c=np.linspace(0,2*np.pi,n,endpoint=False); p=np.concatenate([X+R[:,None]*(np.cos(t)*a+np.sin(t)*b) for t in c]); qosh(mat,p,[(j*m+i,j*m+i+1,((j+1)%n)*m+i+1,((j+1)%n)*m+i) for j in range(n) for i in range(m-1)],None,None,np.zeros((len(p),len(SUY))),True,g)
def qil(m,u,b): # qilich (harakat.py dagi)
    import types; cu={f'r-finger-{a}-{k}':np.array([a*.01,0,-k*.02]) for a in range(1,6) for k in range(1,5)}; cu['r-finger-1-4']=np.array([0,-.05,-.02]); HR.qilich(None,cu,None,(np.array(m,float),nz(np.array(u,float)),np.array(b,float)))
def qalqon(c,n,R=.265):
    n=nz(np.array(n,float)); up=nz(np.array([0,0,1.])-n*n[2]); W=lambda k:np.zeros((k,len(SUY)))
    pr=[(.0001,.060),(.10,.0575),(.35,.050),(.62,.034),(.86,.012),(.97,.000),(1.,.004),(1.005,-.004),(.97,-.006)]; p,f=aylan([(r*R,z) for r,z in silliq2(pr)],96); qosh('qalqon_m',orna(p,c,n,up),f,np.c_[p[:,0]/R*1.0+.5,p[:,1]/R*1.0+.5],None,W(len(p)),True,'qalqon')
    for r0,r1,m in((.88,1.01,'islimiy'),(.0,.24,'polat'),(.50,.56,'tilla')):
        t=np.linspace(r0,r1,8); z=np.interp(t,[a for a,_ in pr[:7]],[b for _,b in pr[:7]]); k=.006*np.sin(np.linspace(0,np.pi,8))+.003+(.022*np.sqrt(np.clip(1-(t/.245)**2,0,1)) if r0==0 else 0); p,f=aylan([(max(1e-4,a*R),b+c_) for a,b,c_ in zip(t,z,k)],72); qosh(m,orna(p,c,n,up),f,np.c_[np.tile(np.arange(72)/72*10,8),np.repeat(np.linspace(0,1,8),72)],None,W(len(p)),True,'qalqon_t')
    for i in range(8): a=i*np.pi/4+.39; p,f=aylan([(.0001,.014),(.010,.011),(.016,.004),(.0185,0)],14); z=.029; q=p+[np.sin(a)*R*.70,np.cos(a)*R*.70,z]; qosh('tilla',orna(q,c,n,up),f,None,None,W(len(p)),True,'qalqon_t')
def silliq2(pr): q,_=silliq_pr(pr,30); return [tuple(x) for x in q]
def kamon_(c,u,yon,L):
    u=nz(np.array(u,float)); e=np.array(yon,float); e=nz(e-u*(e@u)); s=np.linspace(-1,1,61); a=abs(s); d=.155*a**1.4*L/.6-.115*np.maximum(0,a-.68)**1.5*3.2*L/.6; X=np.array(c)+np.outer(s*L,u)+np.outer(d,e); R=.0125*(1-.35*a)*(1+.25*np.exp(-(a/.12)**2)); chiziq(X,R,'yogoch','kamon',10); chiziq([X[3],np.array(c)+e*(d[3]+.004)+0*u,X[-4]],.0016,'ip_k','kamon_ip',5); nay(c,u,[(.0001,-.055),(.017,-.052),(.018,0),(.017,.052),(.0001,.055)],'charm','kamon_d',None,14); 
    for i in(8,-9): halqa(.0135,X[i],X[i+1]-X[i],(1,0,0),'tilla','kamon_d',np.zeros((400,len(SUY))),.003,40,10,2.5)
def qozi(c): # qo'zichoq: cho'ponning qo'ynida, boshi o'ngga (x-)
    c=np.array(c,float); rg=np.random.default_rng(2)
    def b(o,r,mat,g,bur=0.,n=40,m=26,sh=.0):
        t=np.linspace(.02,np.pi-.02,m); a=np.linspace(0,2*np.pi,n,endpoint=False); T,A_=np.meshgrid(t,a,indexing='ij'); q=np.stack([np.cos(T),np.sin(T)*np.sin(A_),np.sin(T)*np.cos(A_)],-1).reshape(-1,3); k=1+sh*(np.sin(q[:,0]*23+q[:,2]*19)*np.sin(q[:,1]*25)+.6*np.sin(q[:,0]*47-q[:,1]*41)); q=q*k[:,None]*r; cs,sn=np.cos(bur),np.sin(bur); q=np.c_[q[:,0]*cs-q[:,2]*sn,q[:,1],q[:,0]*sn+q[:,2]*cs]; f=[x[::-1] for x in tor(m,n)]; qosh(mat,np.array(o)+q,f,None,None,np.zeros((len(q),len(SUY))),True,g)
    b(c,[.165,.095,.098],'jun','qozi',.15,70,44,.05); b(c+[-.155,-.035,.100],[.058,.050,.075],'jun','qozi',-.3,40,30,.05); b(c+[-.205,-.062,.150],[.062,.036,.042],'qozi_y','qozi_b',.5); b(c+[-.235,-.075,.128],[.030,.022,.021],'qozi_y','qozi_b',.6)
    for t in(1,-1): b(c+[-.168,-.060+t*.045,.160],[.014,.032,.010],'qozi_y','qozi_b',.4,16,12); b(c+[-.222,-.070+t*.027,.168],[.007,.006,.007],'koz_q','qozi_b',0,12,8)
    for x,y_ in((-.10,-.05),(-.055,.03),(.09,-.05),(.125,.03)): chiziq([c+[x,y_,-.06],c+[x+.01,y_-.02,-.14],c+[x-.005,y_-.035,-.215],c+[x-.01,y_-.05,-.245]],[.024,.017,.012,.014],'jun','qozi_o',10)
def buyum(N,KR,KL,uR,uL,J,s):
    """KR, KL: kaft markazlari"""
    U=np.array([0,0,1.]); B_={}
    mt(ip_k=g('ip_k',(.55,.48,.36)),ip_q=g('ip_q',(.30,.030,.020)),qalqon_m=g('qalqon_m',(.10,.035,.020),'girih.png',(.56,.38,.14),(1.,1.),metal=.6,ruh=.5,tuk=0),qozi_y=g('qozi_y',(.50,.40,.30),eski=.1),koz_q=charm('koz_q',(.008,.006,.005,1),.2),kitob=charm('kitob',(.10,.022,.016,1),.5),varaq=g('varaq',(.60,.52,.38),paxta=0),gilam=g('gilam',(.22,.022,.018),'girih.png',(.48,.34,.17),(3,2),metal=0),dom=yogoch('dom',(.16,.060,.022),(.30,.14,.055)))
    if N in('qilich','bahodir'): qil(KR,uR,np.cross(uR,[1,0,0]) if N=='bahodir' else [0,0,1]); B_.update(tig='qurolR',dasta='qurolR',dasta_t='qurolR')
    if N=='qilich': e,w=J['tirsakL'],J['bilakL']; n=nz(np.array([.72,-.69,.10])); qalqon(e*.25+w*.75+n*.085,n); B_.update(qalqon='bilakL',qalqon_t='bilakL')
    if N=='nayza':
        b=KR-U*KR[2]; nay(b,U,[(.0001,.0),(.010,.03),(.0145,.05),(.0150,1.0),(.0135,1.66),(.0001,1.665)],'yogoch','nayza',None,16); nay(b,U,[(.015,1.60),(.0185,1.605),(.0175,1.66),(.0125,1.70),(.010,1.715),(.020,1.745),(.031,1.79),(.026,1.86),(.012,1.97),(.0005,2.025)],'polat','nayza_u',None,20,.42); nay(b,U,[(.0125,.0),(.0165,.01),(.0165,.07),(.0148,.075)],'polat2','nayza_u',None,16)
        for i in range(14): a=i*.45; X=[b+U*1.60+[.016*np.cos(a),.016*np.sin(a),0],b+U*1.545+[.036*np.cos(a),.036*np.sin(a),0],b+U*(1.46+.01*np.sin(i*2))+[.030*np.cos(a),.030*np.sin(a),0]]; chiziq(X,[.006,.007,.003],'ip_q','nayza_p',5)
        B_.update(nayza='qurolR',nayza_u='qurolR',nayza_p='qurolR')
    if N in('kamon','chavandoz'): kamon_(KL,uL,(.25,1,0),.60 if N=='kamon' else .49); B_.update(kamon='qurolL',kamon_ip='qurolL',kamon_d='qurolL')
    if N in('dehqon','chopon'):
        b=KR-U*KR[2]; L=1.47 if N=='dehqon' else 1.53; h=np.linspace(0,L,26); X=b+np.c_[.006*np.sin(h*5),.006*np.cos(h*7),h]-[.006*np.sin(KR[2]*5),.006*np.cos(KR[2]*7),0]
        if N=='chopon': t=np.linspace(0,1.25*np.pi,12); X=np.r_[X[:-1],X[-1]+np.c_[.045*(1-np.cos(t)),0*t,.045*np.sin(t)]]
        chiziq(X,.0145,'yogoch','tayoq',10); B_['tayoq']='qurolR'
    if N=='chopon': qozi(J['qoyin']); B_.update(qozi='tana',qozi_b='tana',qozi_o='tana')
    if N=='temirchi':
        u=nz(np.array(uR)); nay(KR-u*.09,u,[(.0001,0),(.0135,.004),(.0125,.12),(.0115,.30),(.0001,.31)],'yogoch_o','bolga',None,14); c=KR+u*.205; e=nz(np.cross(u,[1,0,.3])); nay(c-e*.065,e,[(.0001,0),(.026,.003),(.029,.02),(.025,.045),(.027,.085),(.030,.115),(.027,.13),(.0001,.132)],'temir','bolga_t',None,8); B_.update(bolga='qurolR',bolga_t='qurolR')
        u=nz(np.array(uL)); e=nz(np.cross(u,[1,0,0]))
        for t in(1,-1): chiziq([KL-u*.16+e*t*.020,KL+e*t*.014,KL+u*.14+e*t*.004,KL+u*.19-e*t*.012,KL+u*.25-e*t*.024,KL+u*.31-e*t*.004],[.006,.0065,.007,.008,.007,.005],'temir','ombur',8)
        B_['ombur']='qurolL'
    if N=='olim':
        c=KR+np.array([.02,-.035,.075]); n=nz(np.array([.45,-.85,.25])); up=nz(np.array([0,.15,1.])-n*(n@[0,.15,1])); q=lambda w_,h_,t_:np.array([[x*w_/2,y_*h_/2,z*t_/2] for z in(-1,1) for x,y_ in((-1,-1),(1,-1),(1,1),(-1,1))]); F=[(3,2,1,0),(4,5,6,7),(0,1,5,4),(1,2,6,5),(2,3,7,6),(3,0,4,7)]
        for w_,h_,t_,d,mat_ in((.150,.215,.036,(.003,0,0),'varaq'),(.160,.225,.005,(0,0,.020),'kitob'),(.160,.225,.005,(0,0,-.020),'kitob'),(.006,.225,.042,(-.079,0,0),'kitob')): p=orna(q(w_,h_,t_)+d,c,n,up); qosh(mat_,p,F,np.array([[0,0],[1,0],[1,1],[0,1]]*2)*1.,None,np.zeros((8,len(SUY))),False,'kitob')
        for dz in(.0232,-.0232): p,f=aylan([(.0001,.0015),(.030,.0012),(.034,.002),(.036,0)],24); qosh('tilla',orna(p*[1,1.5,1 if dz>0 else -1]+[0,0,dz],c,n,up),f,None,None,np.zeros((len(p),len(SUY))),True,'kitob_t')
        B_.update(kitob='qolR',kitob_t='qolR')
    if N=='nogora':
        c=np.array([J['cx'],-.325,.865]); u=nz(np.array([-.10,-.42,1.])); nay(c-u*.15,u,[(.0001,0),(.120,.002),(.150,.03),(.160,.13),(.157,.25),(.150,.283)],'dom','nogora',None,44)
        for z in(.03,.262): halqa(.158,c+u*(z-.15),u,(1,0,0),'charm','nogora_t',np.zeros((600,len(SUY))),.0085,60,10,1.5)
        nay(c+u*.13,u,[(.153,-.02),(.155,.004),(.150,.010),(.0001,.012)],'teri_m','nogora_u',None,44); k=24; e1=nz(np.cross(u,[1,0,0])); e2=np.cross(u,e1)
        chiziq([c+u*(.105 if i%2 else -.115)+(.166 if i%2 else .160)*(np.cos(i/k*6.2832)*e1+np.sin(i/k*6.2832)*e2) for i in range(k+1)],.0035,'ip_k','nogora_i',5)
        for K_,t in((KR,-1),(KL,1)): q=c+u*.150+np.array([t*.055,.0,0]); d=nz(q-K_); nay(K_-d*.07,d,[(.0001,0),(.0085,.004),(.0075,.20),(.0065,np.linalg.norm(q-K_)+.05),(.0125,np.linalg.norm(q-K_)+.065),(.0001,np.linalg.norm(q-K_)+.085)],'yogoch_o','tayoqcha'+'LR'[t<0],None,10)
        B_.update(nogora='tana',nogora_t='tana',nogora_u='tana',nogora_i='tana',tayoqchaL='qolL',tayoqchaR='qolR')
    if N=='ona':
        c=KR+np.array([-.045,-.045,.135]); nay(c-U*.17,U,[(.0001,0),(.050,.002),(.060,.012),(.095,.07),(.112,.13),(.100,.20),(.060,.245),(.036,.265),(.032,.30),(.045,.325),(.047,.332),(.040,.332),(.027,.30),(.0001,.28)],'sopol','koza',None,40)
        for z in(.10,.19): halqa(.106 if z<.15 else .103,c+U*(z-.17),U,(1,0,0),'hoshiya','koza_t',np.zeros((600,len(SUY))),.003,60,10,2.)
        chiziq([c+[-.036,0,.140],c+[-.085,0,.150],c+[-.118,0,.110],c+[-.098,0,.035]],[.009,.010,.010,.011],'sopol','koza_t',10); B_.update(koza='tana',koza_t='tana')
    if N=='savdogar':
        c=KR+np.array([-.075,.02,-.03]); m,n=110,30; t=np.linspace(0,1,m); a=t*2*np.pi*4.2; r=.030+.055*t; h=np.linspace(-.29,.29,n); A_,H_=np.meshgrid(a,h,indexing='ij'); Rr=np.repeat(r[:,None],n,1)*(1+.02*np.sin(H_*30)); q=np.stack([Rr*np.cos(A_),Rr*np.sin(A_),H_],-1).reshape(-1,3); f=tor(m,n,False); uv=np.c_[np.repeat(t,n)*3,np.tile(h,m)*2.]; qosh('gilam',np.r_[q,q*[.955,.955,1]]+c,f+[tuple(i+len(q) for i in x[::-1]) for x in f],np.tile(uv,(2,1)),None,np.zeros((2*len(q),len(SUY))),True,'gilam'); [halqa(.088,c+U*z,U,(1,0,0),'ip_k','gilam_i',np.zeros((600,len(SUY))),.005,60,10,1.) for z in(-.16,.16)]; B_.update(gilam='tana',gilam_i='tana')
    if N=='bobo':
        k=33; t=np.linspace(0,2*np.pi,k,endpoint=False); X=KR+np.c_[.028*np.sin(t)*(1+.3*np.cos(t)),-.030+.012*np.cos(t),-.075+.085*np.cos(t)]
        for x in X: nay(x,U,[(.0001,-.0062),(.0045,-.0045),(.0062,0),(.0045,.0045),(.0001,.0062)],'yogoch','tasbeh',None,8)
        B_['tasbeh']='qolR'
    return B_
