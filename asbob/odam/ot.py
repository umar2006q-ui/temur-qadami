"""Rasmdagi ot (yon, old, orqa ko'rinish) -> 3D. Hisob yon rasm nuqtalarida: x orqaga, y pastga, z yonga (otning chapi +)."""
import sys; S0='/tmp/claude-0/s/075580576344/scratchpad/'; sys.path[:0]=[S0+'tn',S0+'od',S0+'g3']
from yig import *
import cv2,os,subprocess
from scipy.interpolate import PchipInterpolator as PC
from scipy.ndimage import distance_transform_edt,gaussian_filter
from mathutils.bvhtree import BVHTree
W0=S0+'od/'; m=.00236; rn=np.random.default_rng(5); boshla(); ss=lambda a,b,v:np.clip((v-a)/(b-a),0,1)
M_=lambda p:np.c_[p[:,2]*m,(p[:,0]-750)*m,(950-p[:,1])*m]; IM_=lambda q:np.c_[q[:,1]/m+750,950-q[:,2]/m,q[:,0]/m]
VV=[];FF=[];c0=0
def ber(R):
    global c0
    v,f=panjara(R); VV.append(v); FF.append(f+c0); c0+=len(v)
def kesim(L,n=2.15,k=40,nn=48): # L: (x_yuqori,y_yuqori,x_past,y_past,yarim en)
    L=np.array(L,float); s=np.r_[0,np.cumsum(np.linalg.norm(np.diff((L[:,:2]+L[:,2:4])/2,axis=0),axis=1)+.01)]; Q=PC(s,L)(np.linspace(0,s[-1],k)); a=np.linspace(0,2*np.pi,nn+1); se=lambda v:np.sign(v)*np.abs(v)**(2/n); C,Sn=se(np.cos(a)),se(np.sin(a)); c=(Q[:,:2]+Q[:,2:4])/2; h=(Q[:,:2]-Q[:,2:4])/2; R=np.stack([c[:,:1]+h[:,:1]*C,c[:,1:]+h[:,1:]*C,Q[:,4:]*Sn],-1); e=lambda r:np.repeat(r.mean(0)[None],len(r),0)[None]+(r-r.mean(0))[None]*1e-3; ber(np.concatenate([e(R[0]),R,e(R[-1])]))
TA=[(505,395,445,20),(515,358,492,46),(540,318,532,74),(570,300,560,90),(620,285,578,101),(700,280,582,106),(800,292,580,112),(880,293,570,112),(940,286,552,108),(1000,283,545,104),(1050,291,560,102),(1100,320,570,88),(1130,357,540,66),(1147,410,490,34)]
kesim([(x,a,x,b,w) for x,a,b,w in TA],k=60,nn=64)
kesim([(720,287,520,470,84),(712,283,502,400,76),(690,262,500,350,62),(655,215,500,300,50),(618,165,498,262,42),(570,118,491,236,37),(515,90,482,216,34),(500,92,480,200,26)])
kesim([(520,100,505,215,28),(490,88,503,238,38),(445,98,488,252,50),(425,135,470,264,52),(407,175,447,268,45),(392,207,430,273,36),(375,238,421,286,31),(362,262,418,301,32),(358,285,407,309,26),(364,300,392,311,13)],n=2.3)
dxf=lambda y:-38*ss(560,900,y); dxh=lambda y:-93*ss(480,900,y)
def oyoq(r,z,yon,dx):
    r=np.array(r,float); z=np.array(z,float); y=np.unique(np.r_[np.arange(r[0,0],r[-1,0],6),r[:,0]]); X=PC(r[:,0],r[:,1:])(y); Z=PC(z[:,0],z[:,1:])(y); a=np.linspace(0,2*np.pi,41); se=lambda v:np.sign(v)*np.abs(v)**(2/2.2); R=np.stack([X.mean(1)[:,None]+(dx(y) if yon<0 else 0*y)[:,None]+(X[:,1]-X[:,0])[:,None]/2*se(np.cos(a)),np.repeat(y[:,None],41,1),yon*(Z[:,:1]+Z[:,1:]*se(np.sin(a)))],-1); e=lambda r:np.repeat(r.mean(0)[None],len(r),0)[None]+(r-r.mean(0))[None]*1e-3; ber(np.concatenate([e(R[0]),R,e(R[-1])]))
