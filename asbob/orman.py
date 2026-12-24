"""Shimol o'rmoni: 7 qoraqarag'ay, 8 qarag'ay, 9 qayin -> model/daraxt{7,8,9}{,_uzoq}.glb, rasm/orman.png (chapda shox va po'stloq, o'ngda uzoq surati).
Modellar "treeit" (CC-BY, litsenziya.txt). python3 asbob/orman.py <vaqtinchalik papka>"""
import sys,numpy as np
from PIL import Image
from scipy.ndimage import gaussian_filter as gf
from jangchi import MANBA,yukla,yoz,soddala
MANBA.update(d7='3f39aa54',d8='d45218a3',d9='aa842dff'); r=np.random.default_rng(3); T=Image.new('RGBA',(2048,1024)); D={}
JOY=((0,0),(512,0),(0,512)); PO=((1024,0),(1024,341),(1024,682)); TO=((512,512,1300,300),(768,512,900,420),(512,768,1500,340)) # shox, uzoq, po'stloq (x,y,barg soni,tana soni)
for j in range(3):
    P=[]; X0,Y0=JOY[j]; bx,by,nb,nt=TO[j]
    for v,N,u,f,m in yukla(f'd{7+j}'):
        barg=m.name=='Tree_1Mat'; im=m.baseColorTexture.convert('RGBA'); v,N,u=(np.asarray(a,float) for a in(v,N,u)); f=np.asarray(f)
        q=soddala((v,N,u,f,np.zeros(len(v)),np.zeros((len(v),4))),nb if barg else nt); v,N,u,f=q[:4]
        if barg: T.paste(im.resize((508,508),Image.LANCZOS),(X0+2,Y0+2)); u=np.c_[u[:,0],1-u[:,1]].clip(.004,.996); u=(np.array([X0+2,Y0+2])+u*508)/[2048,1024]
        else: # tananing takror naqshi atlasga yig'iladi
            T.paste(im.convert('RGB').resize((256,256),Image.LANCZOS),(bx,by)); v,N,u=v[f].reshape(-1,3),N[f].reshape(-1,3),u[f]; u=u-np.floor(u.mean(1,keepdims=True)); u=(np.array([bx,by])+u.reshape(-1,2).clip(.02,.98)*256)/[2048,1024]; f=np.arange(len(v)).reshape(-1,3)
        P.append((v,N,u,f))
    k=np.cumsum([0]+[len(p[0]) for p in P[:-1]]); v,N,u=(np.vstack([p[i] for p in P]) for i in range(3)); f=np.vstack([p[3]+o for p,o in zip(P,k)]); b=min(p[0][:,1].min() for p in P); v=(v-[0,b,0])/(v[:,1].max()-b);
    v[:,1]-=(.95,.25,0)[j]*np.hypot(v[:,0],v[:,2])**2 # shoxlar og'irligidan egiladi
    D[j]=(v,N,u,f); print(7+j,len(f),np.abs(v[:,[0,2]]).max())
a=np.asarray(T,float)/255
def dyoz(nom,v,N,u,f,uz=0): # normallar tojdan tashqariga: yumshoq yorug'lik
    N=np.asarray(N,float)*.3+np.array([0,.5,0])+(v-[0,.45,0])*[1.6,.6,1.6]; N/=np.linalg.norm(N,axis=1,keepdims=True); R=np.hypot(v[:,0],v[:,2]); w=np.repeat(np.clip(.52+R[:,None]*2.2,0,1) if not uz else np.ones((len(v),1)),4,1); yoz(nom,(v,N,u,f,np.zeros(len(v)),w))
for j,(v,N,u,f) in D.items():
    P=v[f]; ar=np.linalg.norm(np.cross(P[:,1]-P[:,0],P[:,2]-P[:,0]),axis=1); q=r.choice(len(f),5000000,p=ar/ar.sum()); b=r.random((len(q),2)); s=np.sqrt(b[:,0]); w=np.c_[1-s,s*(1-b[:,1]),s*b[:,1]][...,None]; p=(P[q]*w).sum(1); t=(u[f][q]*w).sum(1); X0,Y0=PO[j]; G=[]
    c=a[(t[:,1]*1023).astype(int),(t[:,0]*2047).astype(int)]; k=c[:,3]>.5; p,c=p[k],c[k]; p[:,1]-=np.where(np.hypot(p[:,0],p[:,2])>.03,r.random(len(p))*(.035,.02,.01)[j],0); p[:,1]=p[:,1].clip(0,1); en=np.abs(v[:,[0,2]]).max()*2.02; Wd,Hd=341,340
    for e in(0,1): # ikki tomondan ikki surat
        x=((p[:,2*e]*(1 if e==0 else 1)/en+.5)*(Wd-1)).astype(int); y=((1-p[:,1])*(Hd-1)).astype(int); z=p[:,2 if e==0 else 0]*(1 if e==0 else -1); o=np.argsort(z); im=np.zeros((Hd,Wd,4)); im[y[o],x[o]]=c[o]; im[...,:3]*=.8; ox=X0+e*342; T.paste(Image.fromarray((im*255).astype('u1')),(ox,Y0)); h=en/2
        V=np.array([[-h,0,0],[h,0,0],[h,1,0],[-h,1,0]]) if e==0 else np.array([[0,0,-h],[0,0,h],[0,1,h],[0,1,-h]])
        G.append((V,np.tile([0,0,1.],(4,1)),np.array([[ox+2,Y0+338],[ox+339,Y0+338],[ox+339,Y0+2],[ox+2,Y0+2]])/[2048,1024],np.array([[0,1,2],[0,2,3]])+4*e))
    dyoz(f'daraxt{7+j}',v,N,u,f); dyoz(f'daraxt{7+j}_uzoq',*(np.vstack(x) for x in zip(*G)),uz=1)
a=np.asarray(T,float); op=a[...,3:]/255; o=a[...,:3]*op; b=np.dstack([gf(o[...,k],10) for k in range(3)])/np.maximum(gf(op[...,0],10),1e-3)[...,None]; a[...,:3]=np.where(op>.5,a[...,:3],b.clip(0,255)); Image.fromarray(a.astype('u1')).save('rasm/orman.png')
