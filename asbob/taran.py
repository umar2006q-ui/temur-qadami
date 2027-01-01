"""Qo'chqor (0.55): tomli g'ildirakli taran. python3 asbob/taran.py : model/qamal_taran.glb (rom) va qamal_bolta.glb (osma xoda, o'rtasi 0 da, temir boshi -z)"""
import sys; sys.path.insert(0,'asbob'); import meros as M, usta, numpy as np
from meros import J,yangi,rr,ichida
def taran(uz):
    s=yangi(uz); u=s.u; k=lambda:rr.uniform(.85,1.1)
    for q in(-1,1):
        u.bar((q*1.3,.75,-3.3),(q*1.3,.75,3.3),.3,.32,rang=k())
        for t in(.03,.5,.97): u.tasma_((q*1.3,.75,-3.3),(q*1.3,.75,3.3),t,.34)
        for z in(-2.3,2.3): ichida(u,q*1.62,.72,z,0,u.gildirak,.72,10,.16)
        for z in(-2.9,0,2.9):
            a,b=(q*1.3,.8,z),(q*.12,3.5,z); u.bar(a,b,.22,rang=k()); u.arqon(a,b,.94,.15,4); u.tasma_(a,b,.06,.24)
        # xom teri bilan qoplangan qiya tom
        P=J([[(q*(.08+1.72*v),3.72-1.95*v+.05*np.sin(z*3.1+v*5)-.06*np.sin(v*3.14),z) for z in np.linspace(-3.5,3.5,15)] for v in np.linspace(0,1,7)])
        for p in(P,P[::-1]): u.tor(p if q<0 else p[:,::-1],'kigiz',(.5,.36,.25),m=.45)
        for v in(.3,.98): u.bar((q*(.08+1.72*v),3.75-1.95*v,-3.55),(q*(.08+1.72*v),3.75-1.95*v,3.55),.09,rang=k())
        for z in np.arange(-3.3,3.4,1.1): u.bar((q*.06,3.8,z),(q*1.82,1.8,z),.07,rang=k())
    u.bar((0,3.66,-3.6),(0,3.66,3.6),.24,rang=1.)
    for z in(-3.,0.,3.): u.bar((-1.45,.62,z),(1.45,.62,z),.2,rang=k())
    return s
def bolta(uz): # xoda: temir qo'chqor boshi -z da, ikki arqon tepaga
    s=yangi(uz); u=s.u; a,b=(0,0,-3.6),(0,0,3.2); u.gola(a,b,.3,.26,n=12,uch=2,m=.8)
    for t in(.12,.3,.5,.7,.9): u.tasma_(a,b,t,.58,.12)
    with u.oq((0,0,-3.5),(0,0,-4.5)): u.chark([(.34,-.25),(.38,0),(.36,.3),(.27,.62),(.16,.8),(.01,.86)],'temir',14,1.05)
    for q in(-1,1): # buralgan shoxlari
        t=np.linspace(0,4.4,11); p=J([q*(.3+.06*t),.18+.24*np.sin(t),-3.95+.3-.3*np.cos(t)]).T
        for i in range(10): u.gola(p[i],p[i+1],.1-.008*i,.092-.008*i,n=7,q='temir',uch=2 if i==9 else 0)
    for z in(-1.9,1.9):
        for q in(-1,1): u.gola((q*.28,-.05,z),(q*.06,1.75,z),.035,n=5,q='somon',rang=.75,uch=0)
    return s
if __name__=='__main__':
    for t,f in(('qamal_taran',taran),('qamal_bolta',bolta)): M.meros(t,f,0,lod=0)