OF=([(500,585,705),(540,600,692),(600,612,682),(650,620,678),(700,628,680),(740,630,682),(780,637,676),(830,640,680),(870,643,682),(895,632,676),(908,618,673),(948,605,667)],[(500,55,42),(540,58,38),(600,58,32),(650,54,27),(700,48,25),(740,48,23),(780,46,16),(830,46,16),(870,46,18),(895,47,20),(910,50,25),(948,51,29)])
OH=([(420,985,1146),(480,990,1147),(540,1015,1136),(600,1048,1119),(650,1072,1128),(690,1085,1143),(730,1093,1140),(780,1098,1136),(830,1098,1132),(860,1095,1130),(890,1082,1122),(910,1068,1118),(948,1053,1112)],[(420,46,46),(480,50,48),(540,55,42),(600,59,33),(650,60,26),(690,60,22),(730,59,20),(780,58,17),(830,57,17),(860,57,18),(890,58,20),(910,60,24),(948,62,28)])
for s in(1,-1): oyoq(*OF,s,dxf); oyoq(*OH,s,dxh)
for s in(1,-1): # quloq
    t=np.linspace(0,1,14); c=np.array([482,104,33*s])+(np.array([465,45,42*s])-np.array([482,104,33*s]))*t[:,None]; r=np.interp(t,[0,.3,.6,.9,1],[13,15,12,4,.3]); a=np.linspace(0,2*np.pi,21); ber(np.stack([c[:,:1]+np.cos(a)*r[:,None],c[:,1:2]+0*a,c[:,2:]+np.sin(a)*r[:,None]*.62],-1)); v_=VV.pop(); R=v_.reshape(14,21,3); FF.pop(); c0-=len(v_); e=lambda r:r.mean(0)[None,None]+(r-r.mean(0))[None]*1e-3; ber(np.concatenate([e(R[0]),R,e(R[-1])]))
o=obj('tana',M_(np.concatenate(VV)),np.concatenate(FF),mat('t')); bpy.context.view_layer.objects.active=o
g=o.modifiers.new('r','REMESH'); g.mode='VOXEL'; g.voxel_size=.0095; g=o.modifiers.new('s','CORRECTIVE_SMOOTH') if 0 else o.modifiers.new('s','SMOOTH'); g.factor=.5; g.iterations=5; g=o.modifiers.new('d','DECIMATE'); g.ratio=.45; qolla(o); p,n,f=olish(o)
if (n*(p-p.mean(0))).sum()<0: o.data.flip_normals()
o.select_set(True); bpy.ops.object.mode_set(mode='EDIT'); bpy.ops.mesh.select_all(action='SELECT'); bpy.ops.uv.smart_project(angle_limit=1.25,island_margin=.003); bpy.ops.object.mode_set(mode='OBJECT'); p,n,f=olish(o); me=o.data; print('tana',len(p),len(f)); q=IM_(p); N=np.c_[n[:,1],-n[:,2],n[:,0]]
# --- uch ko'rinish rasmi: anjom olib tashlanadi, chetlari cho'ziladi
I4=cv2.imread(S0+'g3/ot_4x.png'); I2=cv2.resize(I4,None,fx=.5,fy=.5,interpolation=cv2.INTER_AREA); from niqob import niqob
I1=cv2.imread('/home/user/namuna/ot.png'); nq=np.zeros(I1.shape[:2],'u1')
for a,b in((0,320),(340,1236),(1236,1536)): nq[:,a:b]=niqob(I1[:,a:b])
def tozala(a,b,poly,ek=1): # a..b ustunlar, poly - olinadigan joylar
    im=I1[:,a:b].copy(); k=cv2.erode(nq[:,a:b],np.ones((5,5))); y=np.zeros_like(k)
    for P in poly: cv2.fillPoly(y,[np.array([(x-a,yy) for x,yy in P],'i4')],1)
    kf=im.astype('f'); lm_=kf.mean(2); kr=((kf.max(2)-kf.min(2)<17)&(lm_>66)&(lm_<160)).astype('u1'); kr[720:]=0; kr[:300]=0; kr=cv2.dilate(cv2.morphologyEx(kr,cv2.MORPH_OPEN,np.ones((4,4))),np.ones((7,7))); y=y|kr; k1=k&(1-y); f=im.astype('f'); w=k1.astype('f'); out=np.zeros_like(f); tot=np.zeros(k.shape,'f')
    for s_ in(4,9,20,45): c=cv2.GaussianBlur(f*w[...,None],(0,0),s_); d=cv2.GaussianBlur(w,(0,0),s_); r=c/(d[...,None]+1e-4); u=np.clip(1-tot,0,1)*np.clip(d*3,0,1); out+=r*u[...,None]; tot+=u
    out/=tot[...,None]+1e-4; far=tot<.05; _,(iy,ix)=distance_transform_edt(far,return_indices=True); out=out[iy,ix]; g=rn.normal(0,1,f.shape[:2]).astype('f'); g=cv2.GaussianBlur(g,(0,0),sigmaX=1.6,sigmaY=.8)*9; out+=g[...,None]
    I=I2[:,a*2:b*2].astype('f'); K2=cv2.GaussianBlur(cv2.erode(cv2.resize(k1,None,fx=2,fy=2,interpolation=cv2.INTER_NEAREST),np.ones((5,5))).astype('f'),(0,0),1.6)[...,None]; O=cv2.resize(out,None,fx=2,fy=2); return O*(1-K2)+I*K2
