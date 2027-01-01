# Har personajning kiyimi (odam_tur.py dagi nomlar)
from kiyim import *
OQ=(.62,.57,.47); QIZ=(.24,.022,.014); NIL=(.022,.045,.13); ZAR=(.42,.24,.055); JIG=(.085,.042,.020); YASH=(.035,.085,.045); QORA=(.016,.014,.013); KUL=(.20,.19,.175); BEJ=(.36,.27,.17); SAF=(.20,.19,.18)
def xalqa_(): # zanjir: teshiklari shaffof emas, qora
    m=M('xalqa'); k=m.n('TexCoord'); t=m.n('TexImage',{0:k.outputs['UV']},image=rasm(S+'naqsh/zanjir.png',False)); a=m.n('TexNoise',{'Vector':k.outputs['Object'],'Scale':40.,'Detail':4.}); q=m.ramp(t.outputs[0],(.08,(0,0,0)),(.35,(1,1,1))); m.q(Base_Color=m.mix(q,(.012,.011,.010,1),m.mix(a.outputs[0],(.28,.28,.29,1),(.48,.46,.44,1))),Metallic=m.math('MULTIPLY',q.outputs[0],1.),Roughness=.38,Normal=m.bump(t.outputs[0],.9,.0012)); return m.m
def umumiy_mat():
    matlar(); t=dict(polat=metall('polat',(.47,.48,.50,1),.30,.8),polat2=metall('polat2',(.30,.30,.31,1),.36,.8),tilla=metall('tilla',(.72,.45,.16,1),.30,.8,.8),temir=metall('temir',(.16,.155,.15,1),.5,.8,1.),islimiy=metall('islimiy',(.15,.15,.16,1),.32,.6,.4,'islimiy.png'),girih=metall('girih',(.13,.13,.14,1),.32,.6,.4,'girih.png'),
     plastina=metall('plastina',(.40,.40,.41,1),.33,.8),plastina_ip=MAT['ip'],plastina_t=MAT['tilla'],charm=charm('charm',(.10,.042,.018,1)),charm_q=charm('charm_q',(.022,.014,.010,1)),etik=charm('etik',(.075,.032,.015,1),.55),shim=gazlama('shim',(.055,.042,.034)),koylak_oq=gazlama('koylak_oq',OQ,eski=.3),yoqut=metall('yoqut',(.30,.006,.012,1),.15,.3,.1),
     moyna=moyna('moyna',(.018,.009,.005),(.16,.085,.040)),moyna_q=moyna('moyna_q',(.020,.012,.008),(.120,.078,.050)),jun=moyna('jun',(.16,.13,.095),(.55,.49,.39)),pat=gazlama('pat',(.72,.68,.60),eski=.1),yogoch=yogoch('yogoch',(.060,.028,.012),(.17,.085,.036)),yogoch_o=yogoch('yogoch_o',(.16,.10,.05),(.33,.22,.12)),soch_q=soch_shell('soch_q',(.006,.004,.003),(.040,.022,.013)),sopol=gazlama('sopol',(.30,.12,.06),ruh=.7,tuk=0,eski=.5),teri_m=gazlama('teri_m',(.50,.40,.27),ruh=.6,tuk=0,eski=.5),poxol=gazlama('poxol',(.46,.33,.14),paxta=60,ruh=.8,tuk=0),salla=gazlama('salla',(.62,.58,.50),eski=.22),xalqa=xalqa_())
    MAT.update(t); MAT['zanjir']=MAT['xalqa']
def mt(**k):
    for a,b in k.items(): MAT[a]=b
