"""Daraxtlar: shoxchalar Blenderda haqiqiy barg va ninalardan yasalib suratga olinadi (rasm/daraxt.png, orman.png), tana va shoxlar o'sish qoidasi bilan quriladi (model/daraxt{0,1,2,7,8,9}).
Ishlatish: daraxt_bl.py shox | model"""
import os; ISH=os.environ.get("ISH","ish/") # vaqtinchalik ish papkasi
import sys,os,math,json,struct,numpy as np
TQ=os.environ.get('TQ',ISH+'tq/'); CH=ISH+'bl/shox/'; os.makedirs(CH,exist_ok=True)
nz=lambda v:v/(np.linalg.norm(v,axis=-1,keepdims=True)+1e-12)
ss=lambda a,b,x:(lambda t:t*t*(3-2*t))(np.clip((x-a)/(b-a),0,1))
YOR={'qayrag':1.55,'buta':1.3,'archa':1.7,'qaragay':1.7,'qayin':1.4} # o'yindagi yorug'likka moslash
# nomi: (atlas, x0,y0,en,boy piksel, chizish eni/boyi birligi)
SH={'qayrag':('daraxt',0,0,512,1024),'buta':('daraxt',512,512,512,512),'archa':('orman',0,0,512,512),'qaragay':('orman',512,0,512,512),'qayin':('orman',0,512,512,512)}
def shox():
    import bpy; from PIL import Image
    def chiz(nom):
        r=np.random.default_rng(abs(hash(nom))%1000 if 0 else sum(map(ord,nom))); at,x0,y0,W,H=SH[nom]; hb=H/W; P=[];F=[];C=[]; n=0
        def qosh(p,f,c):
            nonlocal n
            P.append(p); F.extend([tuple(i+n for i in q) for q in f]); C.append(np.broadcast_to(c,(len(p),3))); n+=len(p)
        def novda(a,b,ra,rb,c=(.20,.13,.085),egri=0.,k=6): # egri novda, qaytadi: nuqtalar
            u=np.linspace(0,1,k)[:,None]; d=b-a; yn=nz(np.cross(d,[0,0,1.])); x=a+d*u+yn*egri*np.linalg.norm(d)*np.sin(u*np.pi)+[0,-.10*abs(d[0]),0]*u**2; t=nz(np.gradient(x,axis=0)); e1=nz(np.cross(t,[0,0,1.])); e2=np.cross(t,e1); R=ra+(rb-ra)*u; p=np.concatenate([x+R*(np.cos(g)*e1+np.sin(g)*e2) for g in np.linspace(0,2*np.pi,5,endpoint=False)]); qosh(p,[(j*k+i,j*k+i+1,((j+1)%5)*k+i+1,((j+1)%5)*k+i) for j in range(5) for i in range(k-1)],np.array(c)*r.uniform(.8,1.2)); return x
        def barg(o,d,L,en,c,uch=1.,bukl=.25): # d bo'ylab barg: o'rta tomiri bo'ylab bukilgan, uchi o'tkir
            d=nz(d); up=nz(np.array([r.normal(0,.45),r.normal(0,.35),1.])); s=nz(np.cross(d,up)); up=np.cross(s,d); t=np.array([0,.18,.42,.68,.88,1.]); w=np.array([.05,.72,1.,.72,.34*uch,.0])*en/2; p=[]
            for a,b in zip(t,w):
                q=o+d*L*a-up*L*.18*a*a; p+=[q-s*b+up*b*bukl,q,q+s*b+up*b*bukl]
            k=np.array(c)*np.array([r.uniform(.82,1.18),r.uniform(.86,1.14),r.uniform(.8,1.2)]); g=np.tile([[1.,1.,1.],[1.28,1.18,1.25],[1.,1.,1.]],(6,1))*r.uniform(.80,1.15); qosh(np.array(p),[(3*i+j,3*i+j+1,3*i+j+4,3*i+j+3) for i in range(5) for j in(0,1)],k*g)
        def nina(o,d,L,en,c): d=nz(d); s=nz(np.cross(d,[0,0,1.]))*en; qosh(np.array([o-s/2,o+s/2,o+d*L*.7+s*.45,o+d*L,o+d*L*.7-s*.45]),[(0,1,2,3,4)],np.array(c)*r.uniform(.65,1.3))
        rot=lambda d,a:np.array([d[0]*math.cos(a)-d[1]*math.sin(a),d[0]*math.sin(a)+d[1]*math.cos(a),d[2]]); v=lambda *a:np.array(a,float)
        if nom in('qayrag','qayin'): # asosiy novda, navbatma-navbat yon novdalar, uchinchi tartib va barglar
            A=(.070,.041,(.085,.140,.032)) if nom=='qayrag' else (.060,.045,(.11,.165,.036)); X=novda(v(0,0,0),v(.03,-hb*.90,0),.0085,.0025,egri=.05,k=14); m=19 if nom=='qayrag' else 14; L_=[]
            for i in range(m):
                t=(i+.9)/(m+.6); o=X[int(t*13)]+(X[min(13,int(t*13)+1)]-X[int(t*13)])*(t*13%1); s=1 if i%2 else -1; l=(.47*min(1,.45+t*1.6)*(1.-.55*t))*r.uniform(.55,1.22); d=rot(v(0,-1,0),s*r.uniform(.72,1.0)*(1-.35*t)); d[2]=r.normal(0,.25); L_.append((novda(o,o+d*l,.0045,.0015,egri=-s*.08,k=8),l,s))
                yq=L_[-1][0]
                for h in(.30,.52,.76):
                    q=yq; o2=q[int(h*7)]; s2=1 if r.random()<.5 else -1; d2=rot(nz(q[-1]-q[0]),s2*r.uniform(.5,.9)); d2[2]+=r.normal(0,.3); L_.append((novda(o2,o2+d2*l*.5,.0025,.001,k=5),l*.5,s2))
            for q,l,s in L_+[(X[9:],.3*hb,1)]:
                nb=max(3,int(l/ (.021 if nom=='qayrag' else .022)))
                for j in range(nb):
                    t=(j+.7)/nb; i=t*(len(q)-1); i0=min(int(i),len(q)-2); o=q[i0]+(q[i0+1]-q[i0])*(i-i0); d=nz(q[i0+1]-q[i0]); d=rot(d,(1 if j%2 else -1)*r.uniform(.45,1.05)*(1-.7*(j==nb-1))); d=d+[0,-.35,r.normal(0,.35)]; z=A[0]*r.uniform(.62,1.1)*(1-.25*t); barg(o+[0,0,r.uniform(-.02,.03)],d,z,z*A[1]/A[0]*1.05,A[2],uch=1. if nom=='qayrag' else .7)
        elif nom=='buta': # pastdan yelpig'ich bo'lib chiqqan novdalar, mayda kulrang barg (yulg'un, shuvoq); ildizi pastda
            for i in range(30):
                a=r.normal(0,.52); l=r.uniform(.55,.93); o=v(r.normal(0,.02),-.985,r.normal(0,.03)); d=rot(v(0,1,0),a); d[2]=r.normal(0,.2); q=novda(o,o+d*l,.0055,.0012,c=(.22,.15,.09),egri=r.normal(0,.07),k=10)
                for j in range(13):
                    t=.22+.78*j/12; c=q[min(9,int(t*9))]; d2=rot(nz(q[-1]-q[0]),(1 if j%2 else -1)*r.uniform(.3,.8)); l2=.13*(1.15-t)*r.uniform(.7,1.3)+.03; q2=novda(c,c+d2*l2,.0015,.0008,c=(.22,.16,.09),k=4)
                    for h in range(9): g=c+(q2[-1]-c)*((h+.5)/9); barg(g,rot(d2,(1 if h%2 else -1)*r.uniform(.4,.9)),.030*r.uniform(.7,1.2),.0105,(.125,.150,.060))
        elif nom=='archa': # yassi panja: novdaning ikki yonida zich nina
            X=novda(v(0,0,0),v(0,-.97,0),.011,.003,c=(.16,.09,.05),k=14); S_=[(X,1.)]
            for i in range(24):
                t=.04+.90*i/24; s=1 if i%2 else -1; l=.46*(1-t)**.75*min(1,.55+2.2*t)+.03; o=v(0,-.97*t,0); d=rot(v(0,-1,0),s*r.uniform(.85,1.05)); d[2]=r.normal(0,.12); q=novda(o,o+d*l,.005,.0016,c=(.16,.10,.055),egri=-s*.10,k=8); S_.append((q,1.))
                for h in(.3,.5,.7):
                    if l>.16: o2=q[int(h*7)]; d2=rot(nz(q[-1]-q[0]),(1 if h!=.5 else -1)*.75); S_.append((novda(o2,o2+d2*l*.34*(1.2-h),.0025,.001,k=5),.9))
            for q,z in S_:
                l=np.linalg.norm(np.diff(q,axis=0),axis=1).sum(); m=int(l*330)
                for j in range(m):
                    t=(j+.5)/m; i=t*(len(q)-1); i0=min(int(i),len(q)-2); o=q[i0]+(q[i0+1]-q[i0])*(i-i0); d=rot(nz(q[i0+1]-q[i0]),(1 if j%2 else -1)*r.uniform(.45,1.0)); d[2]=r.uniform(-.2,.7); nina(o,d,.040*r.uniform(.75,1.15)*z,.0055,(.035,.078,.030) if t<.85 or r.random()<.5 else (.075,.125,.045))
        else: # qarag'ay: novda uchlarida uzun ninalar tutami
            X=novda(v(0,0,0),v(0,-.72,0),.014,.006,c=(.24,.13,.07),egri=.04,k=12); U=[(X[-1],v(0,-1,0))]+[(X[q_],rot(v(0,-1,0),.5*(-1)**q_)) for q_ in(4,5,6,7,8,9,10)]
            for i in range(15):
                t=.16+.80*i/15; s=1 if i%2 else -1; l=.34*(1.05-t*.55)*r.uniform(.8,1.1); o=X[int(t*11)]; d=rot(v(0,-1,0),s*r.uniform(.7,1.15)); d[2]=r.normal(0,.35); q=novda(o,o+d*l,.007,.004,c=(.24,.13,.07),egri=-s*.15,k=6); U+=[(q[-1],nz(q[-1]-q[-2])),(q[3],nz(q[4]-q[3]))]
            for o,d in U:
                for j in range(135): a=r.normal(0,.62); e=rot(d,a); e[2]=r.normal(0,.5); nina(o-d*r.uniform(0,.075),e,.15*r.uniform(.7,1.1),.0042,(.062,.105,.040) if r.random()<.93 else (.20,.13,.05))
        P_=np.concatenate(P); C_=np.concatenate(C); bpy.ops.wm.read_factory_settings(use_empty=True); s=bpy.context.scene; me=bpy.data.meshes.new(nom); me.from_pydata(P_.tolist(),[],F); ca=me.color_attributes.new('rang','FLOAT_COLOR','POINT'); ca.data.foreach_set('color',np.c_[C_,np.ones(len(C_))].astype('f4').ravel()); o=bpy.data.objects.new(nom,me); s.collection.objects.link(o)
        m=bpy.data.materials.new('b'); m.use_nodes=True; t=m.node_tree; t.nodes.clear(); a=t.nodes.new('ShaderNodeAttribute'); a.attribute_name='rang'; d=t.nodes.new('ShaderNodeBsdfDiffuse'); tr=t.nodes.new('ShaderNodeBsdfTranslucent'); mx=t.nodes.new('ShaderNodeMixShader'); ou=t.nodes.new('ShaderNodeOutputMaterial'); mx.inputs[0].default_value=.35; t.links.new(a.outputs[0],d.inputs[0]); t.links.new(a.outputs[0],tr.inputs[0]); t.links.new(d.outputs[0],mx.inputs[1]); t.links.new(tr.outputs[0],mx.inputs[2]); t.links.new(mx.outputs[0],ou.inputs[0]); me.materials.append(m)
        w=bpy.data.worlds.new('w'); s.world=w; w.use_nodes=True; w.node_tree.nodes['Background'].inputs[0].default_value=(1,1,1,1); w.node_tree.nodes['Background'].inputs[1].default_value=.75; l=bpy.data.lights.new('q','SUN'); l.energy=1.6; l.angle=.3; lo=bpy.data.objects.new('q',l); lo.rotation_euler=(-.55,.45,0); s.collection.objects.link(lo)
        c=bpy.data.cameras.new('k'); c.type='ORTHO'; c.ortho_scale=max(1,hb); co=bpy.data.objects.new('k',c); co.location=(0,-hb/2,5); s.collection.objects.link(co); s.camera=co; s.render.engine='CYCLES'; s.cycles.samples=24; s.cycles.use_denoising=False; s.render.film_transparent=True; s.render.resolution_x,s.render.resolution_y=W,H; s.view_settings.view_transform='Standard'; s.render.image_settings.file_format='PNG'; s.render.image_settings.color_mode='RGBA'; s.render.filepath=CH+nom+'.png'; bpy.ops.render.render(write_still=True); im=np.asarray(Image.open(CH+nom+'.png')).astype(float); al=im[...,3]>128; print(nom,len(F),'yuza, qoplash',al.mean().round(2),'rang',im[al][:,:3].mean(0).round())
    for k in(sys.argv[2:] or SH): chiz(k)
