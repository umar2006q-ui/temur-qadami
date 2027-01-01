"""O'lkalarning bosh binolari (0.54): har shahar markazida o'z me'morchiligi. Jome masjidning aynan o'rnida turadi (shader/bino.gdshader yashir), to'siqlar o'zgarmaydi.
python3 asbob/obida.py [nom ...] : model/obida_*.glb. Markazi 0,0; tanasi 20x16 m, minorasi (14,7) da; peshtoq +z da"""
import sys; sys.path.insert(0,'asbob'); import meros as M, usta, numpy as np
from meros import peshtoq,guldasta,minora,ichida,yoz,urug,yangi
from usta import J
TOSH=(1.35,1.25,1.05); QIZ=(1.75,.78,.58); OQ=(1.6,1.57,1.5); KUL=(.95,.97,1.); QOR=(1.2,.72,.55)
def tana(u,W,D,h,q,rang=1.,uz=0,yol=None,poy='yonma',der=1): # to'rt devor, tom, derazalar; yol: navbatma-navbat ikkinchi rang
    for k in range(4):
        A,B=(W,D) if k%2==0 else (D,W)
        with u.joy(a=k*np.pi/2):
            n=1 if uz or yol is None else max(2,int(h/.9))
            for i in range(n):
                y0,y1=(-.6 if i==0 else h*i/n),h*(i+1)/n; u.yuz([(-A/2,y0,B/2),(A/2,y0,B/2),(A/2,y1,B/2),(-A/2,y1,B/2)],q,rang=rang if i%2==0 or yol is None else yol)
            if uz: continue
            ichida(u,0,-.4,B/2+.06,0,u.blok,A+.3,1.1,.3,poy,.03,rang=rang); ichida(u,0,h-.3,B/2-.05,0,u.blok,A+.6,.34,.6,poy,.03,rang=rang,past=1)
            if der:
                m=int(A/3.4)
                for j in range(m):
                    x=(j-(m-1)/2)*A/m
                    if k==0 and abs(x)<4.6: continue
                    with u.joy(x,h*.3,B/2+.05): u.ravoqli(A/m-.5,h*.55,.72,h*.22,.7,0,.12,poy,5,ichi=1,rang=rang); u.yuz([(-.72,0,-.1),(.72,0,-.1),(.72,h*.22+.68,-.1),(-.72,h*.22+.68,-.1)],'panjara')
    u.yuz([(-W/2,h,D/2),(W/2,h,D/2),(W/2,h,-D/2),(-W/2,h,-D/2)],'tom')
def doira(u,x,y,z,pr,q,n,**k):
    with u.joy(x,y,z): u.chark(pr,q,n,**k)
def qubba(u,x,y,z,R,h,uz,q='gumbaz',rang=1.,dr=.35,dq='koshin',drang=1.,qov=24,kk=.035): # baraban va gumbaz
    n=(36 if R>3 else 20) if not uz else 9
    with u.joy(x,y,z): u.chark([(R*.98,-.1),(R*.98,R*dr)],dq,n,rang=drang,m=1.6); u.chark([(R*.98,R*dr),(R*1.08,R*dr+.14),(R*1.08,R*dr+.28),(R*.9,R*dr+.3)],'yonma',n,rang=drang)
    with u.joy(x,y+R*dr+.25,z): u.gumbaz(R,h,n,q=q,qov=qov,kk=kk,uz=uz,rang=rang)
def tojlar(u,W,D,h,q,rang,qad=1.35,w=1.05,by=1.1): # tom chetidagi kunguralar
    for A,z,a in((W,D/2,0),(W,-D/2,np.pi)):
        for x in np.arange(-A/2+.6,A/2-.3,qad): ichida(u,x,h,z-.2*np.sign(z),a,u.kungura,w,by,.4,q,5,rang=rang)
    for x in(-W/2+.2,W/2-.2):
        for z in np.arange(-D/2+.6,D/2-.3,qad): ichida(u,x,h,z,np.pi/2,u.kungura,w,by,.4,q,5,rang=rang)