g=gazlama
JANG=('koylak','etak','etak_h')
def qin_(x=.225,mat='charm_q',dasta=True,uz=.72): # chap yondagi qin
    w=bir_w(1,Hips=.75,LeftUpLeg=.25); c=np.array([x,-.05,.060]); u=nz(np.array([.22,.55,-.80])); b=nz(np.array([0,-.8,-.5])); b=nz(b-(b@u)*u); n=40; s=np.linspace(0,1,n); yo=c+(s*uz)[:,None]*u-(.12*uz*s**2)[:,None]*b; d=nz(np.gradient(yo,axis=0)); q=nz(np.cross(d,np.cross(b,d))); yy=np.cross(d,q); W=np.full(n,.021)*np.sqrt(np.clip((1.01-s)/.05,.1,1)); pr=[(np.cos(a),np.sin(a)*.5) for a in np.linspace(0,2*np.pi,10,endpoint=False)]; p=np.concatenate([yo+q*(a*W)[:,None]+yy*(e*W)[:,None] for a,e in pr]); k=len(pr); qosh(mat,p,[(j*n+i,j*n+i+1,((j+1)%k)*n+i+1,((j+1)%k)*n+i) for j in range(k) for i in range(n-1)],None,None,w.repeat(len(p),0),True,'qin')
    for t,R in((.02,.024),(.28,.0235),(.95,.016)): i=int(t*(n-1)); halqa(R,yo[i],d[i],q[i],'tilla','qin_t',w.repeat(400,0),.0045,40,10,2.2)
    if dasta:
        for z0,L,R,m in((-.015,.115,.0125,'charm'),):
            e1=nz(np.cross(u,b)); p,f=aylan([(.0001,0),(R,.002),(R*1.1,L*.5),(R,L*.9),(.017,L),(.015,L+.018),(.0001,L+.022)],18); qosh(m,c-u*(p[:,2:]-.0)+p[:,:1]*e1+p[:,1:2]*b,[t[::-1] for t in f],None,None,w.repeat(len(p),0),True,'qin_d')
        p,f=aylan([(.0001,-.006),(.040,-.005),(.044,0),(.040,.005),(.0001,.006)],20); qosh('tilla',c-u*(.004)+p[:,:1]*.35*e1+p[:,1:2]*b+p[:,2:]*u,f,None,None,w.repeat(len(p),0),True,'qin_d')
def xanjar(a=-.05,mat='charm_q'): # belbog'dagi xanjar
    o=B['G'](np.array([.165]),np.array([a]),.045)[0]; u=nz(np.array([.35,-.25,-.9])); b=nz(np.cross(u,[0,-1,0])); c=np.cross(u,b); w=bir_w(1,Hips=.6,LowerBack=.4)
    for pr,m,e in(([(.0001,.0),(.016,.002),(.0155,.10),(.009,.20),(.0001,.212)],mat,.55),([(.0001,-.10),(.014,-.096),(.012,-.085),(.0085,-.05),(.013,-.012),(.019,-.004),(.0001,0)],'tilla',.6),([(.017,.03),(.0185,.034),(.0185,.046),(.017,.05)],'tilla',.6)): p,f=aylan(pr,18); qosh(m,o+p[:,:1]*b+p[:,1:2]*c*e+p[:,2:]*u,f,None,None,w.repeat(len(p),0),True,'xanjar')
def kamarchalar(n=14): # charm kamardagi to'g'alar zirh() dan keladi
    pass
def fartuk(mat):
    ns,na=60,60; s,a=np.meshgrid(np.linspace(0,1,ns),np.linspace(-1,1,na),indexing='ij'); s,a=s.ravel(),a.ravel(); z=.42-s*.90; w_=np.where(z>.14,.085+.09*ss(.34,.16,z),.20); aa=a*w_; G=B['G'](np.clip(z,.13,.53),aa,.028+.010*ss(.20,.10,z)+.004*np.cos(a*3)); k=ss(.14,-.50,z); q=G.copy(); an=aa*2*np.pi; q[:,0]=G[:,0]*(1-k)+np.sin(an)*.342*k; q[:,1]=G[:,1]*(1-k)-(np.cos(an)*.322+.010*np.cos(a*9+s*3))*k; q[:,2]=z; W=np.array([B_etv(np.clip((.115-c[2])/.475,0,1),0,c) for c in q]); t=z>.13; W[t]=tw(q[t]); f=tor(ns,na,False); qosh(mat,np.r_[q,q+nz(np.c_[-np.sin(an),np.cos(an),0*an])*.006],f+[tuple(i+len(q) for i in t[::-1]) for t in f],np.tile(np.c_[a,s*3],(2,1)),None,np.r_[W,W],True,'fartuk')
    for t in(1,-1): tasma('charm',"fartuk_t",[.40,.47,.53],[.085*t,.095*t,.13*t],.016,.022)
def sumka(x=-1,mat='charm',z=.02): # yon xaltacha
    o=np.array([x*.215,-.06,z]); p,f=aylan([(.0001,-.075),(.040,-.070),(.052,-.045),(.048,-.01),(.030,.02),(.022,.032),(.026,.042),(.0001,.040)],28,7,.10); qosh(mat,o+p*[.75,.95,1],[t for t in f],np.c_[p[:,0]*8,p[:,2]*8],None,bir_w(len(p),Hips=.7,**{('Left' if x>0 else 'Right')+'UpLeg':.3}),True,'sumka')
