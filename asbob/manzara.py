"""Yer, osmon, o't, o'tov va toshlar: Poly Haven (CC0) va CC-BY modellardan. python3 asbob/manzara.py <vaqtinchalik papka>"""
import sys,os,subprocess,numpy as np,trimesh
from PIL import Image
sys.argv=[sys.argv[0],sys.argv[1]]; from jangchi import MANBA,yukla,yoz,oz
S=sys.argv[1]; MANBA.update(otov='30b1f49a',tosh='c5da5675',ot1='07d38555',ot2='6952780b')
def ol(url,o):
    if not os.path.exists(o): subprocess.run(['curl','-sfL','-o',o,'https://huggingface.co/datasets/'+url],check=True)
T='hanshuo123i/polyhaven-textures-1k/resolve/main/'
for k,n in dict(maysa='leafy_grass',quruq='withered_grass',loy='brown_mud_03',qoya='aerial_rocks_02').items():
    ol(f'{T}{n}/{n}_diff_1k.jpg',f'rasm/yer_{k}.jpg')
    if k in('maysa','loy'): ol(f'{T}{n}/{n}_nor_gl_1k.jpg',f'rasm/yer_{k}_n.jpg')
for k,n in dict(yomgir='overcast_soil',kunduz='table_mountain_1',shom='belfast_sunset').items():
    ol(f'leodriesch/open-hdri-1k/resolve/main/data/polyhaven/{n}_puresky/{n}_puresky_1k.exr',f'rasm/osmon_{k}.exr')
# quyosh atrofi ekranni oqartirib yubormasin: juda yorqin joylar siqiladi
import OpenEXR
for k in('yomgir','kunduz','shom'):
    f=f'rasm/osmon_{k}.exr'; e=OpenEXR.File(f); c=next(iter(e.channels().values())).pixels[...,:3].astype('f4')
    OpenEXR.File({'type':OpenEXR.scanlineimage},{'RGB':c.astype('f2')}).write(f) # yarim aniqlik: xotirada ikki barobar kichik
    if c.max()>8: l=c.max(-1,keepdims=True); m=np.median(l[:256]); OpenEXR.File({'type':OpenEXR.scanlineimage},{'RGB':(c/m*.45/(1+np.maximum(l/m*.45-.55,0)/1.6)).astype('f2')}).write(f)
# o't: 4 ustun = 3 xil yashil tup + qurigan tup (ildizi pastda)
A=Image.new('RGBA',(2048,512))
for i in range(1,4):
    m=next(p[4] for p in yukla('ot1') if p[4].name==f'Plate{i}'); A.paste(m.baseColorTexture.convert('RGBA').resize((512,512),Image.LANCZOS).transpose(Image.FLIP_TOP_BOTTOM),((i-1)*512,0))
q=yukla('ot2')[0][4].baseColorTexture.convert('RGBA'); n=q.width
for i,(x0,y0,x1,y1) in enumerate([(.13,.03,.3,.5),(.3,.02,.48,.42),(.47,.14,.73,.62),(.13,.66,.35,.97)]):
    c=q.crop([int(v*n) for v in(x0,y0,x1,y1)]).resize((256,470),Image.LANCZOS).transpose(Image.FLIP_TOP_BOTTOM); A.alpha_composite(c,(1536+i*86,42))
a=np.asarray(A,float); op=a[...,3:]/255; o=a[...,:3]*op
from scipy.ndimage import gaussian_filter as gf  # shaffof joylarga qo'shni rang: chetlar qoraymasin
b=np.dstack([gf(o[...,k],12) for k in range(3)])/np.maximum(gf(op[...,0],12),1e-3)[...,None]; a[...,:3]=np.where(op>.5,a[...,:3],np.clip(b,0,255)); Image.fromarray(a.astype('uint8')).save('rasm/ot.png')
def yigma(P,nom,birlik,atlas):
    V,N,U,F=[],[],[],[];k=0
    for v,n,u,f in P: V.append(v);N.append(n);U.append(u);F.append(f+k);k+=len(v)
    V,N,U,F=map(np.vstack,(V,N,U,F)); m=(V.min(0)+V.max(0))/2; m[1]=V.min(0)[1]; V=(V-m)*birlik; atlas.save(f'rasm/{nom}.jpg',quality=92); yoz(nom,(V,N,U,F,np.zeros(len(V)),np.zeros((len(V),4))))
P=[p for p in yukla('otov')]; big=[p for p in P if p[0][:,0].min()>-372 and np.ptp(p[0][:,1])>6]
yigma([(v,n,np.c_[u[:,0],1-u[:,1]],f) for v,n,u,f,_ in big],'otov',6.4/80,P[0][4].baseColorTexture.convert('RGB'))
R=yukla('tosh')
for j,i in enumerate((0,5,11)):
    v,n,u,f,m=R[i]; yigma([(v,n,np.c_[u[:,0],1-u[:,1]],f)],f'tosh{j}',1/np.ptp(v,axis=0).max(),m.baseColorTexture.convert('RGB'))
