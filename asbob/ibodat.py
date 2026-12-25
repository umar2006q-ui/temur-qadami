"""Mahalla ibodatxonalari: g'isht masjidcha, budda ibodatxonasi, tosh cherkov (Gurjiston, Arman), xoda cherkov (Rus). Yangi rasm yo'q: qala.jpg va shimol.jpg atlaslari.
python3 asbob/ibodat.py : model/{masjidcha,butxona,cherkovcha,cherkovx}{,_uzoq}.glb, malumot/tosiq.json ga qo'shiladi. Eshik +z da, mehrob yoki mehrobcha -z da"""
import ast,json,struct
import numpy as np
def ol(f,*nom): # modul butun ishlamaydi (yuklangan modellar kerak): faqat quruvchilarini olamiz (masjid.py dagidek)
    t=open(f).read(); return '\n'.join(ast.get_source_segment(t,n) for n in ast.parse(t).body if getattr(n,'name','') in nom)
r=np.random.default_rng(5); rav=None; exec(ol('asbob/qala.py','Q','birlash','tomx','saroy','kuza')); exec(ol('asbob/jangchi.py','yoz')); XODA,TAXTA,ESHIK,UCH,DERAZA,YOG,SOMON,OQ,GUMB,GOR,OYNA=range(11); XM=4.8
exec(ol('asbob/shimol.py','xoda','ikkinishab','yogq','chodir'))
def masjidcha(uz): # devori g'isht, peshayvoni yog'och ustunli, gumbazi firuza
    s=Q(); s.quti(0,0,12.6,12.6,1.9,-1.7,0,1,3); s.quti(0,-1.6,10.6,8.,4.4,.2,0,1,3); s.dum(0,-1.8,[(3.,4.6),(3.,5.5),(3.2,5.6)],2,8 if uz else 18); s.dum(0,-1.8,[(3.2,5.6),(3.35,6.5),(3.,7.7),(2.1,8.8),(1.,9.5),(.12,10.),(.06,10.7),(.01,10.8)],4,8 if uz else 20)
    s.quti(0,-5.9,2.6,1.2,3.4,.2,0,1,3); s.quti(0,4.3,11.,3.9,.22,3.9,0,5,3,4.) # mehrob, ayvon tomi
    s.quti(0,2.5,3.6,.5,5.6,.2,0,1,3); s.quti(0,2.78,2.9,.1,.95,4.5,0,2,2,3.); s.quti(0,2.78,1.7,.14,2.7,.2,0,5,None,2.6)
    s.dum(7.4,-3.4,[(1.25,-1.6),(1.05,6.),(.85,10.4),(1.2,10.7),(1.2,11.2)],1,7 if uz else 14); s.dum(7.4,-3.4,[(.75,11.2),(.75,12.7),(1.05,12.8),(.7,13.6),(.05,14.5),(.01,15.)],4,7 if uz else 12)
    if uz: return s
    for e in np.linspace(-5.,5.,5): s.quti(e,5.9,.24,.24,3.7,.2,0,5,None,3.); s.quti(e,5.9,.6,.36,.2,3.72,0,5,None,3.)
    for e in(-1,1): s.quti(e*3.5,2.45,1.2,.12,1.6,1.3,0,5,None,2.4); s.quti(e*5.32,-1.6,1.1,.12,1.5,1.6,np.pi/2,5,None,2.4); s.dum(e*5.3,2.4,[(.42,.2),(.36,4.9),(.5,5.),(.1,5.6),(.01,5.7)],2,10,3.)
    s.dum(7.4,-3.4,[(1.08,5.6),(1.03,6.5)],2,14,3.); s.quti(-4.6,5.4,1.6,.9,.42,.2,0,5,22,2.); s.dum(4.8,8.3,[(.5,-.4),(.45,.7),(.55,.75),(.4,.72)],21,12,2.) # so'ri va tahorat ko'zasi
    kuza(s,5.7,8.1,1.1); return s
def butxona(uz): # g'isht supada qizil ustunli bino, oldida isiriqdon
    s=Q(); s.quti(0,0,14.5,13.,2.1,-1.5,0,17,17); s.quti(0,7.2,4.,1.6,1.4,-1.1,0,17,17); saroy(s,0,-1.2,10.4,7.2,3.3,2,uz,0.,.6)
    if uz: return s
    for e in(-4.4,-1.6,1.6,4.4): s.quti(e,3.6,.36,.36,3.,.6,0,18,None,3.)
    s.dum(0,5.2,[(.35,.6),(.3,.9),(.62,1.2),(.7,1.55),(.6,1.6),(.5,1.35)],17,12,2.); s.quti(0,2.52,1.8,.12,2.4,.6,0,5,None,2.4)
    for e in(-1,1): s.quti(e*6.6,6.,.5,.5,1.5,.6,0,17,16,2.); s.quti(e*6.6,6.,.8,.8,.3,2.1,0,16,16,2.)
    return s
