# soqol, mo'ylov, qosh: haqiqiy tuk egri chiziqlari (Cycles)
from zirh_bl import *
def soch_mat(nom,mel,qizil=.25):
    m=bpy.data.materials.new(nom); m.use_nodes=True; t=m.node_tree; t.nodes.clear(); h=t.nodes.new('ShaderNodeBsdfHairPrincipled'); o=t.nodes.new('ShaderNodeOutputMaterial'); t.links.new(h.outputs[0],o.inputs[0]); h.parametrization='MELANIN'; h.inputs['Melanin'].default_value=mel; h.inputs['Melanin Redness'].default_value=qizil; h.inputs['Roughness'].default_value=.32; h.inputs['Radial Roughness'].default_value=.45; h.inputs['Random Color'].default_value=.35; h.inputs['Random Roughness'].default_value=.2; return m
def tuk(nom,X,R,mat):
    """X (n,k,3) nuqtalar, R ildiz qalinligi"""
    n,k=X.shape[:2]; c=bpy.data.hair_curves.new(nom); c.add_curves([k]*n); c.position_data.foreach_set('vector',X.astype('f4').ravel()); r=c.attributes.get('radius') or c.attributes.new('radius','FLOAT','POINT'); u=np.linspace(0,1,k); r.data.foreach_set('value',(R*(1-u**3*.85)[None]*rn.uniform(.75,1.2,(n,1))).astype('f4').ravel()); c.materials.append(mat); o=bpy.data.objects.new(nom,c); bpy.context.scene.collection.objects.link(o); return o
PR=B3(VR)
def ildiz(P,F,niqob,N):
    global MQ
    t=np.array([[q[0],q[i],q[i+1]] for q in F for i in range(1,len(q)-1)]); c=P[t]; n=np.cross(c[:,1]-c[:,0],c[:,2]-c[:,0]); a=np.linalg.norm(n,axis=1)/2; cr=PR[t]; nr_=nz(np.cross(cr[:,1]-cr[:,0],cr[:,2]-cr[:,0])); w=niqob(cr.mean(1),nr_)*a; i=rn.choice(len(t),N*2,p=w/w.sum()); u=rn.random((N*2,2)); u=np.where(u.sum(1,keepdims=True)>1,1-u,u); p=c[i,0]+u[:,:1]*(c[i,1]-c[i,0])+u[:,1:]*(c[i,2]-c[i,0]); q=cr[i,0]+u[:,:1]*(cr[i,1]-cr[i,0])+u[:,1:]*(cr[i,2]-cr[i,0]); m=rn.random(N*2)<niqob(q,nr_[i]); MQ=q[m][:N]; return p[m][:N],nz(n)[i][m][:N]
