# Bitta personaj boshidan oxirigacha: gavda -> kiyim -> yengil model -> pishirish -> suyak, daraja, tekstura: chiq3/<nom>.*
# odamlar.py <nom> kor <rasm.jpg> [yuz]  |  odamlar.py <nom> pish [namuna]  |  odamlar.py <nom> yigish (pishirilgandan qayta yig'ish)
import sys,time,json,os,ctypes,glob; sys.path.insert(0,'.'); t0=time.time()
import asos; from odam_tur import ODAM
N,REJ=sys.argv[1],sys.argv[2]; C_=ODAM[N]; T=lambda *a:print(N,round(time.time()-t0,1),*a,flush=True)
from harakat import *; import zirh_bl as Z, soch as SC, kiyim as Ky, kit; import bpy
_aj=asos.ajin_d; asos.ajin_d=lambda Q,k=C_.get('ajin',.35 if 'jins' not in C_ else 0.):_aj(Q)*k
bpy.ops.wm.read_factory_settings(use_empty=True); sc=bpy.context.scene; C=bpy.context; ZS=.849; OUT=S+'chiq3/'; os.makedirs(OUT,exist_ok=True); PD=S+f'pish3/'; os.makedirs(PD,exist_ok=True)
# ---------- gavda va teri
def teri3():
    a,b,w,rg=C_['teri']; T_=A+'skins/textures/'; F={'young':'young_lightskinned_male_diffuse','young2':'young_lightskinned_male_diffuse2','young3':'young_lightskinned_male_diffuse3','mid':'middleage_lightskinned_male_diffuse','mid2':'middleage_lightskinned_male_diffuse2','old':'old_lightskinned_male_diffuse','old2':'old_lightskinned_male_diffuse2'}; ayol='jins' in C_; m=M('teri'); k=m.n('TexCoord').outputs['Object']; i1,i2=[m.n('TexImage',image=rasm(T_+F[x]+'.png')) for x in(a,b)]; c=m.mix(w,i1.outputs[0],i2.outputs[0]); c=m.mix(.9,c,(*rg,1),'MULTIPLY'); z=m.n('TexNoise',{'Vector':k,'Scale':38.,'Detail':5.}); c=m.mix(m.ramp(z.outputs[0],(.45,(0,0,0)),(.75,(.10 if ayol else .22,)*3)),c,(.38,.14,.085,1)); z2=m.n('TexNoise',{'Vector':k,'Scale':420.,'Detail':3.})
    if not ayol: c=m.mix(m.ramp(z2.outputs[0],(.58,(0,0,0)),(.72,(.16,)*3)),c,(.22,.10,.06,1))
    vo=m.n('TexVoronoi',{'Vector':k,'Scale':950.}); mn=m.n('TexNoise',{'Vector':k,'Scale':260.,'Detail':6.}); h=m.math('ADD',m.math('MULTIPLY',vo.outputs[0],.5),m.math('MULTIPLY',mn.outputs[0],.8)); m.q(Base_Color=c,Roughness=m.ramp(mn.outputs[0],(.3,(.40,)*3),(.7,(.58,)*3)),Normal=m.bump(h,.18 if ayol else .5,.0009),Subsurface_Weight=.12 if REJ=='kor' else 0.,Subsurface_Scale=.01); return m.m
asos.teri_mat=teri3; jins=C_.get('jins')
if jins: V=asos._yig(C_['yuz'])
else: asos.SHAKL=C_['yuz']; V=asos.shakl()
asos.shakl=lambda:V; V,P,r=asos.odam(); P0=B3(VR); T('gavda',P[:13380,2].min().round(3),P[:13380,2].max().round(3))
SIY=P[:13380]-P0[:13380]; KP=cKDTree(P0[:13380])
def siljit(p): # Temur gavdasidagi kiyim -> shu odamning gavdasiga
    o=np.zeros_like(p)
    for i in range(0,len(p),40000): d,j=KP.query(p[i:i+40000],k=48); w=1/(d*d+(d[:,:1]*.6+.012)**2)**2; o[i:i+40000]=(SIY[j]*w[...,None]).sum(1)/w.sum(1)[:,None]
    return p+o
def kichik(nom): return nom
kit.kiyintir(N); T('kiyim',sorted({g or m for m,g in Z.Q}))
Kc={}
for o,W in Z.tugat(Z.TR_,Z.WT_):
    co=np.zeros(len(o.data.vertices)*3); o.data.vertices.foreach_get('co',co); co=siljit(co.reshape(-1,3)) if o.name[:5]!='plash' else co.reshape(-1,3); o.data.vertices.foreach_set('co',co.ravel()); o.data.update(); Kc[o.name]=(o,W,co)
T('ko\'chdi',sum(len(o.data.polygons) for o,*_ in Kc.values()))
# ---------- soqol, qosh
TK=[]; SQ=C_.get('soqol'); tuk0=SC.tuk; sb={}
if REJ!='kor': SC.tuk=lambda nom,X,R,mat:TK.append((nom,X)) or nom
else:
    def tuk2(nom,X,R,mat): X=sozla(nom,X); mat=SC.soch_mat('kul1',.03,.1) if (SQ or {}).get('kul',0)>.5 else mat; return tuk0(nom,X,R,mat) if len(X) else None
    SC.tuk=tuk2
def sozla(nom,X):
    x=np.abs(X[:,0,0]); s=SQ or {}
    if nom[:5]=='soqol':
        if not SQ: return X[:0]
        k=(x<s['en']*rn.uniform(.8,1.05,len(x)))&(rn.random(len(x))<s.get('zich',1.)); u=s['uz']; q=X[k]; L=q-q[:,:1]; t=np.linspace(0,1,q.shape[1])[None,:,None]; old=ss(.045,.0,x[k])[:,None,None]; L=L*u; L[...,2]-=(max(0,u-1)*.045*t**1.3*old)[...,0]; L[...,0]*=1-.35*max(0,u-1)*t[...,0]; return q[:,:1]+L
    if nom[:6]=='moylov': return X[rn.random(len(X))<s.get('moy',1.)] if SQ else X[:0]
    if nom[:6]=='chakka': return X if SQ else X[:0]
    if nom[:4]=='qosh' and jins: k=rn.random(len(X))<(.75 if jins=='f' else .6); return X[k][:,:1]+(X[k]-X[k][:,:1])*.8
    return X
SC.soqol(P); TK=[(n,sozla(n,x)) for n,x in TK]; T('tuk',[(n,len(x)) for n,x in TK])
def haykal2(): b=haykal_ob(r['tana']); return b
if REJ=='kor':
    haykal2(); yuz=len(sys.argv)>4; yorug(S+'hdri/tog.hdr',.9)
    if not sc.world: w=bpy.data.worlds.new('w'); sc.world=w; w.use_nodes=True; w.node_tree.nodes['Background'].inputs[0].default_value=(.45,.5,.6,1); w.node_tree.nodes['Background'].inputs[1].default_value=.6
    b=P[:13380,2].max(); H=b+.826; k=H/1.73; chiroq((-1.6,-2.4,1.9),(0,0,.1),130,1.2,(1,.93,.85)); chiroq((2.2,1.8,1.6),(0,0,.2),90,1.,(.8,.9,1))
    if yuz: kamera((.30*k,-1.05*k,b-.11*k),(0,-.02,b-.135*k),62); chiz(sys.argv[3],620,700,24)
    else: kamera((1.5*k,-4.3*k,b-.55*k),(0,0,b-.86*k),55); chiz(sys.argv[3],640,820,16)
    T('kor'); sys.exit()
exec(open('odamlar2.py').read())
