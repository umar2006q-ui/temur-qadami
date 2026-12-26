"""Yuz mimikasi: MakeHuman (CC0) yuz suyaklari va 59 mimika birligidan 28 ta kanal. V - bosh nuqtalari (MakeHuman tartibida, dm)"""
import json,numpy as np
from mathutils import Vector
from mathutils.bvhtree import BVHTree
MH='/tmp/claude-0/s/075580576344/scratchpad/tm/mh/src/makehuman/data/'
def _bvh(f): # suyak -> (kadr, 3x3): har birlikda suyakning burilishi (fayl z tepaga, bizda y tepaga)
    B=[];K={};L=open(f).read().split('\n'); i=0
    while not L[i].startswith('MOTION'):
        a=L[i].split()
        if a and a[0] in('ROOT','JOINT'): B.append(a[1])
        if a and a[0]=='CHANNELS': K[B[-1]]=int(a[1])
        i+=1
    D=np.array([[float(x) for x in l.split()] for l in L[i+3:] if l.strip()]); r={}; o=0; Z=np.array([[1,0,0],[0,0,1],[0,-1,0.]])
    for b in B:
        o+=K[b]-3; x,y,z=np.radians(D[:,o:o+3]).T; o+=3; q=lambda a,k:np.moveaxis(np.array([[[1+0*a,0*a,0*a],[0*a,np.cos(a),-np.sin(a)],[0*a,np.sin(a),np.cos(a)]],[[np.cos(a),0*a,np.sin(a)],[0*a,1+0*a,0*a],[-np.sin(a),0*a,np.cos(a)]],[[np.cos(a),-np.sin(a),0*a],[np.sin(a),np.cos(a),0*a],[0*a,0*a,1+0*a]]][k]),2,0)
        r[b]=Z@(q(x,0)@q(y,1)@q(z,2))@Z.T
    return r
SK=json.load(open(MH+'rigs/default.mhskel')); WT=json.load(open(MH+'rigs/default_weights.mhw'))['weights']
R=_bvh(MH+'poseunits/face-poseunits.bvh'); NOM=json.load(open(MH+'poseunits/face-poseunits.json'))['framemapping']
def birlik(V,W=None): # -> {birlik nomi: (nuqta,3) siljish}; W: qo'shimcha nuqtalar (tish, til): [(joy, {suyak: vazn})]
    J={k:V[v].mean(0) for k,v in SK['joints'].items()}; B=SK['bones']; tar=[]
    def ol(b):
        if b in tar: return
        if B[b]['parent']: ol(B[b]['parent'])
        tar.append(b)
    for b in B: ol(b)
    N={}
    for k,n in enumerate(NOM):
        if n=='Rest': continue
        G={}
        for b in tar:
            h=J[B[b]['head']]; R0,t0=G[B[b]['parent']] if B[b]['parent'] else (np.eye(3),np.zeros(3)); r=R[b][k] if b in R else np.eye(3); G[b]=(R0@r,R0@(h-r@h)+t0)
        O=np.zeros_like(V); w=np.zeros(len(V))
        for b,l in WT.items():
            r,t=G[b]
            if np.abs(r-np.eye(3)).max()<1e-7 and np.abs(t).max()<1e-7: r,t=np.eye(3),np.zeros(3)
            i=np.array([a for a,_ in l],int); q=np.array([a for _,a in l]); O[i]+=q[:,None]*(V[i]@r.T+t); w[i]+=q
        m=w>1e-6; O[m]/=w[m][:,None]; O[~m]=V[~m]; N[n]=O-V
    return N
