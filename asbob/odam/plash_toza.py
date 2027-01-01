"""Temur plashining qizil matosidagi suratga bosilgan soyani (kaft izidek dog') olib tashlaydi: yirik yorug'lik farqi tekislanadi, mayda to'qima qoladi.
python3 asbob/odam/plash_toza.py <ot_ol.gd ol papkasi (temur.res)>"""
import sys,numpy as np
from PIL import Image,ImageDraw
from scipy.ndimage import gaussian_filter as G
d=sys.argv[1]; r=lambda n,t,w:np.fromfile(f'{d}/0_{n}.bin',t).reshape(-1,w)
u,b,i=r('u','f4',2),r('c0','u1',4),r('i','i4',3); f=i[np.isin(b[:,0],(17,18))[i].all(1)]; f=f[u[f][:,:,0].min(1)>.53]
for F in('rasm/o_temur.jpg','rasm/o_temur_u.jpg'): # ikkinchisi Ultra grafika uchun
    im=Image.open(F).convert('RGB'); S=im.size; h=S[0]/2048; m=Image.new('L',S); dr=ImageDraw.Draw(m)
    for t in f: dr.polygon([(float(a*S[0]),float(e*S[1])) for a,e in u[t]],fill=255,outline=255)
    x0,y0,x1,y1=m.getbbox(); ku=(slice(y0,y1),slice(x0,x1)); X=np.asarray(im).copy(); M=np.asarray(m)[ku]>0; A=X[ku].astype(float); y=A@[.3,.55,.15]; W=G(M*1.,6*h)+1e-6; past=G(y*M,6*h)/W
    q=np.median(y[M&(past>np.median(past[M]))]); c=np.median(A[M&(past>q)],0); O=A.copy(); O[M]=(c[None]*(1+(y-past)[M]*.4/q)[:,None]).clip(0,255)
    E=np.clip(2*G(M*1.,2.5*h)*M,0,1)[...,None]; X[ku]=(A*(1-E)+O*E).round(); Image.fromarray(X).save(F,quality=93,subsampling=0); print(F,M.sum(),'nuqta',q.round(1))