# ---- yetti uslub
def eron(s,u,uz): # qo'sh minorali baland peshtoq, sarg'ish g'isht, yirik firuza gumbaz
    tana(u,20,16,6.6,'gisht',(1.25,1.08,.82),uz)
    with u.joy(0,0,8.6): peshtoq(s,11.5,14.5,3.6,6.6,3.1,3.4,0,uz); u.yuz([(-3.6,-.2,-.2),(3.6,-.2,-.2),(3.6,10,-.2),(-3.6,10,-.2)],'koshin',m=1.7)
    for e in(-1,1): 
        with u.joy(e*5.1,13.5,8.4): minora(u,.95,11.5,uz)
    qubba(u,0,6.6,-1.2,5.6,9.6,uz,rang=(.95,1.05,1.12),dr=.62)
    for e in(-1,1): qubba(u,e*7.3,6.6,-4.6,1.9,2.9,uz,q='gisht',rang=(1.2,1.05,.8),dq='bannoiy')
    with u.joy(14,0,7): u.chark([(1.7,-.6),(1.5,1.2)],'yonma',12 if not uz else 6); u.chark([(1.45,1.2),(1.2,5.5)],'bannoiy',12 if not uz else 6,m=2.); u.chark([(1.5,5.5),(1.6,5.8),(.01,5.9)],'gisht',12 if not uz else 6)
def misr(s,u,uz): # ola-bula tosh devor, o'yma tosh gumbaz, uch qavatli minora
    tana(u,20,16,8.4,'yonma',TOSH,uz,yol=QOR)
    with u.joy(0,0,8.3):
        u.ravoqli(7.6,13,2.1,7.,2.,1.2,1.6,'yonma',9 if not uz else 4,rang=TOSH); [u.yuz([(e*3.8,-.5,1.2),(e*3.8,-.5,-1.2),(e*3.8,13,-1.2),(e*3.8,13,1.2)][::1 if e>0 else -1],'yonma',rang=TOSH) for e in(-1,1)]; u.yuz([(-3.8,13,1.2),(3.8,13,1.2),(3.8,13,-1.2),(-3.8,13,-1.2)],'yonma',rang=TOSH); u.yuz([(3.8,0,-1.2),(-3.8,0,-1.2),(-3.8,13,-1.2),(3.8,13,-1.2)],'yonma',rang=TOSH); u.yuz([(-2.1,-.2,-.35),(2.1,-.2,-.35),(2.1,9,-.35),(-2.1,9,-.35)],'bannoiy',m=2.,rang=(1.3,1.1,.9))
        if not uz: ichida(u,0,0,-.3,0,u.eshik,2.2,3.4)
    if not uz: tojlar(u,20,16,8.4,'yonma',TOSH)
    qubba(u,-3.6,8.4,-2.2,4.7,7.6,uz,q='yonma',rang=(1.5,1.36,1.1),dr=.7,dq='yonma',drang=TOSH,qov=40,kk=.07); qubba(u,6.2,8.4,-3.6,2.5,4.,uz,q='yonma',rang=(1.5,1.36,1.1),dr=.5,dq='yonma',drang=TOSH,qov=28,kk=.06)
    with u.joy(14,0,7):
        u.blok(4.2,13.5,4.2,'yonma',.05,rang=TOSH); k=8 if not uz else 6
        u.chark([(2.5,13.4),(2.7,13.9),(2.7,14.5),(1.75,14.5),(1.7,20.5),(2.2,21.),(2.2,21.6),(1.15,21.6),(1.1,25.),(1.5,25.3)],'yonma',k,rang=TOSH); u.chark([(1.5,25.3),(1.55,26.),(1.1,27.6),(.3,28.6),(.12,29.6),(.01,30.4)],'yonma',k*2,rang=(1.5,1.36,1.1))
        for y in(4,8,11.5): ichida(u,0,y,0,0,u.blok,4.3,.7,4.3,'yonma',.02,rang=QOR)