B=lambda x0,y0,x1,y1:[(x0,y0),(x1,y0),(x1,y1),(x0,y1)]
YON=tozala(340,1236,[[(683,275),(700,235),(770,200),(960,225),(965,275),(1100,298),(1100,345),(1045,480),(680,480)],[(690,268),(712,300),(560,425),(540,455),(490,450),(490,405),(560,392)],B(484,440,528,560),B(545,410,568,492),B(652,335,680,408),B(664,425,702,528),B(818,470,838,552),B(878,470,900,552),B(1018,462,1048,556),B(750,470,822,580),B(715,470,770,596),B(440,360,500,500),[(1096,318),(1236,318),(1236,880),(1122,880),(1122,560),(1146,480),(1126,380)],[(415,275),(432,275),(480,390),(455,395)]])
OLD=tozala(0,320,[[(60,320),(92,335),(130,395),(195,395),(235,335),(300,300),(320,600),(262,600),(255,480),(180,560),(140,560),(70,480),(60,600),(0,600),(0,300)]])
ORQ=tozala(1236,1536,[[(1236,230),(1536,230),(1536,600),(1498,600),(1490,480),(1440,340),(1384,322),(1320,345),(1275,480),(1268,600),(1236,600)],B(1334,300,1432,920)])
smp=lambda I,x,y:cv2.remap(I.astype('f'),(x*2+.5).astype('f').reshape(-1,1),(y*2+.5).astype('f').reshape(-1,1),cv2.INTER_LINEAR,borderMode=cv2.BORDER_REPLICATE).reshape(len(x),-1)
def rang(P,N): # fazodagi nuqta rangi
    x,y,z=P.T; dx=np.where(z<0,np.where(x+30<840,dxf(y),dxh(y)),0); xs=x-dx; yy_=np.clip(y,540,947); old_=x+30<840; cx=np.where(old_,PC([r[0] for r in OF[0]],[(r[1]+r[2])/2 for r in OF[0]])(yy_),PC([r[0] for r in OH[0]],[(r[1]+r[2])/2 for r in OH[0]])(yy_)); xs=np.where(y>560,cx+(xs-cx)*(1-.22*ss(560,640,y)),xs); c1=smp(YON,xs-340,y); c2=smp(OLD,160+z,y); c3=smp(ORQ,1383-z-1236,y); bosh_=(x<470)&(y<330); w2=np.where(bosh_,ss(.45,.80,-N[:,0]),ss(.70,.95,-N[:,0])*(y<560)); w3=ss(.72,.95,N[:,0])*(x>1050)*ss(560,440,y); return c1*(1-w2-w3)[:,None]+c2*w2[:,None]+c3*w3[:,None]
