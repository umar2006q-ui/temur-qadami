"""Temurning boshi alohida: zich yuz, ko'z, tish, til, kiprik, qosh tuklari, 28 kanalli mimika va 2048 lik yuz teksturasi.
bitta.py temur ishlatadi. Natija: x/temur_bosh.npz, t/temur_y_{r,n,o}.png. Ishga tushirish: <bpy bor python> temur_bosh.py"""
import sys; S0='/tmp/claude-0/s/075580576344/scratchpad/'; sys.path[:0]=[S0+'tn',S0+'od','/home/user/temur-qadami/asbob/odam']
import os; os.chdir(S0+'tn')
from yig import *
import mhb,cv2,yuz,bosh,time,mimika as M
from scipy.spatial import cKDTree
from scipy.ndimage import gaussian_filter1d
from mathutils.bvhtree import BVHTree
t0=time.time(); W=S0+'od/'; Z=.841; ss=lambda a,b,v:np.clip((v-a)/(b-a),0,1)**2*(3-2*np.clip((v-a)/(b-a),0,1)); rn=np.random.default_rng(7)
V,U,G=mhb.tana(); V=yuz.moslash(V,G); D,Q=M.kanallar(V,G,bosh.mhclo); B=P(V); H=B[np.unique([v for f in G['body'] for v,_ in f])][:,2].max(); T=H-.13
F=[f for f in G['body'] if np.mean([B[v][2] for v,_ in f])>H-.318 and abs(np.mean([B[v][0] for v,_ in f]))<.135]; k={}; J=[]; L=[]
for f in F: J.append([k.setdefault(v,len(k)) for v,_ in f]); L+=[U[t] for _,t in f]
K=np.array(list(k)); o3=lambda d:np.stack([d[:,0],-d[:,2],d[:,1]],1)*.1
def zich(X,uv=False):
    o=obj('q',X,J,mat('q'),luv=L); s=o.modifiers.new('s','SUBSURF'); s.levels=s.render_levels=2; s.uv_smooth='PRESERVE_BOUNDARIES'; qolla(o); me=o.data; p=np.zeros(len(me.vertices)*3); me.vertices.foreach_get('co',p); r=p.reshape(-1,3)
    if uv: me.calc_loop_triangles(); t=np.zeros(len(me.loop_triangles)*3,int); me.loop_triangles.foreach_get('loops',t); li=np.zeros(len(me.loops),int); me.loops.foreach_get('vertex_index',li); u=np.zeros(len(li)*2); me.uv_layers[0].data.foreach_get('uv',u); r=(r,li[t].reshape(-1,3),u.reshape(-1,2)[t].reshape(-1,3,2))
    bpy.data.objects.remove(o); return r
p,t,u=zich(B[K],True); print('zich',p.shape,round(time.time()-t0,1),flush=True)
d=np.load(W+'x/temur.npz',allow_pickle=True); nm=[str(x) for x in d['nm']]; m=d['qid']==nm.index('bosh') if 'bosh' in nm else np.zeros(1,bool); ob=d['tana|p'][m]-[0,0,Z] if m.any() else np.load(W+'x/temur_bosh0.npz')['p']; oc=d['tana|c'][m] if m.any() else np.load(W+'x/temur_bosh0.npz')['c']
if m.any(): np.savez(W+'x/temur_bosh0.npz',p=ob,c=oc) # toj ichidagi terisiz bosh va rangi: keyin gavda atlasi boshsiz pishiriladi
q,i=cKDTree(ob).query(p); print('eski bosh bilan farq (m), 99%:',np.quantile(q[q<1e-3],.99),(q<1e-4).mean()); bor=q<1e-4; t_=bor[t].all(1); t,u=t[t_],u[t_]; col=np.where(bor[:,None],oc[i],1.)
nor=lambda p,t:(lambda n:n/(np.linalg.norm(n,axis=1,keepdims=True)+1e-12))((lambda e:np.stack([sum(np.bincount(t[:,j],e[:,c],len(p)) for j in range(3)) for c in range(3)],1))(np.cross(p[t[:,1]]-p[t[:,0]],p[t[:,2]]-p[t[:,0]])))
n=nor(p,t); print('normal tashqariga',((n*(p-p.mean(0))).sum(1)>0).mean()); DZ=np.stack([zich(o3(D[k_][K])) for k_ in range(28)]); DN=np.stack([nor(p+x,t)-n for x in DZ]); print('kanallar',round(time.time()-t0,1),flush=True)
def uch(F): return np.array([[f[0],f[i],f[i+1]] for f in F for i in range(1,len(f)-1)]) # (uchburchak, 3, [nuqta, uv])
X={}
for a,(v,uv,f,dd) in Q.items():
    f=uch(f)
    if a=='koz': c=uv[f[...,1]]; f=f[~((c[...,0].mean(1)>.8)&(c[...,1].mean(1)<.2))] # shaffof shox parda chizilmaydi
    pp=o3(v); g=f[...,0]; nn=nor(pp,g); 
    if a=='koz': c=np.where(pp[:,:1]>0,pp[pp[:,0]>0].mean(0),pp[pp[:,0]<0].mean(0)); nn*=np.sign((nn*(pp-c)).sum(1).mean())
    X[a]=[pp,nn,g,uv[f[...,1]],np.stack([o3(x) for x in dd])]
# --- AO: og'iz ichi, burun teshigi, ko'z chuquri
def ao(pt,no,bv,n_=40,uz=.05):
    r=rn.normal(size=(n_,3)); r/=np.linalg.norm(r,axis=1,keepdims=True); o=np.zeros(len(pt))
    for a in range(len(pt)):
        q=r*np.where(r@no[a]<0,-1,1)[:,None]; w=q@no[a]; h=0.
        for b in range(n_):
            x=bv.ray_cast(pt[a]+no[a]*3e-4,q[b],uz)[3]; h+=w[b]*(1. if x is None else (x/uz)**.7)
        o[a]=h/w.sum()
    return o
bv=BVHTree.FromPolygons(p.tolist(),t.tolist()); us=np.unique(t); uy=us[(p[us,1]<.02)&(p[us,2]>T-.13)]; s_=uy[::3]; A=np.ones(len(p)); a_=ao(p[s_],n[s_],bv); w_,i_=cKDTree(np.c_[p[s_],n[s_]*.004]).query(np.c_[p[uy],n[uy]*.004],4); w_=1/(w_+1e-4); A[uy]=(a_[i_]*w_).sum(1)/w_.sum(1); X['tish'].append(np.repeat(ao(X['tish'][0][::4],X['tish'][1][::4],bv,24),4)[:len(X['tish'][0])]); X['til'].append(ao(X['til'][0],X['til'][1],bv,24)); X['koz'].append(ao(X['koz'][0],X['koz'][1],bv,40,.02)); print('ao',round(time.time()-t0,1),flush=True)
KC=M.cheti(p,t,X['koz'][0],X['koz'][2]); print('qovoq cheti',[len(x) for x in KC.values()]) # kipriklar ildizi
np.savez(W+'x/temur_kiprik.npz',**KC)
np.savez(W+'x/temur_bosh1.npz',p=p,n=n,t=t,u=u,D=DZ.astype('f2'),DN=DN.astype('f2'),col=col,A=A,T=T,**{f'{a}{i}':x for a,l in X.items() for i,x in enumerate(l)}); print('tugadi',round(time.time()-t0,1))