def oqdon(x=-1): # o'qdon va o'qlar
    w=bir_w(1,Hips=.8,**{('Left' if x>0 else 'Right')+'UpLeg':.2}); u=nz(np.array([x*.10,.45,.85])); c=np.array([x*.215,.02,-.17]); e1=nz(np.cross(u,[0,1,0])); e2=np.cross(u,e1); p,f=aylan([(.0001,0),(.045,.005),(.052,.10),(.056,.30),(.060,.345),(.052,.345),(.045,.25)],24); qosh('charm',c+p[:,:1]*.62*e2+p[:,1:2]*e1+p[:,2:]*u,f,np.c_[p[:,0]*6,p[:,2]*6],None,w.repeat(len(p),0),True,'oqdon'); 
    for z,R in((.02,.050),(.34,.061)): q,f=aylan([(R*.98,z-.010),(R*1.05,z-.006),(R*1.05,z+.006),(R*.98,z+.010)],24); qosh('tilla',c+q[:,:1]*.62*e2+q[:,1:2]*e1+q[:,2:]*u,f,None,None,w.repeat(len(q),0),True,'oqdon_t')
    for j in range(9):
        o=c+e1*rn.uniform(-.032,.032)+e2*rn.uniform(-.018,.018); L=.40+rn.uniform(0,.05); q,f=aylan([(.003,.25),(.003,L),(.0001,L+.002)],6); qosh('yogoch_o',o+q[:,:1]*e1+q[:,1:2]*e2+q[:,2:]*u,f,None,None,w.repeat(len(q),0),True,'oqlar')
        for t in(0,2.1,4.2): d=np.cos(t)*e1+np.sin(t)*e2; q=np.array([o+u*(L-.085)+d*.002,o+u*(L-.07)+d*.017,o+u*(L-.015)+d*.017,o+u*(L-.005)+d*.002]); qosh('pat',np.r_[q,q],[(0,1,2,3),(7,6,5,4)],None,.7,w.repeat(8,0),False,'oqlar')
def xalta_belbog(): pass
def naqshli_yoqa(mat,w=.10): # ko'krakdagi kiyim yopilishi: bo'yindan chap yonga qiya
    tasma(mat,'qiya',[.535,.45,.33,.20,.10],[.055,.03,.0,-.045,-.075],.030,.012,.004)
def tugma(n=6,z0=.50,z1=.20,a=.0,mat='tilla'):
    for z in np.linspace(z0,z1,n): o=B['G'](np.array([z]),np.array([a]),.020)[0]; p,f=aylan([(.0001,.0085),(.006,.006),(.0085,0),(.006,-.003)],12); q=orna(p,o,np.array([0,-1,.1]),np.array([0,0,1.])); qosh(mat,q,f,None,None,tw(q),True,'tugma')
def nishon(mat,z=.34,R=.085): # amaldorning ko'kragidagi doira
    k=40; r=np.linspace(0,1,10); a=np.linspace(0,2*np.pi,k,endpoint=False); rr,aa=np.meshgrid(r,a,indexing='ij'); x=rr*np.sin(aa)*R; zz=z+rr*np.cos(aa)*R; A_=np.arcsin(np.clip(x/.17,-1,1))/2/np.pi; p=B['G'](zz.ravel(),A_.ravel(),.021-.004*rr.ravel()**6); qosh(mat,p,tor(10,k),np.c_[x.ravel()/R*.5+.5,(zz.ravel()-z)/R*.5+.5],None,tw(p),True,'nishon')
def futou(): # Min amaldori qalpog'i
    bosh_jism('qora_i','futou',[(.110,.0),(.113,.02),(.110,.062),(.096,.072),(.0001,.074)],96,uvk=(4,2)); bosh_jism('qora_i','futou',[(.088,.055),(.090,.07),(.086,.128),(.070,.140),(.0001,.144)],96,uvk=(4,2),surish=(0,.030,0))
    for t in(1,-1): m=20; s=np.linspace(0,1,m); h=.012+.018*ss(.2,.8,s)*np.sqrt(np.clip((1.02-s)/.15,0,1)); q=np.concatenate([np.stack([t*(.085+.175*s),np.full(m,HB[1]+.118),HB[2]+.040+b*h-.012*s],-1) for b in(-1,-.3,.3,1)]); f=tor(4,m,False); qosh('qora_i',np.r_[q,q+[0,.006,0]],f+[tuple(i+len(q) for i in x[::-1]) for x in f],None,None,bosh_w(2*len(q)),True,'futou_q')
