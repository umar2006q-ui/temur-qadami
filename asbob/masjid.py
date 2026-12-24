"""Bulg'or va Sibir yog'och masjidi: xodadan namozxona, tom o'rtasidan ko'tarilgan minora, oy. rasm/shimol.jpg atlasi (asbob/shimol.py)
python3 asbob/masjid.py : model/masjid{,_uzoq}.glb"""
import ast,json,struct
import numpy as np
def ol(f,*nom): # modul butun ishlamaydi (yuklangan modellar kerak): faqat quruvchilarini olamiz
    t=open(f).read(); return '\n'.join(ast.get_source_segment(t,n) for n in ast.parse(t).body if getattr(n,'name','') in nom)
r=np.random.default_rng(5); rav=None; exec(ol('asbob/qala.py','Q','birlash')); exec(ol('asbob/jangchi.py','yoz')); XODA,TAXTA,ESHIK,UCH,DERAZA,YOG,SOMON,OQ,GUMB,GOR,OYNA=range(11); XM=4.8
exec(ol('asbob/shimol.py','xoda','ikkinishab','yogq','chodir'))
def masjid(uz): # mehrob -z tomonda, eshik +z
    s=Q(); s.quti(0,0,11.4,15.4,1.4,-.9,0,GOR,GOR); xoda(s,0,0,10.6,14.6,5.4,.5,0,uz); ikkinishab(s,0,0,10.6,14.6,5.2,5.9,0,uz)
    xoda(s,0,-8.4,4.2,2.6,3.6,.5,0,uz); chodir(s,0,-8.4,4.2,2.,4.1,0,.4) # mehrob
    xoda(s,0,.6,4.,4.,5.2,8.8,0,uz); s.quti(0,.6,4.7,4.7,.3,14.,0,YOG,YOG,3.); s.dum(0,.6,[(1.5,14.2),(1.4,18.2)],XODA,8,XM); s.dum(0,.6,[(2.1,18.),(2.1,18.25)],YOG,8,3.)
    s.dum(0,.6,[(1.2,18.2),(1.2,20.2)],DERAZA,8,2.4); s.dum(0,.6,[(1.9,20.1),(1.2,21.6),(.5,24.4),(.02,27.)],TAXTA,8,6.)
    s.dum(0,.6,[(.05,26.8),(.05,27.9)],GUMB,4); t=np.linspace(-2.2,2.2,4 if uz else 9)
    for a,b in zip(t,t[1:]): p=lambda q:np.array([.55*np.sin(q),28.35-.55*np.cos(q),.6]); yogq(s,p(a),p(b),.13,GUMB) # oy
    if uz: return s
    for k in range(8): q=k*np.pi/4; s.quti(1.95*np.sin(q),.6+1.95*np.cos(q),.12,.12,1.,18.2,q,YOG,None,3.)
    for e in(-1,1):
        for v in(-5,-2,1,4): s.quti(e*5.36,v,1.1,.14,1.7,2.2,e*np.pi/2,DERAZA,YOG,1.7)
        s.quti(e*3.2,7.36,1.1,.14,1.7,2.2,0,DERAZA,YOG,1.7)
        for v in(8.,10.): s.quti(e*1.9,v,.24,.24,2.9,.4,0,YOG,None,3.)
    s.quti(0,9.,4.6,3.2,.4,0,0,YOG,ESHIK,3.); s.quti(0,7.4,1.7,.14,2.5,.5,0,ESHIK,YOG,2.5); ikkinishab(s,0,9.,4.4,3.,1.7,3.3,0,0,TAXTA,.35); s.quti(0,11.,2.4,.8,.2,0,0,YOG,ESHIK,3.)
    return s
s=masjid(0); s.yoz('masjid'); masjid(1).yoz('masjid_uzoq')
