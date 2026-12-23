"""Xurmo daraxti: barg va uzoq surati rasm/daraxt.png ning bo'sh burchagiga (1536,512) chiziladi, model/daraxt3{,_uzoq}.glb.
python3 asbob/palma.py <vaqtinchalik papka>   (qala.py dan keyin)"""
import sys,numpy as np
from PIL import Image,ImageDraw
from scipy.ndimage import gaussian_filter as gf
sys.argv=[sys.argv[0],sys.argv[1]]; from jangchi import yoz
r=np.random.default_rng(8); T=Image.open('rasm/daraxt.png').convert('RGBA'); T.paste((0,0,0,0),(1536,512,2048,1024))
# barg: 160x512, asosi pastda
b=Image.new('RGBA',(640,2048)); D=ImageDraw.Draw(b)
for i in range(118):
    t=i/118; y=1990-t*1880; L=(60+250*np.sin(np.pi*min(1,t*1.02+.06))**.6)*(1 if t>.08 else .35)
    for q in(-1,1):
        g=r.uniform(.8,1.15); c=tuple(int(v*g) for v in(92,112,58)); e=(320+q*L*r.uniform(.9,1.05),y-L*r.uniform(.55,.8)); m=((320+e[0])/2+q*8,(y+e[1])/2-10)
        D.polygon([(320,y-7),m,e,(m[0]-q*4,m[1]+17),(320,y+9)],fill=c+(255,))
D.line([(320,2047),(320,130)],fill=(138,122,74,255),width=15); T.paste(b.resize((160,512),Image.LANCZOS),(1536,512))
V,N,U,F=[],[],[],[]
def qosh(v,n,u,f): F.append(np.array(f)+sum(map(len,V))); V.append(np.array(v,float)); N.append(np.array(n,float)); U.append(np.array(u,float))
uv=lambda x,y:[x/2048,y/1024]
k=8; h=.74; o=lambda t:np.array([.05*t*t,t*h,.02*t]) # tana: yengil egik
v,n,u=[],[],[]
for j in range(6):
    t=j/5; R=.027*(1.35-.45*t if j else 1.7)
    for i in range(k+1): a=i/k*2*np.pi; d=np.array([np.cos(a),0,np.sin(a)]); v.append(o(t)+d*R); n.append(d); u.append(uv(520+i/k*240,8+t*500))
qosh(v,n,u,[q for j in range(5) for i in range(k) for q in([j*(k+1)+i,(j+1)*(k+1)+i,j*(k+1)+i+1],[j*(k+1)+i+1,(j+1)*(k+1)+i,(j+1)*(k+1)+i+1])])
for i in range(34): # barglar: tepadagilari tik, pastdagilari osilgan
    a=i*2.399; q=i/33; bur=1.25-1.75*q; L=.36*r.uniform(.88,1.1); d=np.array([np.cos(a),0,np.sin(a)]); yon=np.array([-d[2],0,d[0]]); p=o(1.); v,n,u=[],[],[]
    for j in range(6):
        t=j/5; e=bur-1.35*t*t; up=np.array([0,1,0])*np.cos(e)-d*np.sin(e); w=.062
        for s in(-1,0,1): v.append(p+yon*s*w-up*abs(s)*.022); n.append(up+yon*s*.4); u.append(uv(1536+80+s*78,1020-t*504))
        p=p+(d*np.cos(e)+np.array([0,1,0])*np.sin(e))*L/5
    qosh(v,n,u,[x for j in range(5) for s in(0,1) for x in([j*3+s,j*3+s+1,j*3+3+s],[j*3+s+1,j*3+4+s,j*3+3+s])])
V,N,U,F=map(np.vstack,(V,N,U,F)); m=V[:,1].max(); V/=m; print('xurmo',len(F),V.min(0).round(2),V.max(0).round(2))
# uzoq surati 340x510
a=np.asarray(T,float)/255; P=V[F]; ar=np.linalg.norm(np.cross(P[:,1]-P[:,0],P[:,2]-P[:,0]),axis=1); q=r.choice(len(F),3000000,p=ar/ar.sum()); b=r.random((len(q),2)); s=np.sqrt(b[:,0]); w=np.c_[1-s,s*(1-b[:,1]),s*b[:,1]]
p=(P[q]*w[...,None]).sum(1); t=(U[F][q]*w[...,None]).sum(1); c=a[(t[:,1]*1023).astype(int),(t[:,0]*2047).astype(int)]; j=c[:,3]>.5; p,c=p[j],c[j]; en=np.abs(V[:,[0,2]]).max()*2; im=np.zeros((510,340,4)); z=np.argsort(p[:,2]); im[((1-p[z,1])*509).astype(int),((p[z,0]/en+.5)*339).astype(int)]=c[z]; T.paste(Image.fromarray((im*255).astype('u1')),(1704,513))
a=np.array(T,float); s=np.s_[512:,1536:]; q=a[s]; op=q[...,3:]/255; o_=q[...,:3]*op; g=np.dstack([gf(o_[...,i],10) for i in range(3)])/np.maximum(gf(op[...,0],10),1e-3)[...,None]; q[...,:3]=np.where(op>.5,q[...,:3],g.clip(0,255)); Image.fromarray(a.astype('u1')).save('rasm/daraxt.png')
def dyoz(nom,v,N,u,f): N=N*.45+np.array([0,.6,0])+(v-[0,.55,0])*.8; N/=np.linalg.norm(N,axis=1,keepdims=True); w=np.repeat(np.clip(.55+v[:,1:2]*.5,0,1),4,1); yoz(nom,(v,N,u,f,np.zeros(len(v)),w))
dyoz('daraxt3',V,N,U,F); G=[]
for i,q in enumerate((0,np.pi/2)): c,s=np.cos(q)*en/2,np.sin(q)*en/2; G.append((np.array([[-c,0,-s],[c,0,s],[c,1,s],[-c,1,-s]]),np.tile([-np.sin(q),0,np.cos(q)],(4,1)),np.array([uv(1706,1021),uv(2042,1021),uv(2042,515),uv(1706,515)]),np.array([[0,1,2],[0,2,3]])+i*4))
dyoz('daraxt3_uzoq',*(np.vstack(x) for x in zip(*G)))