def hind(s,u,uz): # qizil qumtosh, oq piyoz gumbazlar, burchak chatrilari, qirrali baland minor
    tana(u,20,16,7.4,'yonma',QIZ,uz)
    with u.joy(0,0,8.4):
        u.ravoqli(9.5,11.5,2.5,5.8,2.3,1.3,1.8,'yonma',9 if not uz else 4,rang=QIZ); [u.yuz([(e*4.75,-.5,1.3),(e*4.75,-.5,-1.3),(e*4.75,11.5,-1.3),(e*4.75,11.5,1.3)][::1 if e>0 else -1],'yonma',rang=QIZ) for e in(-1,1)]; u.yuz([(-4.75,11.5,1.3),(4.75,11.5,1.3),(4.75,11.5,-1.3),(-4.75,11.5,-1.3)],'yonma',rang=QIZ); u.yuz([(4.75,0,-1.3),(-4.75,0,-1.3),(-4.75,11.5,-1.3),(4.75,11.5,-1.3)],'yonma',rang=QIZ); u.yuz([(-2.5,-.2,-.45),(2.5,-.2,-.45),(2.5,8.2,-.45),(-2.5,8.2,-.45)],'yonma',rang=OQ)
        for e in(-1,1): ichida(u,e*3.5,.8,1.38,0,u.blok,.35,10.2,.12,'yonma',.02,rang=OQ)
        ichida(u,0,10.9,1.38,0,u.blok,9.3,.3,.12,'yonma',.02,rang=OQ)
        if not uz: ichida(u,0,0,-.4,0,u.eshik,2.2,3.4)
    qubba(u,0,7.4,-1.5,4.6,7.6,uz,q='yonma',rang=OQ,dr=.55,dq='yonma',drang=QIZ,qov=16,kk=.03)
    for e in(-1,1): qubba(u,e*6.9,7.4,-1.5,2.8,4.7,uz,q='yonma',rang=OQ,dr=.4,dq='yonma',drang=QIZ,qov=16,kk=.03)
    for x in(-9,9):
        for z in(-7,7): # chatri: to'rt ustunli qubbacha
            with u.joy(x,7.4,z):
                if not uz: [u.gola((a*.8,0,b*.8),(a*.8,1.9,b*.8),.13,n=6,q='yonma',uch=0,rang=QIZ) for a in(-1,1) for b in(-1,1)]
                u.chark([(1.45,1.9),(1.45,2.05),(1.,2.1)],'yonma',12 if not uz else 6,rang=QIZ)
            with u.joy(x,9.5,z): u.gumbaz(1.05,1.7,14 if not uz else 6,q='yonma',qov=12,uz=uz,rang=OQ)
    with u.joy(14,0,7):
        n=24 if not uz else 8; r=lambda y:2.45*(1-y/46); Y=[-.6,9.5,16.5,22.5,27.]
        for i,(a,b) in enumerate(zip(Y,Y[1:])):
            u.chark([(r(v),v) for v in np.linspace(a+.35,b-.55,6)],'yonma',n,rang=QIZ if i!=2 else OQ); u.chark([(r(b),b-.5),(r(b)+.55,b-.1),(r(b)+.55,b+.25),(r(b)*.9,b+.3)],'yonma',n,rang=OQ)
    with u.joy(14,27.2,7): u.gumbaz(.95,1.8,12 if not uz else 6,q='yonma',qov=12,uz=uz,rang=OQ)