def atlas():
    from PIL import Image; import subprocess,io
    for at in('daraxt','orman'):
        eski=np.asarray(Image.open(io.BytesIO(subprocess.run(['git','-C',TQ,'show',f'HEAD:rasm/{at}.png'],capture_output=True).stdout)).convert('RGBA')); a=eski.copy()
        for k,(t,x,y,w,h) in SH.items():
            if t==at: q=np.asarray(Image.open(CH+k+'.png')).astype(float); q[...,:3]*=YOR[k]; a[y:y+h,x:x+w]=q.clip(0,255)
        if at=='daraxt': # qamish (asbob/ichkari.py) shu atlasdagi bitta barg nuqtasidan rang oladi
            D,_=oqi('qamish'); q=np.unique(np.round(D['TEXCOORD_0'],3),axis=0); q=q[(q[:,0]<.25)]
            for u,v_ in q: x,y=int(u*2048),int(v_*1024); a[y-5:y+6,x-5:x+6]=eski[y,x]
            print('qamish nuqtalari',q.tolist()[:4],len(q))
        Image.fromarray(a).save(TQ+f'rasm/{at}.png')
src=open(TQ+'asbob/daraxt.py').read(); SRC=src; exec(src[src.index('NOM='):src.index('AT={')])
# ---------------------------------------------------------------- model
def model(k):
    r=np.random.default_rng(40+k); P=[];N=[];U=[];F=[]; n=0; v=lambda *a:np.array(a,float)
    bk=(.262,.488,.006,.492) if k<=6 else {7:(.256,.370,.506,.744),8:(.380,.494,.506,.744),9:(.256,.370,.756,.994)}[k]; kt=(.004,.246,.002,.996) if k<=6 else {7:(.003,.247,.004,.496),8:(.253,.497,.004,.496),9:(.003,.247,.504,.996)}[k]; nisb=2. if k<=6 else 1.
    def quvur(X,R,t): # po'stloqli shox; X (m,3), R (m)
        nonlocal n
        T=nz(np.gradient(X,axis=0)); a=np.array([1.,0,0]) if abs(T[0][0])<.8 else np.array([0,0,1.]); e1=nz(np.cross(T,a)); e2=np.cross(T,e1); m=len(X); yo=0
        for i in range(m):
            if i: yo+=np.linalg.norm(X[i]-X[i-1])
            vv=abs((yo*1.6/.5)%2-1) if m>3 else float(i%2)
            for j in range(t+1): g=2*np.pi*j/t; q=np.cos(g)*e1[i]+np.sin(g)*e2[i]; P.append(X[i]+q*R[i]); N.append(q); U.append([bk[0]+(bk[1]-bk[0])*abs(2*j/t-1),bk[2]+(bk[3]-bk[2])*vv])
        for i in range(m-1):
            for j in range(t): a_=n+i*(t+1)+j; F.extend([[a_,a_+1,a_+t+2],[a_,a_+t+2,a_+t+1]])
        n+=m*(t+1)
    def karta(o,d,L,yon,mk): # shoxcha surati: ildizi o da, d bo'ylab; yon - eni yo'nalishi
        nonlocal n
        d=nz(d); s=nz(yon-d*(yon@d)); w=L/nisb/2; f=np.cross(s,d); o=o-d*L*.03
        for a,b in((-1,0),(1,0),(1,1),(-1,1)): p=o+s*w*a+d*L*b; P.append(p); N.append(nz(nz(p-mk)*.8+[0,.5,0])); U.append([kt[0] if a<0 else kt[1],kt[2] if b==0 else kt[3]])
        if r.random()<.5: # oynada aksi: bir xil surat takrorlanmaydi
            for q in range(4): U[n+q][0]=kt[0]+kt[1]-U[n+q][0]
        F.extend([[n,n+1,n+2],[n,n+2,n+3]]); n+=4
    def egri(o,d,L,m,kot,tit=.06): # o'sish: boshida d, keyin kot (+ yuqoriga, - pastga)
        X=[o]; d=nz(d)
        for i in range(m-1): d=nz(d+v(0,kot/(m-1),0)+r.normal(0,tit,3)); X.append(X[-1]+d*L/(m-1))
        return np.array(X)
    yd=lambda a,e:v(np.cos(a)*np.cos(e),np.sin(e),np.sin(a)*np.cos(e)); tik=lambda X,t:(lambda i:X[min(int(i),len(X)-2)]+(X[min(int(i),len(X)-2)+1]-X[min(int(i),len(X)-2)])*(i-min(int(i),len(X)-2)))(t*(len(X)-1))
    S_={0:dict(b0=.26,n1=13,r=.30,e=(.50,1.05),kot=.35,sh=lambda t:np.sin(np.pi*min(1,.18+t*.80))**.65,kar=(.12,.19),tR=.022,te=.93),
        1:dict(b0=.20,n1=15,r=.37,e=(.30,1.0),kot=.30,sh=lambda t:(1-t)**.55*min(1,.6+t*2.5),kar=(.12,.19),tR=.026,te=.95),
        7:dict(b0=.06,n1=44,r=.235,e=(-.12,.75),kot=-.12,sh=lambda t:(1-t)**.9+.02,kar=(.13,.20),tR=.016,te=.99),
        8:dict(b0=.44,n1=17,r=.25,e=(.10,1.0),kot=.35,sh=lambda t:np.sin(np.pi*min(1,.30+t*.62))**.7,kar=(.13,.185),tR=.017,te=.94),
        9:dict(b0=.24,n1=17,r=.24,e=(.65,1.15),kot=-.55,sh=lambda t:(1-t)**.5*min(1,.55+t*2.2),kar=(.13,.20),tR=.0135,te=.94)}[k]
    m=11; X=egri(v(0,-.02,0),v(r.normal(0,.04),1,r.normal(0,.04)),S_['te'],m,.25,.0 if k==7 else .035); X[:,1]*=S_['te']/X[-1,1]; h=np.linspace(0,1,m); R=S_['tR']*((1-h)**.85+.06)*(1+1.1*np.exp(-h*22)); quvur(X,R,7); mk0=v(0,0,0)
    tana=lambda y:np.array([np.interp(y,X[:,1],X[:,i]) for i in range(3)]); az=r.random()*6.28
    for i in range(S_['n1']):
        t=(i+.5)/S_['n1']; y=S_['b0']+(S_['te']-.03-S_['b0'])*t**(.9 if k!=7 else .85); o=tana(y); az+=2.39996+r.normal(0,.25); e=S_['e'][0]+(S_['e'][1]-S_['e'][0])*t; L=S_['r']*S_['sh'](t)*r.uniform(.85,1.12)/max(.45,np.cos(min(e,1.0))*.9+.1); d=yd(az,e); B=egri(o,d,L,4 if k!=7 else 3,S_['kot']); ra=np.interp(y,X[:,1],R)*.55
        mk=v(o[0],max(S_['b0']*.9+.05,y-.14),o[2])
        if k==7: # archa: har shox ustida yotiq panjalar
            if t<.8: quvur(B,np.array([ra*.7,ra*.45,ra*.1]),3)
            sn=nz(np.cross(d,[0,1.,0])); K=max(.075,min(.26,L*.95)); g=r.uniform(-.25,.25); karta(tik(B,.10 if L<.12 else .0),B[-1]-B[0],L*1.12,nz(sn+v(0,g,0)),mk)
            for q,h_ in((-1,.18),(1,.30),(-1,.50),(1,.62)):
                if L>.07: dd=nz(nz(B[-1]-B[0])+sn*q*.85+v(0,-.16,0)); karta(tik(B,h_),dd,K*(1.02-h_*.55),nz(np.cross(dd,[0,1.,0])+v(0,r.uniform(-.45,.45),0)),mk)
            if L>.10: karta(tik(B,.25),nz(B[-1]-B[0])+v(0,-.30,0),L*.6,v(0,1.,0)+sn*r.uniform(-.6,.6),mk); karta(tik(B,.45),nz(B[-1]-B[0])+v(0,.1,0),L*.6,v(0,1.,0)+sn*r.uniform(-.5,.5),mk)
            continue
        quvur(B,np.linspace(ra,ra*.18,4),4); NB=[(B,1.)]
        for h_ in((.30,.50,.70,.88) if k!=8 else (.45,.65,.85)):
            o2=tik(B,h_); q=1 if r.random()<.5 else -1; d2=nz(nz(B[-1]-B[0])+nz(np.cross(d,[0,1.,0]))*q*r.uniform(.5,1.1)+v(0,r.uniform(-.1,.55),0)); l2=L*.48*(1.25-h_)+.03; B2=egri(o2,d2,l2,3,S_['kot']); quvur(B2[[0,2]],np.array([ra*.32,ra*.08]),3); NB.append((B2,.8))
        for B_,z in NB:
            for j in range((8 if z==1 else 7) if k<2 else 6 if z==1 else 5):
                h_=r.uniform(.35,1.) if j else 1.; c=tik(B_,h_); d2=nz(nz(B_[-1]-B_[0])*(1.1 if j==0 else .5)+r.normal(0,.62 if k>1 else .95,3)+v(0,(-.55 if k==9 else .22 if k!=8 else .45),0)+nz(c-mk)*.45); karta(c,d2,r.uniform(*S_['kar'])*(1.12 if z==1 else 1.)*(1.15 if k<=6 else 1),r.normal(0,1,3),mk)
    for j in range(7 if k!=7 else 2): # uchi
        d2=nz(r.normal(0,.5,3)*(1 if k!=7 else .25)+v(0,1.1,0)); karta(X[-1]-v(0,.05 if k!=7 else .075,0),d2 if k!=7 else v(0,1,0),.15 if k!=7 else .115,r.normal(0,1,3),X[-1]-v(0,.2,0))
    P,N,U,F=map(np.array,(P,N,U,F)); s=1/P[:,1].max(); P=P*[s,s,s]; A=dict(POSITION=P,NORMAL=N,COLOR_0=np.ones((len(P),4)),TEXCOORD_0=U,TEXCOORD_1=np.tile([0,2.],(len(P),1))); yoz(f'daraxt{k}',A,F); en=2*max(np.abs(P[:,0]).max(),np.abs(P[:,2]).max())*1.02; h=en/2
    Q,Fq=oqi(f'daraxt{k}_uzoq'); q=Q['TEXCOORD_0'][:4]; q=np.array([[q[:,0].min(),q[:,1].max()],[q[:,0].max(),q[:,1].max()],[q[:,0].max(),q[:,1].min()],[q[:,0].min(),q[:,1].min()]]); yoz(f'daraxt{k}_uzoq',dict(POSITION=[[-h,0,0],[h,0,0],[h,1,0],[-h,1,0]],NORMAL=[[0,0,1]]*4,COLOR_0=np.ones((4,4)),TEXCOORD_0=q,TEXCOORD_1=[[1,0]]*4),[[0,1,2],[0,2,3]]); print(k,'uch',len(F),'karta',int((U[F].mean(1)[:,0]<(.25 if k!=8 else 2)).sum()//2),'eni',round(en,2),P.min(0).round(2),P.max(0).round(2))
def buta(nom,nk,urug): # dasht butasi: yelpig'ich suratlar yerdan har tomonga
    r=np.random.default_rng(urug); P=[];N=[];U=[];F=[]
    for i in range(nk):
        a=i*2.39996+r.normal(0,.3); e=r.uniform(.35,1.2); d=np.array([np.cos(a)*np.cos(e),np.sin(e),np.sin(a)*np.cos(e)]); s=nz(np.cross(d,[0,1.,0])+r.normal(0,.35,3)); s=nz(s-d*(s@d)); L=r.uniform(.62,.86); o=np.array([np.cos(a),0,np.sin(a)])*r.uniform(0,.10); m=len(P)
        for x,h in((-1,0),(1,0),(1,.5),(-1,.5),(1,1),(-1,1)): p=o+s*x*L*.5+d*L*h-np.array([0,.06*(h==1)+.03*(h==0),0]); p[1]=max(p[1],0); P.append(p); N.append(nz(nz(p-[0,-.1,0])+[0,.3,0])); U.append([.254 if x<0 else .496,.994-.482*h])
        F+=[[m,m+1,m+2],[m,m+2,m+3],[m+3,m+2,m+4],[m+3,m+4,m+5]]
    P=np.array(P); c=.45+.55*ss(.0,.55,np.linalg.norm(P,axis=1)); yoz(nom,dict(POSITION=P,NORMAL=N,COLOR_0=np.repeat(c[:,None],4,1),TEXCOORD_0=U,TEXCOORD_1=np.zeros((len(P),2))),F); print(nom,len(F),P.min(0).round(2),P.max(0).round(2))
if __name__=='__main__':
    if sys.argv[1]=='shox': shox()
    else:
        os.chdir(TQ); atlas(); [model(k) for k in(0,1,7,8,9)]; buta('daraxt2',16,3); buta('daraxt2_uzoq',5,3)
        a=SRC.index('with Pool(4)'); b=SRC.index('chunksize=1'); SRC=SRC[:a]+"with Pool(4) as p:\n    for J in p.map(ish,((0,0),(1,0),(7,0),(8,0),(9,0)),"+SRC[b:]; open(ISH+'bl/daraxt_uzoq.py','w').write(SRC.replace('5000000','2500000')); os.system(f'{sys.executable} {ISH}bl/daraxt_uzoq.py')