KANAL=['yumL','yumR','kat','qis','qoshP','qoshI','qoshT','burun','kulL','kulR','gam','jag','iyak','lab','fv','oo','uu','ii','sh','ss','til','tilorq','kozX','kozY','nafas','ustlab','ostlab','yon']
_L=lambda n:['Left'+n,'Right'+n]
ARA={ # kanal -> {birlik: vazn}
 'kat':{'LeftUpperLidOpen':.9,'RightUpperLidOpen':.9},
 'qis':{'LeftLowerLidUp':.9,'RightLowerLidUp':.9,'LeftCheekUp':.30,'RightCheekUp':.30,'LeftUpperLidClosed':.16,'RightUpperLidClosed':.16},
 'qoshP':{'LeftBrowDown':1.,'RightBrowDown':1.,'NoseWrinkler':.22,'LeftUpperLidClosed':.10,'RightUpperLidClosed':.10},
 'qoshI':{'LeftInnerBrowUp':.75,'RightInnerBrowUp':.75},'qoshT':{'LeftOuterBrowUp':.65,'RightOuterBrowUp':.65,'LeftInnerBrowUp':.45,'RightInnerBrowUp':.45,'LeftUpperLidOpen':.25,'RightUpperLidOpen':.25},
 'burun':{'NoseWrinkler':1.,'NasolabialDeepener':.6,'UpperLipUp':.35,'LeftCheekUp':.25,'RightCheekUp':.25},
 'kulL':{'MouthLeftPullUp':.70,'MouthLeftPullSide':.45,'LeftCheekUp':.50,'LeftLowerLidUp':.22},'kulR':{'MouthRightPullUp':.70,'MouthRightPullSide':.45,'RightCheekUp':.50,'RightLowerLidUp':.22},
 'gam':{'MouthLeftPlatysma':.32,'MouthRightPlatysma':.32,'MouthLeftPullDown':.8,'MouthRightPullDown':.8,'lowerLipUp':.12},
 'jag':{'JawDrop':.55,'JawDropStretched':.40},'iyak':{'lowerLipUp':.45,'ChinForward':.35,'lowerLipBackward':.10,'UpperLipBackward':.08},
 'lab':{'lowerLipUp':.30,'lowerLipBackward':.22,'UpperLipBackward':.20,'MouthLeftPullSide':.10,'MouthRightPullSide':.10},
 'fv':{'lowerLipUp':.60,'lowerLipBackward':.62,'UpperLipUp':.55,'JawDrop':.05},'oo':{'LipsKiss':.70,'UpperLipForward':.30,'lowerLipForward':.32,'JawDrop':.17,'lowerLipDown':.10},
 'uu':{'LipsKiss':1.15,'UpperLipForward':.48,'lowerLipForward':.48,'JawDrop':.07,'lowerLipDown':.12},'ii':{'MouthLeftPullSide':.60,'MouthRightPullSide':.60,'UpperLipUp':.32,'lowerLipDown':.34,'LeftCheekUp':.12,'RightCheekUp':.12},
 'sh':{'LipsKiss':.35,'UpperLipForward':.55,'lowerLipForward':.55,'UpperLipUp':.55,'lowerLipDown':.48},'ss':{'MouthLeftPullSide':.30,'MouthRightPullSide':.30,'UpperLipUp':.42,'lowerLipDown':.46},
 'til':{'UpperLipUp':.18,'lowerLipDown':.22},'tilorq':{'UpperLipUp':.10,'lowerLipDown':.12},
 'kozX':{'LeftEyeturnLeft':.6,'RightEyeturnLeft':.6},'kozY':{'LeftEyeUp':.6,'RightEyeUp':.6,'LeftEyeDown':-.6,'RightEyeDown':-.6},
 'nafas':{'NoseWrinkler':.12},'ustlab':{'UpperLipUp':1.,'NasolabialDeepener':.35},'ostlab':{'lowerLipDown':.85},'yon':{'MouthMoveLeft':.8}}
QARASH=np.radians(20.) # kozX, kozY = 1 dagi burilish
def _obj(f):
    U=[];F=[]
    for l in open(f):
        a=l.split()
        if a and a[0]=='vt': U.append([float(x) for x in a[1:3]])
        elif a and a[0]=='f': F.append([[int(y)-1 for y in x.split('/')[:2]] for x in a[1:]])
    return np.array(U),F