def rum(s,u,uz): # kulrang tosh, qo'rg'oshin gumbazlar to'dasi, qalamdek minoralar
    QOR_=(.62,.72,.84); tana(u,20,16,6.8,'yonma',KUL,uz)
    with u.joy(0,6.7,-.6): u.blok(12.4,2.6,12.4,'yonma',.05,rang=KUL)
    qubba(u,0,9.2,-.6,5.4,5.,uz,q='kigiz',rang=QOR_,dr=.28,dq='yonma',drang=KUL,qov=24,kk=.02)
    for x,z in((-6.6,-.6),(6.6,-.6),(0,-5.2),(0,4.4)): qubba(u,x,6.6,z,2.9,2.7,uz,q='kigiz',rang=QOR_,dr=.15,dq='yonma',drang=KUL,kk=.02)
    for x in(-8,8):
        for z in(-6,5): qubba(u,x,6.7,z,1.5,1.4,uz,q='kigiz',rang=QOR_,dr=.3,dq='yonma',drang=KUL,kk=.02)
    with u.joy(0,0,9.3): # peshayvon: uch gumbazli, ustunlar
        for i in range(5):
            if not uz: ichida(u,(i-2)*3.9,0,1.1,0,u.chark,[(.42,0),(.34,.3),(.3,3.9),(.5,4.3)],'yonma',10,rang=OQ)
        ichida(u,0,4.3,0,0,u.blok,16.6,.9,3.4,'yonma',.04,rang=KUL)
        for i in range(4): qubba(u,(i-1.5)*3.9,5.1,0,1.5,1.3,uz,q='kigiz',rang=QOR_,dr=.12,dq='yonma',drang=KUL,kk=.02)
        if not uz: ichida(u,0,0,-1.25,0,u.eshik,2.2,3.4)
    for x,z,b in((14,7,1.),(-10.6,-8.4,.9)):
        with u.joy(x,0,z):
            n=14 if not uz else 6; u.blok(2.6*b,5.2,2.6*b,'yonma',.05,rang=KUL); u.chark([(1.2*b,5.1),(.92*b,6.6),(.86*b,17.5),(1.5*b,18.3),(1.5*b,19.1),(.8*b,19.1),(.76*b,23.5),(1.,23.7)],'yonma',n,rang=OQ); u.chark([(1.02*b,23.7),(.5*b,27.5),(.08,31.),(.01,31.8)],'kigiz',n,rang=QOR_)