def soqol(P):
    F=[[v for v,_ in f] for f in G0['body'] if PR[[v for v,_ in f]][:,2].min()>.56 and PR[[v for v,_ in f]][:,1].mean()<.03]; bv=BVHTree.FromPolygons([tuple(x) for x in P[:13380]],F); ax=lambda p:abs(p[:,0]); O=[]; sp,sn=ildiz(P,F,lambda p,n:np.ones(len(p)),60000); kd=cKDTree(sp)
    def itar(X,d=.0012): # yuz ichiga kirmasin
        q=X[:,1:].reshape(-1,3); _,i=kd.query(q); v=((q-sp[i])*sn[i]).sum(1); m=v<d; q[m]+=sn[i][m]*(d-v[m])[:,None]; X[:,1:]=q.reshape(X.shape[0],-1,3)
        return X
    def ns_soqol(p,n):
        x=ax(p); z=p[:,2]; y=p[:,1]; yuq=np.where(x<.030,.6470-.10*x,.6440+(x-.030)*1.25); m=ss(yuq+.004,yuq-.005,z)*ss(.600,.615,z)*ss(-.022,-.034,y)*(1-ss(.1,.4,n[:,2])); return np.where((z<.632)&(y>-.075),m*.25,m)
    def ns_moy(p,n): x=ax(p); z=p[:,2]; mo=(abs(x-.0335-.05*(.668-z))<.0048)&(z<.672)&(z>.646); return (mo|(z>.6755-.35*np.maximum(0,x-.022))&(z<.6895-.25*np.maximum(0,x-.012))&(x<.037)&(x>.0012)&(p[:,1]<-.11)&(n[:,2]<.75)&(n[:,1]<-.1)).astype(float)
    def ns_qosh(p,n): x=ax(p); z=p[:,2]; o=.7525+.34*(x-.010)-.75*np.maximum(0,x-.046); return ss(.0052,.0018,abs(z-o)+.10*np.maximum(0,x-.036)+.06*np.maximum(0,.016-x))*(x>.0085)*(x<.058)*(p[:,1]<-.07)
    def yasa(p,n,uz,yon,jingal,K=9,tutam=14,tk=.55,egri=.6):
        N=len(p); u=np.linspace(0,1,K)[None,:,None]; d0=nz(n*.75+yon*.6); L=uz[:,None,None]; X=p[:,None]+L*(d0[:,None]*(u-u**2*egri)+yon[:,None]*(u**2*egri+u*.25))*.9
        M_=max(4,N//tutam); g=rn.choice(N,M_,replace=False); i=cKDTree(p[g]).query(p)[1]; G_=X[g][i]; k=tk*u**1.4*rn.uniform(.6,1.,(N,1,1)); X=X*(1-k)+(G_+(p-p[g][i])[:,None]*.35)*k; f=rn.uniform(0,6.28,(N,1,3)); fr=rn.uniform(5,11,(N,1,3)); X=X+jingal*L*u*np.sin(u*fr+f)*.5; X[:,0]=p-n*.0008; return itar(X)
    qora,kul=soch_mat('soch',.78,.75),soch_mat('kul',.20,.25)
    def qo(nom,X,R,oq):
        m=rn.random(len(X))<oq
        for q,a,mt in((~m,nom,qora),(m,nom+'_kul',kul)):
            if q.any(): O.append(tuk(a,X[q],R,mt)) # bo'sh guruhda Blender qulaydi
    p,n=ildiz(P,F,ns_soqol,17000); x=ax(MQ); old=ss(-.085,-.13,MQ[:,1]); uz=(.010+.036*old*ss(.046,.0,x)+.012*old)*rn.uniform(.75,1.12,len(p)); yon=nz(np.stack([-p[:,0]*6*old,-.30*old-.12,-1+0*x],1)+rn.normal(0,.10,(len(p),3))); iy=old*ss(.05,.0,x)
    qo('soqol',yasa(p,n,uz,yon,.10,tk=.66),.000068,.0); k=rn.random(len(p))<.34*iy+.08; qo('soqol2',yasa(p[k]+rn.normal(0,.0008,(k.sum(),3)),n[k],uz[k],yon[k],.12),.000055,1.)
    p,n=ildiz(P,F,ns_moy,7000); s=np.sign(p[:,0]); x=ax(MQ); yon=nz(np.stack([s*np.where(x<.030,.75,.10),-.08+0*x,-.45-26*x],1)+rn.normal(0,.09,(len(p),3))); qo('moylov',yasa(p,n*.30,np.minimum(.0115+.34*x,.024)*rn.uniform(.8,1.1,len(p)),yon,.05,tk=.45,egri=.9),.00006,.16)
    p,n=ildiz(P,F,ns_qosh,1700); s=np.sign(p[:,0]); x=ax(MQ); yon=nz(np.stack([s*(.55+12*x),-.1+0*x,.80-9*x],1)+rn.normal(0,.12,(len(p),3))); qo('qosh',yasa(p,n*.5,rn.uniform(.006,.0105,len(p)),yon,.04,K=6,tutam=5,tk=.25),.000034,.16)
    # chakka sochi dubulg'a ostidan
    def ns_ch(p,n): x=ax(p); return ss(.066,.072,x)*ss(.70,.712,p[:,2])*(p[:,2]<.80)*ss(-.075,-.066,p[:,1])*ss(-.022,-.032,p[:,1])
    p,n=ildiz(P,F,ns_ch,1500); yon=nz(np.stack([0*p[:,0],.25+0*p[:,0],-1+0*p[:,0]],1)+rn.normal(0,.1,(len(p),3))); qo('chakka',yasa(p,n*.4,rn.uniform(.010,.018,len(p)),yon,.05),.00005,.12)
    return O
