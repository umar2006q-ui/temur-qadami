"""Muhr, tugma va zal ovozlari -> ovoz/*.wav, hammasi sintez. python3 asbob/ovoz_saroy.py"""
import numpy as np, wave
S=22050; r=np.random.default_rng(11); t=lambda d:np.arange(int(S*d))/S
def lp(x,f):
    X=np.fft.rfft(x); q=np.fft.rfftfreq(len(x),1/S); return np.fft.irfft(X/(1+(q/f)**4),len(x))
def hp(x,f): return x-lp(x,f)
def noise(d): return r.standard_normal(int(S*d))
def save(n,x,v=.8):
    x=x-x.mean(); x=x/np.abs(x).max()*v; w=wave.open(f'ovoz/{n}.wav','wb'); w.setparams((1,2,S,0,'NONE','')); w.writeframes((x*32767).astype('<i2').tobytes()); w.close()
def chet(x,b=60,o=600): x=x.copy(); x[:b]*=np.linspace(0,1,b); x[-o:]*=np.linspace(1,0,o); return x
# muhr: qog'oz shitirlashi va yog'och muhr zarbi
T=t(.6); x=hp(noise(.6),1800)*np.maximum(0,lp(noise(.6),28)*14)*(T<.33)*.25; n=int(.36*S); q=T[:len(T)-n]; x[n:]+=np.sin(2*np.pi*105*q)*np.exp(-q*34)+lp(noise(.6),1500)[:len(q)]*np.exp(-q*70)*.8
save('muhr',chet(x),.75)
# bosish: tugma ovozi, yog'och va mis
T=t(.16); save('bosish',chet(np.sin(2*np.pi*620*T)*np.exp(-T*60)+.35*np.sin(2*np.pi*1870*T)*np.exp(-T*45)+lp(noise(.16),3000)*np.exp(-T*260)*.5),.5)
# davomiy: zal (katta xona g'uvillashi, uzoq g'o'ng'ir)
d=8; T=t(d); x=lp(hp(noise(d),60),240)+.35*lp(hp(noise(d),250),700)*(1+.6*np.sin(2*np.pi*T*2/d))*(1+.5*np.sin(2*np.pi*T*5/d+1)); save('zal',x,.35)