def shlyapa(): # poxol shlyapa
    bosh_jism('poxol','shlyapa',[(.275,-.012),(.276,-.006),(.235,.012),(.170,.030),(.118,.040),(.110,.052),(.106,.095),(.094,.125),(.060,.140),(.0001,.143)],140,uvk=(1,1.2),o=(.106,.118)); bosh_jism('poxol','shlyapa',[(.102,.02),(.118,.032),(.170,.022),(.235,.004),(.275,-.012)],140,uvk=(1,1),o=(.106,.118)); bosh_jism('charm','shlyapa_t',[(.1115,.046),(.114,.048),(.1115,.072),(.108,.074)],80,o=(.106,.118))
def doppi(mat,ho): bosh_jism(mat,'doppi',[(.104,.020),(.1055,.030),(.103,.075),(.096,.092),(.070,.103),(.035,.108),(.0001,.110)],96,4,.03,uvk=(6,2.4),o=(.088,.109),surish=(0,.004,.008)); bosh_jism(ho,'doppi_h',[(.1055,.018),(.1075,.021),(.107,.044),(.1045,.047)],96,uvk=(5,1),o=(.088,.109),surish=(0,.004,.008))
def rumolcha(mat): # temirchining peshonabog'i
    bosh_jism(mat,'rumolcha',[(.1055,.006),(.109,.012),(.1095,.03),(.107,.055),(.101,.085),(.082,.113),(.048,.128),(.0001,.132)],120,9,.03,uvk=(5,3),shov=.0022,surish=(0,.004,0))
