"""Foydalanuvchi yuborgan grass_medium_02 modelidan yaqin o't tupi: haqiqiy barglarning egilishi va eni saqlanadi, uchburchagi kamayadi.
python3 asbob/ot.py <ot02.npz> <textures papkasi> <vaqtinchalik papka>  -> model/ot.glb (uv: tus, balandlik; rang: barg rangi)"""
import sys,numpy as np
from PIL import Image
npz,tx,vq=sys.argv[1:]; sys.argv=[sys.argv[0],vq]; from jangchi import yoz
from scipy.sparse import coo_matrix; from scipy.sparse.csgraph import connected_components as cc
z=np.load(npz); r=np.random.default_rng(3); D=np.asarray(Image.open(tx+'/grass_medium_02_diff_2k.jpg').convert('RGB'),float)/255; L=[]
for i in (4,6,8):
    v,t,u=z[f'v{i}'],z[f't{i}'],z[f'u{i}']; k=cc(coo_matrix((np.ones(len(t)*3),(t.ravel(),np.roll(t,1,1).ravel())),(len(v),)*2))[1]
    for c in range(k.max()+1):
        q=v[k==c]; h=np.ptp(q[:,2])
        if len(q)<8 or h<.09: continue
        s=(q[:,2]-q[:,2].min())/h; uv=u[(k[t]==c).all(1)].reshape(-1,2); rang=D[((1-uv[:,1])*2047).astype(int),(uv[:,0]*2047).astype(int)]
        P=[];E=[]
        for a in(0,.36,.72,1.):
            m=np.abs(s-a)<(.2 if a<1 else .06); w=q[m]; o=w.mean(0); o[2]=q[:,2].min()+h*a; d=w[:,:2]-w[:,:2].mean(0); e,V=np.linalg.eigh(d.T@d); P.append(o); E.append((np.r_[V[:,1],0],np.sqrt(e[1]/len(w))*1.6))
        L.append((h,np.array(P),E,np.median(rang,0)))
print(len(L),'barg'); L=[x for x in L if x[2][1][1]<.03]; F2=[];W=[];N=[];U=[];F=[];C=[]
w=np.array([x[0] for x in L]); sec=r.choice(len(L),9,replace=False,p=w/w.sum()); ort=np.mean([L[i][3] for i in sec],0)
for i in sec:
    h,P,E,c=L[i]; a=r.random()*6.28; R=np.array([[np.cos(a),-np.sin(a),0],[np.sin(a),np.cos(a),0],[0,0,1]]); b=r.uniform(.3,.52)/h; P=(P-P[0])@R.T*b; P[:,:2]=P[:,:2].clip(-.3,.3); j=np.r_[(lambda x:np.array([np.cos(x[0]),np.sin(x[0])])*np.sqrt(x[1])*.3)((r.random()*6.28,r.random())),0]; x=r.random(); q=len(W); d0=R@E[1][0]
    n=np.cross(d0,[0,0,1]); en=np.clip(max(e[1] for e in E)*b,.007,.012)
    for s,p in enumerate(P):
        for g in((-1,1) if s<3 else (0,)): y=p+j+d0*g*en*(1,.95,.6,0)[s]; W.append([y[0],y[2],-y[1]]); N.append([n[0],n[2],-n[1]]); U.append([x,(0,.36,.72,1)[s]]); C.append(np.r_[(c/ort*.8).clip(.3,1),0])
    F+=[[q,q+1,q+3],[q,q+3,q+2],[q+2,q+3,q+5],[q+2,q+5,q+4],[q+4,q+5,q+6]]; F2+=[[q,q+1,q+5],[q,q+5,q+4],[q+4,q+5,q+6]]
g0=np.array([.06,0,-.05]); H_=.36 # bitta gul: poya va to'rt gulbarg (uv.x 2 poya, 3 gulbarg); qaysi tupda ochilishini shader tanlaydi
def gq(p,n,x,y): W.append(p); N.append(n); U.append([x,y]); C.append([.6,.6,.6,0]); return len(W)-1
t=[gq(g0-[.004,0,0],[0,1,0],2,0),gq(g0+[.004,0,0],[0,1,0],2,0),gq(g0+[0,H_,0],[0,1,0],2,.9)]; F.append(t); F2.append(t)
yo=lambda a:np.array([np.cos(a),0,np.sin(a)]); c_=gq(g0+[0,H_,0],[0,1,0],3,.86); chet=[gq(g0+[0,H_+.026,0]+yo(k*np.pi/2)*.027,yo(k*np.pi/2)+[0,.5,0],3,.93) for k in range(4)]; uchi=[gq(g0+[0,H_+.058,0]+yo((k+.5)*np.pi/2)*.014,yo((k+.5)*np.pi/2)+[0,.5,0],3,1) for k in range(4)] # nuqtalar umumiy: o't shaderi og'ir, har nuqta qimmat
for k in range(4): F+=[[c_,chet[k],chet[k-3]],[chet[k-3],chet[k],uchi[k]]]
F2+=[[c_,chet[0],chet[2]],[chet[2],chet[0],uchi[0]]]
for nom,F in(('ot',F),('ot_uzoq',F2)): yoz(nom,(np.array(W),np.array(N),np.array(U),np.array(F),np.zeros(len(W)),np.array(C)))