# --- pishirish
TS=2048; li=np.zeros(len(me.loops),int); me.loops.foreach_get('vertex_index',li); uv=np.zeros(len(li)*2); me.uv_layers[0].data.foreach_get('uv',uv); uv=uv.reshape(-1,2)*TS; me.calc_loop_triangles(); T=np.zeros(len(me.loop_triangles)*3,int); me.loop_triangles.foreach_get('loops',T); T=T.reshape(-1,3); tid=np.full((TS,TS),-1,'i4')
tm=np.zeros((TS,TS),'i4'); [cv2.fillConvexPoly(tm,(t*16).round().astype('i4'),i+1,shift=4) for i,t in enumerate(uv[T])]; Y,X=np.nonzero(tm); i=tm[Y,X]-1; A,B_,C=uv[T[i]].transpose(1,0,2); P=np.c_[X,Y].astype(float); d=(B_-A)[:,0]*(C-A)[:,1]-(B_-A)[:,1]*(C-A)[:,0]; d=np.where(np.abs(d)<1e-9,1e-9,d); u=((P-A)[:,0]*(C-A)[:,1]-(P-A)[:,1]*(C-A)[:,0])/d; v=((B_-A)[:,0]*(P-A)[:,1]-(B_-A)[:,1]*(P-A)[:,0])/d; u,v=u.clip(-.2,1.2),v.clip(-.2,1.2); w=np.c_[1-u-v,u,v]; vi=li[T[i]]; Pq=(q[vi]*w[...,None]).sum(1); Nq=(N[vi]*w[...,None]).sum(1); Nq/=np.linalg.norm(Nq,axis=1,keepdims=True)+1e-9
tex=np.zeros((TS,TS,3),'f'); tex[Y,X]=np.concatenate([rang(Pq[a:a+30000],Nq[a:a+30000]) for a in range(0,len(Pq),30000)]); _,(iy,ix)=distance_transform_edt(tm==0,return_indices=True); tex=tex[iy,ix]; L=tex.mean(2); h=L-cv2.GaussianBlur(L,(0,0),8); gx,gy=cv2.Sobel(h,cv2.CV_32F,1,0),cv2.Sobel(h,cv2.CV_32F,0,1); nn_=np.stack([-gx/260,-gy/260,np.ones_like(gx)],-1); nn_/=np.linalg.norm(nn_,axis=2,keepdims=True); os.makedirs(W0+'t',exist_ok=True)
gold=lambda t:(ss(.18,.34,(t[...,2]-t[...,0])/255)*ss(.42,.62,t[...,2]/255)*ss(.60,.72,t[...,1]/(t[...,2]+1))); g_=cv2.GaussianBlur(gold(tex).astype('f'),(0,0),1); orm=np.dstack([g_*200,135-g_*50,np.full_like(g_,255)])
cv2.imwrite(W0+'t/ot_r.jpg',tex.clip(0,255)[::-1],[1,88]); cv2.imwrite(W0+'t/ot_n.jpg',(nn_[...,::-1]*127.5+127.5)[::-1],[1,80]); cv2.imwrite(W0+'t/ot_o.jpg',orm[::-1],[1,80])
me.materials.clear(); me.materials.append(mat('ottana',im=W0+'t/ot_r.jpg',nor=W0+'t/ot_n.jpg',orm=W0+'t/ot_o.jpg'))
# --- anjom: rasmning o'zidan tekstura
CX,CY,CW,CH=345,195,765,410; A1=I2[CY*2:(CY+CH)*2,CX*2:(CX+CW)*2]; A2=I2[320*2:570*2,20*2:300*2]; AH=A1.shape[0]+A2.shape[0]+24; AW=A1.shape[1]; AT=np.full((AH,AW,3),40,'f'); AT[:A1.shape[0]]=A1; AT[A1.shape[0]+4:A1.shape[0]+4+A2.shape[0],:A2.shape[1]]=A2; AT[-16:,:40]=(22,16,14); AT[-16:,40:80]=(12,8,8)
L=AT.mean(2); h=L-cv2.GaussianBlur(L,(0,0),8); gx,gy=cv2.Sobel(cv2.GaussianBlur(h,(0,0),.8),cv2.CV_32F,1,0),cv2.Sobel(cv2.GaussianBlur(h,(0,0),.8),cv2.CV_32F,0,1); nn_=np.stack([-gx/150,gy/150,np.ones_like(gx)],-1); nn_/=np.linalg.norm(nn_,axis=2,keepdims=True); g_=cv2.GaussianBlur(gold(AT).astype('f'),(0,0),1); cv2.imwrite(W0+'t/ota_r.jpg',AT,[1,90]); cv2.imwrite(W0+'t/ota_n.jpg',nn_[...,::-1]*127.5+127.5,[1,82]); cv2.imwrite(W0+'t/ota_o.jpg',np.dstack([g_*225,190-g_*100,np.full_like(g_,255)]),[1,82])
ys_=lambda x,y:np.stack([((x-CX)*2).clip(2,AW-3)/AW,1-((y-CY)*2).clip(2,A1.shape[0]-3)/AH],-1); yo_=lambda z,y:np.stack([((160+z-20)*2).clip(2,A2.shape[1]-3)/AW,1-(A1.shape[0]+4+((y-320)*2).clip(2,A2.shape[0]-3))/AH],-1); tim=lambda sh,k=0:np.broadcast_to(np.array([(20+40*k)/AW,8/AH]),sh+(2,))
AV=[];AF=[];AU=[];ac=0
def anj(R,U,och=0):
    global ac
    v,f=panjara(R); t=v[f]; nn=np.cross(M_(t[:,1])-M_(t[:,0]),M_(t[:,2])-M_(t[:,0])); AV.append(v); AF.append(f+ac); AU.append(np.asarray(U).reshape(-1,2)); ac+=len(v)
