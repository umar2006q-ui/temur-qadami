"""Uzluksiz shovqin teksturasi (r: yirik, g: o'rta, b: mayda) va ikonka"""
import numpy as np
from skimage.io import imsave
r=np.random.default_rng(7); n=512
def fbm(lo,p):
    q=np.hypot(*np.meshgrid(np.fft.fftfreq(n)*n,np.fft.fftfreq(n)*n)); a=np.where(q>=lo,1/np.maximum(q,1)**p,0)
    x=np.fft.ifft2(np.fft.fft2(r.standard_normal((n,n)))*a).real; x=(x-x.mean())/x.std(); return np.clip(x*.18+.5,0,1)
imsave('rasm/shovqin.png',(np.stack([fbm(2,1.6),fbm(6,1.3),fbm(20,.9)],-1)*255).astype('uint8'),check_contrast=False)