def cherkovcha(uz): # tosh: ikki nishabli tom, baland qirrali baraban, konus gumbaz
    s=Q(); s.quti(0,0,9.4,13.,1.7,-1.5,0,17,17); n=8 if uz else 12
    for w,d,h in((7.4,11.,4.6),(9.,4.2,4.6)):
        s.quti(0,0 if d>6 else -.6,w,d,h,.2,0,1,None,5.); z0=0 if d>6 else -.6; H=h+.2
        if d>6: # tom: ikki yuza va ikki peshtoq
            W,D=w/2+.35,d/2+.35; t=H+2.6; s.p([[(W,H-.2,D),(W,H-.2,-D),(0,t,-D),(0,t,D)],[(-W,H-.2,-D),(-W,H-.2,D),(0,t,D),(0,t,-D)]],16,5.); s.p([[(-w/2,H,d/2),(w/2,H,d/2),(0,t-.1,d/2),(0,t-.1,d/2)],[(w/2,H,-d/2),(-w/2,H,-d/2),(0,t-.1,-d/2),(0,t-.1,-d/2)]],1,5.)
        else:
            W,D=w/2+.3,d/2+.3; t=H+2.; s.p([[(-W,H-.2,z0+D),(W,H-.2,z0+D),(W,t,z0),(-W,t,z0)],[(W,H-.2,z0-D),(-W,H-.2,z0-D),(-W,t,z0),(W,t,z0)]],16,5.); s.p([[(w/2,H,z0+d/2),(w/2,H,z0-d/2),(w/2,t-.1,z0),(w/2,t-.1,z0)],[(-w/2,H,z0-d/2),(-w/2,H,z0+d/2),(-w/2,t-.1,z0),(-w/2,t-.1,z0)]],1,5.)
    s.dum(0,-.6,[(1.9,5.4),(1.9,9.6),(2.15,9.7)],1,n); s.dum(0,-.6,[(2.2,9.6),(.05,13.4),(.01,13.5)],16,n,4.); s.quti(0,-.6,.12,.12,1.5,13.3,0,5,5); s.quti(0,-.6,.8,.12,.12,14.2,0,5,5)
    s.dum(0,-5.6,[(1.9,.2),(1.9,3.7),(2.,3.8),(.01,5.2)],1,n)
    if uz: return s
    s.quti(0,5.55,1.5,.14,2.5,.2,0,5,None,2.6); s.quti(0,5.6,2.1,.2,.3,2.75,0,17,17,3.)
    for t in np.arange(8)*np.pi/4: s.quti(np.sin(t)*1.86,-.6+np.cos(t)*1.86,.34,.14,2.2,6.8,t,5,None,2.4)
    for e in(-1,1): [s.quti(e*3.72,v,.5,.12,1.6,2.2,e*np.pi/2,5,None,2.4) for v in(-4.,3.2)]
    return s
def cherkovx(uz): # rus qishlog'ining xoda cherkovi
    s=Q(); s.quti(0,0,7.4,12.4,1.7,-1.5,0,GOR,GOR); xoda(s,0,.6,6.4,7.4,4.2,.2,0,uz); ikkinishab(s,0,.6,6.4,7.4,4.4,4.4,0,uz); xoda(s,0,-4.6,4.4,3.,3.4,.2,0,uz); chodir(s,0,-4.6,4.4,2.,3.6,0,.4)
    s.quti(0,.6,1.5,1.5,1.4,8.2,0,TAXTA,None,3.); s.dum(0,.6,[(.62,9.4),(.62,10.6),(.95,10.9),(1.05,11.4),(.8,12.1),(.35,12.7),(.05,13.3),(.01,13.4)],TAXTA,6 if uz else 12,3.); s.quti(0,.6,.12,.12,1.5,13.2,0,GUMB,GUMB); s.quti(0,.6,.8,.12,.12,14.1,0,GUMB,GUMB)
    if uz: return s
    s.quti(0,4.36,1.4,.14,2.2,.4,0,ESHIK,YOG,2.4); s.quti(0,5.6,2.8,2.4,.4,0,0,YOG,ESHIK,3.); ikkinishab(s,0,5.6,2.8,2.4,1.2,3.,0,0,TAXTA,.3); [s.quti(e*1.2,6.6,.18,.18,2.6,.4,0,YOG,None,3.) for e in(-1,1)]
    for e in(-1,1): [s.quti(e*3.26,v,.8,.14,1.1,2.,e*np.pi/2,DERAZA,YOG,1.1) for v in(-1.4,2.4)]
    return s
T=json.load(open('malumot/tosiq.json'))
for f in(masjidcha,butxona,cherkovcha,cherkovx):
    for uz in(0,1):
        s=f(uz); s.yoz(f.__name__+('_uzoq' if uz else ''))
        if not uz: T[f.__name__]=s.K
json.dump(T,open('malumot/tosiq.json','w'),separators=(',',':'))