bv=BVHTree.FromPolygons([tuple(a) for a in q],[list(a) for a in f])
def yarim(x,y,zd=300): # shu balandlikda tananing yarim eni
    r=bv.ray_cast(Vector((x,y,zd)),Vector((0,0,-1))); return r[0][2] if r[0] else 0.
def yoy(xs,top,bot,prof,ty0,ty1,zam=5,na=49,kat=None): # egar/yopinchiq: ikki yonga osilgan yoy; ty - rasmdagi etak va yuqori
    R=[];U=[]
    for x in xs:
        yt,yb=top(x),bot(x); Yy=np.r_[yt,yt+(yb-yt)*np.linspace(0,1,24)[1:]**1.7]; Z=np.array([0]+[max(prof(x,y),yarim(x,y)+zam) for y in Yy[1:]]); Z=np.maximum.accumulate(Z); Z[1:]=gaussian_filter(Z[1:],1.2,mode='nearest'); s=np.r_[0,np.cumsum(np.hypot(np.diff(Z),np.diff(Yy)))]; a=np.linspace(0,s[-1],na//2+1); y=np.interp(a,s,Yy); z=np.interp(a,s,Z); ty=ty1(x)-(s[-1]-a)/s[-1]*(ty1(x)-ty0(x)); 
        y_=np.r_[y[-1]+1.5,y[::-1],y[1:],y[-1]+1.5]; z_=np.r_[-z[-1]+4,-z[::-1],z[1:],z[-1]-4]; t_=np.r_[ty[-1]-1,ty[::-1],ty[1:],ty[-1]-1]; R.append(np.stack([0*y_+x,y_,z_],1)); U.append(ys_(0*t_+x,t_))
    R=np.array(R); U=np.array(U); anj(R,U)
f1=lambda *a:PC(*np.array(a,float).T); 
tp=lambda x:np.interp(x,[r[0] for r in TA],[r[1] for r in TA])
bo=f1((690,462),(720,468),(850,473),(1000,470),(1040,468),(1062,440),(1085,385),(1100,335)); hem=lambda x,y:np.interp(y,[285,300,350,400,450,500],[8,55,98,122,136,143])
yoy(np.linspace(692,1098,64),lambda x:tp(x)-7,lambda x:float(bo(x)),hem,lambda x:np.interp(x,[692,770,960,1098],[292,330,290,300]),lambda x:float(bo(x))-1)
st=f1((704,262),(716,246),(735,240),(752,248),(766,268),(785,281),(815,285),(850,280),(885,265),(912,245),(930,234),(944,235),(950,252),(962,280)); sb=f1((704,300),(730,322),(770,332),(815,336),(870,340),(915,335),(945,315),(962,292)); 
def ep(x,y): t=float(st(x)); w=np.interp(x,[704,735,770,815,870,930,962],[22,34,50,60,62,58,44]); return np.interp(y-t,[0,3,10,25,50,80],[w*.3,w*.62,w*.90,w*1.1,w*1.45,w*1.75])
yoy(np.linspace(705,961,72),lambda x:float(st(x)),lambda x:float(sb(x)),ep,lambda x:float(st(x))+4,lambda x:float(sb(x))-2,zam=11)
def quv(L,U,n=14,yy=1.): # L: (x,y,z,r)
    L=np.array(L,float); s=np.r_[0,np.cumsum(np.linalg.norm(np.diff(L[:,:3],axis=0),axis=1)+.01)]; t=np.linspace(0,s[-1],max(int(s[-1]/6),5)); Q=PC(s,L)(t); c=Q[:,:3]; r=Q[:,3]; d=np.gradient(c,axis=0); d/=np.linalg.norm(d,axis=1,keepdims=True)+1e-9; u=np.cross(d,[0,0,1.]); k=np.linalg.norm(u,axis=1)<.1; u[k]=[1,0,0]; u/=np.linalg.norm(u,axis=1,keepdims=True); w=np.cross(u,d); a=np.linspace(0,2*np.pi,n+1); R=c[:,None]+np.cos(a)[None,:,None]*r[:,None,None]*u[:,None]+np.sin(a)[None,:,None]*r[:,None,None]*yy*w[:,None]; e=lambda r:r.mean(0)[None,None]+(r-r.mean(0))[None]*.02; R=np.concatenate([e(R[0]),R,e(R[-1])]); anj(R,U(R))
yU=lambda k=.8:(lambda R:ys_(R[...,0].mean(1)[:,None]+(R[...,0]-R[...,0].mean(1)[:,None])*k,R[...,1])); 
quv([(743,250,0,9),(743,238,0,9),(742,228,0,12),(742,217,0,14),(742,209,0,8)],yU()) # egar qoshi
yz=lambda x,y,qo=6:max(yarim(x,y),0)+qo
for s in(1,-1):
    bl=lambda x,y:max(hem(x,y),yz(x,y))
    for x,a,b,r in((828,476,542,8),(888,476,542,8),(1033,466,546,11),(682,434,520,12),(557,418,484,8),(666,340,402,9),(507,438,545,13),(469,425,490,12)):
        if x>680: z=[bl(x,a)+3]*4
        elif x in(469,): z=[14]*4
        elif x==507: z=[52,54,56,58]
        else: z=[yz(x,a+(b-a)*t,7) for t in(0,.3,.6,1)]
        quv([(x,a,s*z[0],r*.35),(x,a+(b-a)*.22,s*z[1],r*.75),(x,a+(b-a)*.5,s*z[2],r*.62),(x,b,s*z[3],r*1.05)],yU(.75),n=12)
    quv([(781,338,s*(ep(781,338)+4),11),(781,400,s*(hem(0,400)+6),11),(782,460,s*(hem(0,460)+6),11),(784,508,s*(hem(0,500)+4),9)],yU(),n=8,yy=.22) # uzangi qayishi
    quv([(806,322,s*(hem(0,340)+9),10),(806,380,s*(hem(0,380)+8),12),(806,432,s*(hem(0,432)+7),8)],yU(),n=8,yy=.25)
    zz=s*(hem(0,500)+5); uz=[(784,505),(776,512),(765,545),(757,566),(768,571),(805,571),(816,566),(806,540),(794,512),(784,505)]; quv([(a,b,zz,3.6) for a,b in uz],lambda R:ys_(0*R[...,0]+764+3*np.sin(np.arange(R.shape[1]))[None],0*R[...,1]+552),n=8)
    g=[(746,468,s*(yz(746,468,3)),13)]+[(746,y,s*yz(746,y,2),13) for y in(500,530,555,572)]+[(746,584,0,13)]; quv(g,lambda R:tim(R.shape[:2]),n=8,yy=.18)
    # yugan tizgini
    quv([(430,262,s*36,4),(436,300,s*34,4.5),(452,360,s*26,4.5),(474,402,s*22,4.5),(500,415,s*40,4.5),(540,398,s*92,4.5),(620,330,s*100,4),(705,262,s*40,3.5)],lambda R:tim(R.shape[:2]),n=8,yy=.35); quv([(425,263,s*37,3),(427,266,s*39,6),(430,269,s*37,3)],yU(),n=12)
    # ko'krak qayishi yon tomoni
    def tasma(C,en,Uf):
        C=np.array(C,float); s_=np.r_[0,np.cumsum(np.linalg.norm(np.diff(C,axis=0),axis=1))]; D=PC(s_,C)(np.linspace(0,s_[-1],40)); R=[]
        for i_,c in enumerate(D):
            d=D[min(i_+1,39)]-D[max(i_-1,0)]; d/=np.linalg.norm(d); nr=np.array([(c[0]-640)/230. if c[0]<600 else 0,0,np.sign(c[2]) if abs(c[2])>1 else 0]); nr=nr/(np.linalg.norm(nr)+1e-9); w_=np.cross(d,nr); w_/=np.linalg.norm(w_); w_*=np.sign(w_[1]) or 1; r_=[]
            for t in(-1,-1,-.5,0,.5,1,1):
                b_=c+w_*en*t; h_=bv.ray_cast(Vector(b_+nr*90),Vector(-nr)); r_.append(np.array(h_[0])+nr*(5 if h_[0] else 0) if h_[0] else b_)
            r_=np.array(r_); r_[0]-=nr*5; r_[-1]-=nr*5; R.append(r_)
        R=np.array(R); R[:,1:-1]=gaussian_filter(R[:,1:-1],(1.2,.5,0),mode='nearest'); anj(R,Uf(R,D))
    tasma([(700,290,60*s),(650,322,90*s),(600,360,97*s),(560,392,88*s),(528,413,72*s)],12,lambda R,D:ys_(R[...,0],np.interp(R[...,0],[500,528,560,600,650,700],[424,413,394,362,325,292])+np.array([-9,-9,-5,0,5,9,9])[None]))
if 1:
    s=1; tasma([(532,409,75),(516,421,55),(504,430,28),(499,434,0),(504,430,-28),(516,421,-55),(532,409,-75)],14,lambda R,D:yo_(D[:,2][:,None]*1.0+0*R[...,0],np.interp(np.abs(D[:,2]),[0,28,55,80],[425,418,396,360])[:,None]+np.array([-13,-13,-7,0,7,13,13])[None]))
    a=np.linspace(0,2*np.pi,33); R=np.array([np.stack([0*a+494-h_,430+np.sin(a)*r_,np.cos(a)*r_],1) for r_,h_ in((21,-4),(21,2),(17,4),(10,6),(.1,8))]); anj(R,yo_(R[...,2]*.95,425+(R[...,1]-430)*.95)); quv([(493,448,0,6),(490,470,0,13),(489,495,0,10),(489,505,0,7),(488,540,0,10)],lambda R:yo_(R[...,2]*.9,R[...,1]*1.),n=12,yy=.6)
ao=obj('anjom',M_(np.concatenate(AV)),np.concatenate(AF),mat('anjom',im=W0+'t/ota_r.jpg',nor=W0+'t/ota_n.jpg',orm=W0+'t/ota_o.jpg',ikki=True),uv=np.concatenate(AU))
# --- ko'z
for s in(1,-1):
    a=np.linspace(0,np.pi,12); b=np.linspace(0,2*np.pi,20); z0=yz(446,160,-6.0); R=np.stack([446+9*np.sin(a)[:,None]*np.cos(b),160+7.5*np.sin(a)[:,None]*np.sin(b),s*(z0+8*np.cos(a)[:,None]+0*b)],-1); v,ff=panjara(R); obj('otkoz',M_(v),ff,mat('otkoz',(.012,.006,.004),r=.06))
# --- yol va dum tolalari
import bosh; TP=[];TF=[];TC=[];tc=0
def tuk(P0,Y,en,c):
    global tc
    v,ff,cc=bosh.tola(M_(P0),M_(Y.reshape(-1,3)).reshape(Y.shape),en,c*.8,c*1.15,Y.shape[1]-1); TP.append(v);TF.append(ff+tc);TC.append(cc);tc+=len(v)
qr=lambda n_:np.array([.020,.016,.015])*rn.uniform(.5,1.9,(n_,1))
cr=np.array([(478,84),(505,88),(530,96),(560,112),(592,140),(622,172),(645,205),(665,238),(690,268),(708,280)],float); sc=np.r_[0,np.cumsum(np.linalg.norm(np.diff(cr,axis=0),axis=1))]; CR=PC(sc,cr)
n_=5200; t=rn.uniform(0,sc[-1],n_); s=np.where(rn.random(n_)<.5,1,-1); P0=np.c_[CR(t)+rn.normal(0,2,(n_,2)),rn.normal(0,3,n_)]; P0[:,1]+=3; l=rn.uniform(48,92,n_)*np.interp(t/sc[-1],[0,.1,.8,1],[.7,1,1,.6]); k=np.linspace(0,1,7); d=CR(t,1); d/=np.linalg.norm(d,axis=1,keepdims=True); Y=np.zeros((n_,7,3)); wv=rn.uniform(0,6,n_)
for j,k_ in enumerate(k):
    y=P0[:,1]+l*(k_-.12*np.sin(k_*np.pi)*1.6); x=P0[:,0]+l*k_*(.18+.12*np.sin(wv))+3*np.sin(wv+k_*4); w=np.array([yarim(a,b) if k_>0 else 0 for a,b in zip(x,y)]); Y[:,j]=np.c_[x,y,np.where(k_>0,s*(np.maximum(w,9*min(k_*4,1))+rn.uniform(2,7,n_)),P0[:,2])]
Y[:,2:-1]=(Y[:,1:-2]+2*Y[:,2:-1]+Y[:,3:])/4; tuk(P0,Y,rn.uniform(.0016,.0032,n_),qr(n_))
n_=620; P0=np.c_[rn.uniform(462,492,n_),rn.uniform(84,92,n_),rn.normal(0,12,n_)]; l=rn.uniform(28,58,n_); Y=np.stack([np.c_[P0[:,0]-l*(.10+.60*k_)-4*np.sin(k_*np.pi),P0[:,1]-5*np.sin(k_*np.pi)+l*k_**1.15*1.0,P0[:,2]*(1+k_*1.1)] for k_ in k],1); Y[:,:,0]=np.minimum(Y[:,:,0],np.interp(Y[:,:,1],[88,98,135,175],[475,441,421,403])); Y[:,0]=P0; tuk(P0,Y,rn.uniform(.0014,.0026,n_),qr(n_))
du=PC([0,1,2,3,4,5],np.array([(1118,338),(1160,356),(1184,420),(1188,560),(1182,700),(1172,830)],float)); n_=6500; t=rn.uniform(0,1.7,n_); a=rn.uniform(0,2*np.pi,n_); ra=np.sqrt(rn.random(n_)); P0=np.c_[du(t)+np.c_[np.cos(a)*ra*7,np.sin(a)*ra*4],np.sin(a)*ra*9]; e=rn.uniform(3.6,5.5,n_); k=np.linspace(0,1,9); Y=[]
for k_ in k: tt=t+(e-t)*k_; c=du(np.minimum(tt,5)); c[:,1]+=np.maximum(tt-5,0)*110; R=np.interp(tt,[0,1,2,3.4,4.6,5.5],[7,13,27,36,33,18])*np.clip(k_*2.5+.2,0,1); Y.append(np.c_[c[:,0]+np.cos(a)*ra*R*.95+2*np.sin(tt*5+a),c[:,1]+np.sin(a)*2,np.sin(a)*ra*R*1.25+2*np.cos(tt*4+a)])
Y=np.stack(Y,1); Y[:,0]=P0; tuk(P0,Y,rn.uniform(.0018,.0036,n_),qr(n_)); quv_=np.array([(1100,326),(1130,340),(1160,358),(1176,395)])
obj('tuk',np.concatenate(TP),np.concatenate(TF),mat('ottuk',r=.5,vc=True,ikki=True),C=np.concatenate(TC))
if os.environ.get('OYIN'): from xom import xom; xom(W0+'x/ot.npz'); sys.exit()
print('uchburchak',sum(len(f.vertices)-2 for o in bpy.data.objects if o.type=='MESH' for f in o.data.polygons))
bpy.ops.export_scene.gltf(filepath=W0+'m/ot0.glb',export_apply=True,export_yup=True,export_image_format='AUTO',export_vertex_color='ACTIVE',export_animations=False,export_cameras=False,export_lights=False)
subprocess.run([S0+'tn/gp/gltfpack','-i',W0+'m/ot0.glb','-o',W0+'m/ot.glb','-kn','-km','-vp','14','-vt','14','-vn','9','-vc','8','-cc'],stdout=subprocess.DEVNULL); print('MB',os.path.getsize(W0+'m/ot.glb')/1e6); os.remove(W0+'m/ot0.glb')
C=yorug(.87,1.)
for l in [o for o in bpy.data.objects if o.type=='LIGHT']: l.data.energy*=5; l.location=l.location*2.4-Vector((0,0,.95*1.4))+Vector((0,0,1.1)); l.data.size*=2; l.rotation_euler=(Vector((0,0,1.05))-l.location).to_track_quat('-Z','Y').to_euler()
bpy.context.scene.render.threads_mode='FIXED'; bpy.context.scene.render.threads=3
for n,a in(('a',90),('b',35),('c',0),('d',215)): surat(C,(0,0,1.08),a,8.6,'../od/r/ot_'+n,700,620,95,8)
surat(C,(.0,-.75,1.75),50,2.6,'../od/r/ot_y',700,620,85,8)