def kiyintir(N):
    """N ning kiyimlari Z.Q ga yig'iladi"""
    umumiy_mat(); P0=B3(VR)
    if N=='qilich':
        mt(zarbof=g('zarbof',SAF,'zarbof.png',(.45,.30,.11),(1,1),metal=.08,paxta=3,jamoa=1),hoshiya=g('hoshiya',(.13,.10,.08),'islimiy.png',(.50,.33,.12),(1,1)),plash=g('plash',(.10,.095,.09),eski=.3,jamoa=1))
        asosiy(P0,JANG+('shim','etik','belbog','belbog_t','lam_gavda','lam_yelkaL','lam_yelkaR','oyna','oyna_t','oyna_g','bilak','bilak_h','boldir','boldir_h','aventail','yelka')); ton('zarbof','koylak2',.008,2.,.012,past=.3); Q.pop(('zarbof','koylak'),0); dubulga(0,False); jigha(kg(np.array([[0,-.119,.030]]))[0],.16); plash_('plash',None,.92,-1.05); moyna_yoqa('moyna_q'); qin_(.24)
    elif N=='bahodir':
        mt(zarbof=g('zarbof',SAF,'zarbof.png',(.50,.33,.12),(1,1),metal=.08,jamoa=1),hoshiya=g('hoshiya',(.10,.02,.015),'islimiy.png',(.55,.36,.13)),plash=g('plash',(.07,.065,.06),eski=.3,jamoa=1))
        asosiy(P0,JANG+('shim','etik','belbog','belbog_t','lam_gavda','lam_etak','lam_yelkaL','lam_yelkaR','oyna','oyna_t','oyna_g','bilak','bilak_h','boldir','boldir_h','aventail','yelka')); ton('zarbof','koylak2',.008,2.,.012,past=.3); Q.pop(('zarbof','koylak'),0); dubulga(1); plash_('plash','hoshiya',1.05,-1.2); moyna_yoqa('moyna_q'); qin_(.25)
    elif N=='nayza':
        mt(zarbof=g('zarbof',SAF,None,paxta=3.5,jamoa=1),hoshiya=g('hoshiya',(.12,.06,.03)),plastina=charm('plastina',(.115,.040,.018,1),.38),ip=MAT['koylak_oq'],plastina_t=MAT['polat2'])
        MAT['plastina_ip']=g('plastina_ip',(.30,.22,.13)); asosiy(P0,JANG+('shim','etik','belbog','belbog_t','lam_gavda','bilak','boldir','aventail')); Q.pop(('zarbof','koylak'),0); ton('zarbof','koylak2',.006,2.,.014,past=.3); ton('zanjir','zanjir_k',.011,.75,.034,past=.30); dubulga(0)
    elif N=='kamon':
        mt(ton=g('ton',SAF,None,paxta=3.2,jamoa=1),hoshiya=g('hoshiya',(.11,.05,.025),'islimiy.png',(.42,.28,.11)),kamar_m=g('kamar_m',(.16,.05,.03)))
        asosiy(P0,('shim','etik','bilak')); MAT['polat']=MAT['charm']; ton('ton','ton',.016,2.,.030,past=.06); etak('ton','etak',.14,-.40,.275,.245,.012,10,.07,(.010,.05),'hoshiya'); yoqa('hoshiya','yoqa',.020,.012); naqshli_yoqa('hoshiya'); belbog('kamar_m','sash',osma=.2); oqdon(-1); telpak('moyna','charm',cho=.175); qin_(.235)
    elif N=='chavandoz':
        mt(ton=g('ton',SAF,'zarbof.png',(.34,.25,.12),(.8,.8),paxta=0,jamoa=1),hoshiya=g('hoshiya',(.14,.10,.07)),tepa=g('tepa',(.20,.19,.18),paxta=3,jamoa=1))
        asosiy(P0,('shim','etik','belbog','belbog_t','bilak','bilak_h')); ton('ton','ton',.012,2.,.02,past=.06); etak('ton','etak',.13,-.34,.285,.255,.008,9,.07,(.012,.06),'hoshiya'); ton('zanjir','zanjir_k',.022,.70,.022,past=.10); etak('zanjir','zanjir_e',.13,-.10,.235,.205,.020,8,.03,(.02,.06),uvk=(2.2,2.5)); yoqa('moyna_q','yoqa',.024,.020); telpak('moyna_q','tepa',uchli=True,r=.114,qalin=.026); oqdon(-1); qin_(.24)
    elif N=='amir':
        mt(ton=g('ton',(.030,.085,.055),'zarbof.png',(.60,.40,.15),(1,1),metal=.5),hoshiya=g('hoshiya',(.16,.022,.014),'islimiy.png',(.62,.42,.16),metal=.5),plash=g('plash',(.055,.016,.012),eski=.3),ich=g('ich',(.30,.24,.15)))
        asosiy(P0,('shim','etik','belbog','belbog_t','aventail','yelka','bilak','bilak_h')); ton('ton','ton',.014,2.,.022,past=.06); etak('ton','etak',.135,-.62,.30,.27,.010,11,.08,(.012,.035),'hoshiya'); yoqa('hoshiya','yoqa',.028,.013); tasma('hoshiya','qiya',[.535,.40,.25,.12],[0,0,0,0],.050,.013); tugma(5,.47,.19); dubulga(2); plash_('plash','hoshiya',1.08,-1.27); moyna_yoqa('moyna'); xanjar(-.06); qin_(.245)
    elif N=='vazir':
        mt(ton=g('ton',(.045,.018,.014),'zarbof.png',(.34,.21,.08),(1,1),metal=.3),ust=g('ust',(.020,.030,.060),'zarbof.png',(.42,.29,.11),(.8,.8),metal=.4),hoshiya=g('hoshiya',(.10,.05,.025),'islimiy.png',(.52,.35,.13)),kamar_m=g('kamar_m',(.24,.055,.030),paxta=4))
        asosiy(P0,('shim','etik')); ton('ton','ton',.010,1.95,.01,past=.06); etak('ton','etak',.14,-.64,.262,.238,.004,10,.06,(.008,.02)); yoqa('ton','yoqa',.026,.010); belbog('kamar_m','sash',qo=.005); xanjar(-.05); ton('ust','ust',.044,1.55,.03,ochiq=.060,past=.06,hosh='hoshiya',bilak_keng=.045,silliq=20); etak('ust','ust_e',.135,-.68,.325,.295,.034,11,.07,(.065,.085),'hoshiya')
        for t in(1,-1): tasma('hoshiya','lat',[.56,.45,.30,.13],[.095*t,.062*t,.060*t,.065*t],.044,.040)
        salla('salla',None,r=.120,bal=.100,qalin=.036,orama=11,seed=2)
    elif N=='olim':
        mt(ton=g('ton',(.11,.055,.028),yol=[(.5,(.10,.050,.026)),(.5,(.16,.085,.045))],kat=(6,1)),ust=g('ust',(.52,.46,.36),eski=.2),hoshiya=g('hoshiya',(.30,.24,.16),'islimiy.png',(.16,.10,.05),metal=0),kamar_m=g('kamar_m',(.20,.13,.07)))
        asosiy(P0,('shim','etik')); ton('ton','ton',.010,1.95,.01,past=.06); etak('ton','etak',.14,-.70,.262,.238,.004,10,.06,(.008,.015)); yoqa('ton','yoqa',.022,.010); belbog('kamar_m','sash',qo=.005); ton('ust','ust',.044,1.75,.03,ochiq=.062,past=.06,hosh='hoshiya',bilak_keng=.06,silliq=20); etak('ust','ust_e',.135,-.74,.325,.295,.034,12,.08,(.068,.085),'hoshiya')
        for t in(1,-1): tasma('hoshiya','lat',[.56,.45,.30,.13],[.095*t,.064*t,.062*t,.068*t],.036,.040)
        salla('salla','salla',r=.122,bal=.105,qalin=.036,orama=12,dum=True,seed=3)
    elif N=='nogora':
        mt(ton=g('ton',(.15,.045,.022),'zarbof.png',(.46,.31,.12),(1,1),metal=.3),hoshiya=g('hoshiya',(.05,.035,.06),'islimiy.png',(.48,.32,.12)),kamar_m=g('kamar_m',(.28,.18,.06)))
        asosiy(P0,('shim','etik')); ton('ton','ton',.014,2.,.02,past=.06,hosh='hoshiya'); etak('ton','etak',.14,-.36,.275,.25,.010,10,.09,(.010,.04),'hoshiya'); yoqa('hoshiya','yoqa',.020,.011); naqshli_yoqa('hoshiya'); belbog('kamar_m','sash'); salla('salla','hoshiya',r=.115,bal=.080,qalin=.028,orama=8,seed=4); tasma('charm','tasma_d',[.54,.45,.33,.20,.12],[-.12,-.09,-.03,.07,.15],.030,.020)
    elif N=='usmonli':
        mt(ton=g('ton',(.22,.018,.014),'zarbof.png',(.60,.40,.15),(1,1),metal=.5),ust=g('ust',(.028,.055,.042),'zarbof.png',(.50,.34,.13),(.8,.8),metal=.4),hoshiya=g('hoshiya',(.16,.10,.04),'islimiy.png',(.62,.42,.16)),kulox=g('kulox',(.24,.02,.015)))
        asosiy(P0,('shim','etik','belbog','belbog_t')); ton('ton','ton',.010,2.,.01,past=.06); etak('ton','etak',.14,-.62,.268,.245,.006,10,.07,(.008,.03),'hoshiya'); yoqa('ton','yoqa',.030,.010); tugma(7,.50,.19); ton('ust','ust',.044,.95,.03,ochiq=.066,past=.06,silliq=20); etak('ust','ust_e',.135,-.58,.325,.295,.034,11,.07,(.072,.10),'hoshiya')
        for t in(1,-1): tasma('moyna_q','lat',[.56,.45,.30,.13],[.10*t,.068*t,.066*t,.070*t],.060,.040,.010)
        moyna_yoqa('moyna_q',.12,.028,1.2); salla('salla','kulox',r=.126,bal=.105,qalin=.044,orama=11,gumbaz=.185,jiga=True,seed=5); xanjar(-.055)
    elif N=='xitoy':
        mt(ton=g('ton',(.27,.020,.014),'zarbof.png',(.38,.05,.025),(1.,1.),metal=0,eski=.15),hoshiya=g('hoshiya',(.030,.035,.075),eski=.15),nishon_m=g('nishon_m',(.045,.055,.10),'girih.png',(.62,.42,.14),(1,1),metal=.4),qora_i=g('qora_i',(.010,.010,.012),ruh=.5,tuk=.6,eski=.1),oq_y=g('oq_y',(.62,.58,.50)),kamar_m=MAT['charm_q'])
        asosiy(P0,('shim','etik','belbog','belbog_t')); MAT['etik']=MAT['charm_q']; MAT['charm']=MAT['charm_q']; ton('ton','ton',.020,1.95,.035,past=.06,bilak_keng=.115,hosh='hoshiya',silliq=22); etak('ton','etak',.14,-.74,.300,.27,.016,8,.06,None,'hoshiya',.06); yoqa('oq_y','yoqa_i',.020,.006); yoqa('ton','yoqa',.004,.016); nishon('nishon_m'); futou()
    elif N=='mogul':
        mt(ton=g('ton',(.050,.075,.16),'zarbof.png',(.48,.32,.12),(.8,.8),metal=.4),hoshiya=g('hoshiya',(.24,.14,.04),'islimiy.png',(.12,.03,.02),metal=0),kamar_m=g('kamar_m',(.42,.20,.035)),tepa=g('tepa',(.22,.022,.016),paxta=3))
        asosiy(P0,('shim','etik','bilak')); MAT['polat']=MAT['charm']; ton('ton','ton',.018,2.,.030,past=.06); etak('ton','etak',.14,-.60,.30,.27,.014,9,.06,(.006,.02),'hoshiya'); yoqa('hoshiya','yoqa',.026,.013); tasma('hoshiya','qiya',[.52,.49,.44,.30,.13],[.045,-.03,-.13,-.19,-.20],.040,.015); belbog('kamar_m','sash',en=.042); telpak('moyna','tepa',uchli=True,r=.118,qalin=.034); xanjar(-.07,'charm'); qin_(.245)
    elif N=='temirchi':
        mt(ton=g('ton',(.21,.045,.026),eski=.5),kamar_m=MAT['charm'],rum=g('rum',(.045,.055,.085),eski=.4),fart=charm('fart',(.115,.060,.030,1),.6))
        asosiy(P0,('shim','etik')); ton('ton','ton',.014,.82,.020,past=.06); etak('ton','etak',.14,-.30,.265,.235,.008,9,.08,(.010,.03)); yoqa('ton','yoqa',.006,.010); fartuk('fart'); rumolcha('rum'); salla('rum',None,.108,.045,.017,5); soch_qalpoq()
        for t in(1,-1): a,b=QB[0]*[t,1,1],QB[1]*[t,1,1]; halqa(.058,a+(b-a)*.80,b-a,(1,0,.3),'ton','ton_q',lambda n,t=t:bir_w(n,**{('Left' if t>0 else 'Right')+'Arm':1}),.010,40,10,1.6)
    elif N=='bobo':
        mt(ton=g('ton',OQ,eski=.3),ust=g('ust',(.1,.1,.1),yol=[(.30,(.050,.030,.065)),(.06,(.34,.25,.12)),(.24,(.045,.075,.060)),(.06,(.34,.25,.12)),(.34,(.16,.035,.022))],kat=(5,1),paxta=0),hoshiya=g('hoshiya',(.05,.035,.03)),kamar_m=g('kamar_m',(.22,.05,.03)))
        asosiy(P0,('shim','etik')); ton('ton','ton',.010,1.95,.01,past=.06); etak('ton','etak',.14,-.52,.255,.232,.004,9,.07,(.008,.015)); yoqa('ton','yoqa',.012,.008); belbog('kamar_m','sash',qo=.005); ton('ust','ust',.044,1.80,.028,ochiq=.060,past=.06,bilak_keng=.035,silliq=20,uvk=(1,1)); etak('ust','ust_e',.135,-.66,.320,.290,.032,11,.07,(.066,.085))
        for t in(1,-1): tasma('hoshiya','lat',[.56,.45,.30,.13],[.095*t,.062*t,.060*t,.066*t],.030,.037)
        salla('salla','hoshiya',r=.116,bal=.090,qalin=.032,orama=9,dum=True,seed=6)
    elif N=='chopon':
        mt(ton=g('ton',(.24,.165,.095),eski=.6,tosh=2.5),hoshiya=MAT['jun'],kamar_m=g('kamar_m',(.13,.075,.035),eski=.5),koylak_m=g('koylak_m',BEJ,eski=.5))
        asosiy(P0,('shim','etik')); ton('koylak_m','ich',.006,.2,.0,past=.25,yengsiz=True); ton('ton','ton',.022,2.,.034,past=.06,ochiq=.030); etak('ton','etak',.14,-.42,.285,.255,.018,8,.07,(.030,.055),uvk=(1,1)); 
        for t in(1,-1): tasma('jun','lat',[.56,.45,.30,.13],[.085*t,.034*t,.030*t,.032*t],.036,.026,.009)
        yoqa('jun','yoqa',.006,.020,oldi=.06); belbog('kamar_m','sash',qo=.026,en=.026); telpak('jun',None,r=.118,qalin=.032); sumka(1)
    elif N=='dehqon':
        mt(ton=g('ton',(.46,.39,.28),eski=.6,tosh=2.),hoshiya=g('hoshiya',(.16,.035,.022)),kamar_m=g('kamar_m',(.20,.055,.03),eski=.5))
        asosiy(P0,('shim','etik')); ton('ton','ton',.012,1.7,.026,past=.06); etak('ton','etak',.14,-.30,.262,.232,.008,8,.09,(.010,.045)); yoqa('ton','yoqa',.0,.010); tasma('hoshiya','qiya',[.54,.45,.34],[.03,.004,.0],.016,.016); belbog('kamar_m','sash',en=.040); shlyapa(); soch_qalpoq(); sumka(1,'koylak_oq')
    elif N=='savdogar':
        mt(ton=g('ton',(.40,.32,.20),eski=.3),ust=g('ust',(.1,.1,.1),yol=[(.40,(.16,.060,.022)),(.10,(.42,.29,.11)),(.34,(.055,.070,.045)),(.16,(.24,.030,.020))],kat=(4,1)),hoshiya=g('hoshiya',(.10,.04,.02),'islimiy.png',(.44,.30,.12)),kamar_m=g('kamar_m',(.05,.10,.095)))
        asosiy(P0,('shim','etik')); ton('ton','ton',.014,1.95,.01,past=.06); etak('ton','etak',.14,-.56,.262,.245,.010,9,.07,(.008,.015)); yoqa('ton','yoqa',.014,.009); belbog('kamar_m','sash',qo=.007); ton('ust','ust',.044,1.75,.03,ochiq=.064,past=.06,hosh='hoshiya',bilak_keng=.04,silliq=20); etak('ust','ust_e',.135,-.66,.325,.298,.036,11,.07,(.070,.088),'hoshiya')
        for t in(1,-1): tasma('hoshiya','lat',[.56,.45,.30,.13],[.095*t,.064*t,.062*t,.068*t],.036,.042)
        salla('salla','hoshiya',r=.118,bal=.090,qalin=.034,orama=9,seed=7); sumka(1)
    elif N=='ona':
        mt(ton=g('ton',(.22,.050,.030),'zarbof.png',(.42,.27,.10),(1,1),metal=.2),ust=g('ust',(.040,.060,.095),'islimiy.png',(.38,.25,.10),metal=.2),hoshiya=g('hoshiya',(.07,.035,.02),'islimiy.png',(.46,.31,.12)),kamar_m=g('kamar_m',(.30,.17,.05)),rom=g('rom',(.60,.54,.44),eski=.2))
        asosiy(P0,('shim','etik')); ton('ton','ton',.016,2.,.026,past=.06,hosh='hoshiya',silliq=24); etak('ton','etak',.14,-.74,.290,.265,.012,11,.09,None,'hoshiya',.06); ton('ust','ust',.030,.2,.0,ochiq=.055,past=.06,yengsiz=True,silliq=24); etak('ust','ust_e',.135,-.18,.255,.232,.026,10,.05,(.055,.09),'hoshiya')
        for t in(1,-1): tasma('hoshiya','lat',[.555,.45,.30,.13],[.085*t,.055*t,.054*t,.060*t],.024,.034)
        belbog('kamar_m','sash',qo=.030,en=.024,osma=.2); romol('rom',hosh='hoshiya'); soch_qalpoq(cheti=.800,orqa=.9)
    elif N=='qiz':
        mt(ton=g('ton',(.045,.105,.070),'zarbof.png',(.52,.37,.15),(1,1),metal=.3),hoshiya=g('hoshiya',(.22,.05,.03),'islimiy.png',(.58,.40,.16)),kamar_m=g('kamar_m',(.34,.06,.035)),rom=g('rom',(.66,.60,.52),eski=.12),tikma=g('tikma',(.17,.03,.03),'girih.png',(.60,.42,.17),metal=.3))
        asosiy(P0,('shim','etik')); ton('ton','ton',.016,2.,.026,past=.06,hosh='hoshiya',silliq=24); etak('ton','etak',.14,-.74,.285,.26,.012,11,.09,None,'hoshiya',.06); tasma('hoshiya','qiya',[.53,.40,.25,.13],[0,0,0,0],.044,.020); belbog('kamar_m','sash',qo=.020,en=.022,osma=.24); romol('rom',uzun=.95,hosh='hoshiya',yuz=.115); bosh_jism('tikma','toj',[(.118,.040),(.121,.043),(.120,.092),(.112,.110),(.070,.120),(.0001,.122)],110,uvk=(8,1),o=(.090,.1105),surish=(0,.006,-.018)); soch_qalpoq(cheti=.800,orqa=.9)
    elif N=='bola':
        mt(ton=g('ton',(.42,.35,.24),eski=.45),ust=g('ust',(.1,.1,.1),yol=[(.45,(.20,.060,.026)),(.12,(.40,.28,.12)),(.43,(.050,.065,.085))],kat=(4,1)),hoshiya=g('hoshiya',(.06,.035,.02)),kamar_m=g('kamar_m',(.25,.045,.028)),dop=g('dop',(.020,.022,.026),'girih.png',(.62,.55,.42),(1,1),metal=0))
        asosiy(P0,('shim','etik')); ton('ton','ton',.012,1.95,.018,past=.06); etak('ton','etak',.14,-.36,.262,.235,.008,8,.08,(.008,.02)); yoqa('ton','yoqa',.004,.009); ton('ust','ust',.030,.55,.02,ochiq=.060,past=.06,silliq=20); etak('ust','ust_e',.135,-.22,.285,.255,.028,9,.05,(.062,.085)); belbog('kamar_m','sash',qo=.034,en=.026,osma=.2); doppi('dop','hoshiya'); soch_qalpoq(cheti=.775,orqa=.66)
    for k in [k for k in Q if k[1]=='etik' ]: pass