def cheti(p,t,ep,et): # zich yuzda ko'z tirqishining ko'rinadigan cheti (metr, yuz -y ga qaragan) -> {ustL,ostL,ustR,ostR: (n,3) burundan chetga}
    bv,eb=[BVHTree.FromPolygons(a.tolist(),b.tolist()) for a,b in((p,t),(ep,et))]; C={}; nur=lambda b,x,z:b.ray_cast(Vector((x,-1,z)),Vector((0,1,0)))[0]
    for s,g in(('L',1),('R',-1)):
        e=ep[ep[:,0]*g>0]; c=(e.max(0)+e.min(0))/2; a=[]; b=[]
        for x in c[0]+g*np.linspace(-.0215,.0215,60):
            Zv=c[2]+np.linspace(-.011,.011,111); o=np.array([(k:=nur(eb,x,z)) is not None and ((h:=nur(bv,x,z)) is None or h[1]>k[1]) for z in Zv]); i=np.flatnonzero(o)
            if len(i)<3 or i[0]==0 or i[-1]==110: continue
            a.append(tuple(nur(bv,x,Zv[i[-1]]+.0003) or (np.nan,)*3)); b.append(tuple(nur(bv,x,Zv[i[0]]-.0003) or (np.nan,)*3))
        for k,q in(('ust',a),('ost',b)): q=np.array(q); q=q[~np.isnan(q[:,0])]; w=np.pad(q,((3,3),(0,0)),'edge'); C[k+s]=np.stack([np.convolve(w[:,j],np.ones(7)/7,'valid') for j in range(3)],1)
        print('tirqish',s,len(a),(C['ust'+s][len(a)//2]-C['ost'+s][len(b)//2]).round(4).tolist())
    return C
def kanallar(V,G,mhclo,ASL='/tmp/claude-0/s/075580576344/scratchpad/'):
    """-> D[28,nuqta,3], qismlar {nom:(nuqta, uv, yuzlar, D)}: ko'zlar, tishlar, til. mhclo - bosh.mhclo"""
    N=birlik(V); D=np.zeros((28,)+V.shape); k=KANAL.index
    for n,a in ARA.items(): D[k(n)]=sum(N[b]*w for b,w in a.items())
    kf=ASL+'tn/mh/a/eyes/high-poly/high-poly'; ke=BVHTree.FromPolygons(mhclo(V,kf+'.mhclo',kf+'.obj')[0].tolist(),[[a for a,_ in f] for f in _obj(kf+'.obj')[1]])
    for s,b,g in(('L','Left','l'),('R','Right','r')): # qovoq pastkisiga aniq yetib borsin: har yuzning ko'z ochiqligi boshqacha
        d=N[b+'UpperLidClosed']; l=N[b+'LowerLidUp']; e=V[np.unique([v for f in G[f'helper-{g}-eye'] for v,_ in f])]; c=(e.max(0)+e.min(0))/2
        F=[[v for v,_ in f] for f in G['body'] if abs(V[f[0][0],0]-c[0])<.35 and abs(V[f[0][0],1]-c[1])<.3 and V[f[0][0],2]>c[2]-.2]; X=np.linspace(c[0]-.24,c[0]+.24,33); Y=np.linspace(c[1]-.14,c[1]+.14,57); KU=np.arange(0,1.65,.05)
        def ochiq(w): # shu ustunda ko'z hali ko'rinyaptimi: old tomondan nur ko'z soqqasigacha to'siqsiz borsa
            t=BVHTree.FromPolygons((V+d*w+l*.2).tolist(),F); nur=lambda b,x,y:b.ray_cast(Vector((x,y,c[2]+2)),Vector((0,0,-1)))[0]; return np.array([any((k:=nur(ke,x,y)) is not None and ((h:=nur(t,x,y)) is None or h[2]<k[2]) for y in Y) for x in X])
        q=np.array([ochiq(w) for w in KU]); m=q[0]; ks=KU[np.minimum((q*(np.arange(len(KU))[:,None]+1)).max(0),len(KU)-1)][m]; ks=np.convolve(np.pad(ks,2,'edge'),[.1,.2,.4,.2,.1],'valid')+.05; s_=np.interp(V[:,0],X[m],ks)[:,None]; print('qovoq',s,ks.round(2).tolist()) # kuch tirqish bo'ylab: hamma joyi bir paytda tegsin
        D[k('yum'+s)]=d*s_+l*.2
    u=np.flatnonzero(np.abs(V[:,0])<.35); bo=V[:,1]; nz=N['NoseWrinkler']; bur=(np.linalg.norm(N['NasolabialDeepener'],axis=1)>.02) # burun qanoti kengayadi
    pts=V[bur]; m=np.exp(-((np.abs(V[:,0])-.16)/.07)**2-((V[:,1]-np.median(pts[:,1]))/.10)**2)*(V[:,2]>np.median(pts[:,2])-.05); D[k('nafas'),:,0]+=np.sign(V[:,0])*.018*m
    Q={}; A=ASL+'tn/mh/a/'; Z=ASL+'38/z/'
    for n,f in(('koz',A+'eyes/high-poly/high-poly'),('tish',Z+'teeth/teeth_base/teeth_base'),('til',Z+'tongue/tongue01/tongue01')):
        v,_,_=mhclo(V,f+'.mhclo',f+'.obj'); uv,F=_obj(f+'.obj'); d=np.stack([mhclo(V+D[i],f+'.mhclo',f+'.obj')[0]-v for i in range(28)]) if n!='koz' else np.zeros((28,)+v.shape)
        if n=='koz':
            for s in(1,-1):
                m=v[:,0]*s>0; c=(v[m].max(0)+v[m].min(0))/2; q=v[m]-c; a=np.sin(QARASH); z=np.zeros(len(q)); d[k('kozX')][m]=np.c_[q[:,2]*a,z,-q[:,0]*a]; d[k('kozY')][m]=np.c_[z,q[:,2]*a,-q[:,1]*a]
        if n=='til':
            y=v[:,2]; o=np.clip((y-y.min())/np.ptp(y),0,1); d[k('til')][:,1]+=.075*o**1.6; d[k('til')][:,2]+=.02*o; d[k('tilorq')][:,1]+=.05*np.exp(-((o-.45)/.25)**2); d[k('ii')][:,1]+=.03*np.exp(-((o-.6)/.3)**2); d[k('fv')][:,2]-=.03; d[k('oo')][:,2]-=.04; d[k('uu')][:,2]-=.04
        Q[n]=(v,uv,F,d)
    return D,Q