def gurji(s,u,uz): # xochsimon tosh ibodatxona, baland baraban, konus tom; yonida qo'ng'iroqxona
    T=(1.35,1.2,.95); C=(1.5,1.05,.85); n=16 if not uz else 8
    def tom2(W,D,h,t): # ikki nishabli tom, uzunasi z bo'ylab
        u.yuz([(W/2+.3,h-.1,D/2+.3),(W/2+.3,h-.1,-D/2-.3),(0,h+t,-D/2-.3),(0,h+t,D/2+.3)],'cherep',rang=C); u.yuz([(-W/2-.3,h-.1,-D/2-.3),(-W/2-.3,h-.1,D/2+.3),(0,h+t,D/2+.3),(0,h+t,-D/2-.3)],'cherep',rang=C)
        for e in(1,-1): P=[(-W/2*e,h,D/2*e),(W/2*e,h,D/2*e),(0,h+t,D/2*e)]; u.yuz([P[0],P[1],P[2],P[2]],'yonma',rang=T)
    tana(u,9.5,18.5,10.,'yonma',T,uz); tom2(9.5,18.5,10.,3.2); tana(u,19.5,8.6,8.6,'yonma',T,uz)
    with u.joy(a=np.pi/2): tom2(8.6,19.5,8.6,2.9)
    for k in range(4): # burchak xonalari
        with u.joy((1 if k%2 else -1)*6.7,0,(1 if k//2 else -1)*6.): u.blok(5.,5.6,4.,'yonma',.04,rang=T); ichida(u,0,5.6,0,0,u.blok,5.4,.3,4.4,'cherep',.03,rang=C)
    with u.joy(0,0,-.2):
        u.chark([(3.7,10.),(3.7,17.2),(4.,17.5),(4.,17.9)],'yonma',n,rang=T); u.chark([(4.25,17.8),(2.2,21.6),(.25,25.2),(.01,25.6)],'cherep',n,rang=C)
        if not uz:
            for i in range(8): 
                with u.joy(a=i*np.pi/4): ichida(u,0,11.8,3.66,0,u.ravoqli,1.5,4.6,.42,3.2,.5,.12,.12,'yonma',5,ichi=1,rang=T); u.yuz([(-.42,11.9,3.68),(.42,11.9,3.68),(.42,15.4,3.68),(-.42,15.4,3.68)],'panjara')
    with u.joy(0,25.3,-.2): u.blok(.14,2.,.14,'temir',.01,rang=(2.4,2.,1.1)); u.bar((-.55,1.3,0),(.55,1.3,0),.14,q='temir',rang=(2.4,2.,1.1))
    with u.joy(0,0,9.3): 
        if not uz: u.eshik(2.,3.2,0.); ichida(u,0,3.6,.1,0,u.ravoqli,4.4,3.,1.5,.2,1.5,.1,.15,'yonma',7,rang=T)
    with u.joy(14,0,7): u.blok(4.2,11.,4.2,'yonma',.05,rang=T); ichida(u,0,11.,0,0,u.blok,4.7,.4,4.7,'yonma',.03,rang=T); [u.gola((a*1.6,11.3,b*1.6),(a*1.6,14.6,b*1.6),.28,n=8,q='yonma',uch=0,rang=T) for a in(-1,1) for b in(-1,1)]; u.chark([(2.7,14.5),(2.7,14.9),(1.3,17.6),(.01,20.4)],'cherep',8,rang=C)
def xorazm(s,u,uz): # konus gumbazli maqbara va osmono'par minora (Ko'hna Urganch)
    tana(u,15,13,7.2,'gisht',(1.1,1.,.86),uz)
    with u.joy(0,0,7.2): peshtoq(s,9.5,13.8,2.7,6.2,2.5,2.9,0,uz); u.yuz([(-2.7,-.2,-.2),(2.7,-.2,-.2),(2.7,8.8,-.2),(-2.7,8.8,-.2)],'bannoiy',m=2.2)
    n=24 if not uz else 9
    with u.joy(0,0,-.9): u.chark([(5.5,7.1),(5.5,9.8)],'bannoiy',n,m=2.4); u.chark([(5.5,9.8),(5.75,10.),(5.75,10.3)],'gisht',n); u.chark([(5.6,10.3),(3.,16.8),(.4,23.2),(.05,24.3),(.01,25.)],'gumbaz',n,rang=(.85,1.05,1.15),qir=None if uz else (lambda th,t:1+.035*np.abs(np.cos(th*10))))
    with u.joy(14,0,7):
        r=lambda y:2.5*(1-y/62); Y=np.linspace(-.6,39,10)
        for i,(a,b) in enumerate(zip(Y,Y[1:])): u.chark([(r(a),a),(r(b-.9),b-.9)],'gisht',n); u.chark([(r(b-.9)+.05,b-.9),(r(b)+.05,b)],'koshin' if i%3==2 else 'bannoiy',n,m=1.4)
        u.chark([(r(39),39),(1.25,39.5),(1.25,40.2),(.8,40.3),(.01,41.2)],'gisht',n)
def saroy(s,u,uz): # Oqsaroy uslubi: ulkan peshtoq, ikki yo'g'on burj, hammasi ko'k koshin; ortida gumbaz
    tana(u,20,12,8.,'gisht',1.,uz)
    with u.joy(0,0,7.6): peshtoq(s,14.5,21.,4.6,9.6,4.2,4.6,0,uz); u.yuz([(-4.6,-.2,-.4),(4.6,-.2,-.4),(4.6,14,-.4),(-4.6,14,-.4)],'koshin',m=1.8)
    with u.joy(0,0,7.4):
        for e in(-1,1): ichida(u,e*8.3,0,0,0,guldasta,u,1.9,23.,uz)
        if not uz: ichida(u,0,0,-.3,0,u.eshik,2.8,4.4)
    qubba(u,0,8.,-1.6,4.9,9.,uz,rang=(.9,1.02,1.15),dr=.7)
    for e in(-1,1): qubba(u,e*7.2,8.,-3.,2.1,3.5,uz,dr=.6)
    with u.joy(14,0,7): minora(u,2.,26.,uz)
# ---- qamaldagi alohida olinadigan binolar (kod/binolar.gd): oldi +z, tosig'i 12x8
def toqi(s,u,uz): # bozor: ko'p gumbazli toqi
    tana(u,14,9,5.,'gisht',1.05,uz,der=0)
    with u.joy(0,0,4.9): peshtoq(s,6.4,7.4,2.1,3.4,1.6,1.4,0,uz); u.yuz([(-2.1,-.2,-.1),(2.1,-.2,-.1),(2.1,5,-.1),(-2.1,5,-.1)],'taxta',rang=.5)
    qubba(u,0,5.,-.4,3.1,3.3,uz,q='gisht',rang=(1.15,1.,.84),dq='bannoiy')
    for x in(-5,5):
        for z in(-2.4,2.2): qubba(u,x,5.,z,1.7,1.9,uz,q='gisht',rang=(1.15,1.,.84),dr=.25,dq='gisht')
def qurolxona(s,u,uz): # baland paxsa devorli ombor, burchak burjlari
    tana(u,14,9,6.4,'paxsa',1.,uz,poy='tosh')
    if not uz: tojlar(u,14,9,6.4,'paxsa',1.)
    for x in(-7,7):
        for z in(-4.5,4.5): doira(u,x,0,z,[(1.7,-.6),(1.35,7.),(1.5,7.3),(1.5,8.1),(1.2,8.1),(.01,7.6)],'paxsa',14 if not uz else 7)
    if not uz: ichida(u,0,0,4.56,0,u.eshik,2.6,3.6); [ichida(u,x,0,5.3,0,M.nayzalar,u,6) for x in(-3.6,3.6)]
def ark(s,u,uz): # hokim qo'rg'oni: qiya asosli baland devor, darvozasi ikki burj orasida
    n=18 if not uz else 8
    for W,D,y0,y1,q in((22.,12.,-.6,5.,'paxsa'),(19.5,10.,5.,11.,'gisht')):
        t=1.1 if y0<0 else 0.
        for k in range(4):
            A,B=(W,D) if k%2==0 else (D,W)
            with u.joy(a=k*np.pi/2): u.yuz([(-A/2-t,y0,B/2+t),(A/2+t,y0,B/2+t),(A/2,y1,B/2),(-A/2,y1,B/2)],q)
        u.yuz([(-W/2,y1,D/2),(W/2,y1,D/2),(W/2,y1,-D/2),(-W/2,y1,-D/2)],'tom')
    if not uz: tojlar(u,22,12,5.,'paxsa',1.); tojlar(u,19.5,10,11.,'gisht',1.); [ichida(u,x,7.2,5.02,0,u.deraza,1.1,1.5) for x in(-7.5,-5.2,5.2,7.5)]
    with u.joy(0,0,6.4): peshtoq(s,7.6,11.5,2.1,5.2,1.9,2.6,0,uz); ichida(u,0,0,-.15,0,u.eshik,2.6,4.) if not uz else None
    for e in(-1,1): doira(u,e*5.2,0,6.6,[(2.3,-.6),(1.8,11.),(2.05,11.5),(2.05,13.),(1.7,13.),(.01,12.4)],'gisht',n)
    qubba(u,0,11.,-1.,3.,4.6,uz)
OB=dict(eron=eron,misr=misr,hind=hind,rum=rum,gurji=gurji,xorazm=xorazm,saroy=saroy,toqi=toqi,qurolxona=qurolxona,ark=ark)
if __name__=='__main__':
    for k in (sys.argv[1:] or OB):
        for uz in(0,1): usta.SIF=uz*2; urug(sum(map(ord,k))); s=yangi(uz); OB[k](s,s.u,uz); usta.SIF=0; yoz(f'obida_{k}'+('_uzoq' if uz else ''),s.u,**(dict(namuna=24) if uz else {}),masofa=4.)
